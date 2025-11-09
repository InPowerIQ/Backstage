<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CashReporting.aspx.vb" Inherits="Support_CashReporting" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCashReport" runat="server" defaultbutton="btnFocus">
    <telerik:RadScriptManager ID="rsmCashReport" runat="server" EnablePageMethods="true"
        AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCashReport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramCashReport" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rbCreateTrans">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCreateTrans" LoadingPanelID="ralpCashReport" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rbShowRecCount">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCreateTrans" LoadingPanelID="ralpCashReport" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbCashReport" runat="server">
        <script type="text/javascript">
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

            function rbCreateTrans_OnClientClicking(sender, args) {

                if (document.getElementById("<%= cbAccTrans.ClientID %>").checked != true && document.getElementById("<%= cbAccTrueUp.ClientID %>").checked != true && document.getElementById("<%= cbCashTrans.ClientID %>").checked != true && document.getElementById("<%= cbCashTrueUp.ClientID %>").checked != true) {
                    alert("Select atleast one item to Process");
                    args.set_cancel(true);
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            function PreventBackSpaceTemp(sender, e) {
                // if (sender.readOnly) {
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
                //}
            }

            //Added by Vaishnavi on 07-Oct-16
            //This function is used to call Amc_Expense_Data report                     
            function rbAMCExpenseData_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_REPORT_DATE = $find("<%= rdpfrmDte.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_REPORT_DATE=" + P_REPORT_DATE;
                        PageMethods.RunCashReportingReport(param, "Amc_Expense_Data", "xlsx", RunReportSuccess, RunReportFailure); 
                }
            }

           
            //This function is used to call amc_expense_data_trueup report
            function rbAMCExpenseDataTrueUp_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_REPORT_DATE = $find("<%= rdpfrmDte.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_REPORT_DATE=" + P_REPORT_DATE;
                        PageMethods.RunCashReportingReport(param, "amc_expense_data_trueup", "xlsx", RunReportSuccess, RunReportFailure);
                    
                }
            }

            //This function is used to call Cash_Report_SF_Med report
            function rbCashReportSFMed_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>')
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE;
                        param = param + "+P_FOR_EXCEL=Y+P_REP_TYPE=D";
                        PageMethods.RunCashReportingReport(param, "Cash_Report_SF_Med", "xlsx", RunReportSuccess, RunReportFailure);     
                }
            }

            //This function is used to call CashTrueupReportSFMed report
            function rbCashTrueup_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE;
                        param = param + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "CashTrueupReportSFMed", "xlsx", RunReportSuccess, RunReportFailure);   
                }
            }

            //This function is used to call ECSAccrualReport - Detail report
            function rbECSAccReportDetail_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE;
                        param = param + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSAccrualReport", "xlsx", RunReportSuccess, RunReportFailure);
                }
            }

            //This function is used to call ECSAccrualReport - Summary report
            function rbECSAccReportSummary_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE;
                        param = param + "+P_REP_TYPE=S" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSAccrualReport", "xlsx", RunReportSuccess, RunReportFailure);
                }
            }

            //This function is used to call ECSAccrualTrueupReport - Detail report
            function rbECSAccTrueup_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE;
                        param = param + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSAccrualTrueupReport", "xlsx", RunReportSuccess, RunReportFailure);               
                }
            }

            //This function is used to call ECSAccrualTrueupReport - Summary report
            function rbECSAccTrueupReportSumm_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE;
                        param = param + "+P_REP_TYPE=S" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSAccrualTrueupReport", "xlsx", RunReportSuccess, RunReportFailure); 
                }
            }

            //This function is used to call ECSCashReport - Detail report
            function rbECSCashReport_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE;
                        param = param + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSCashReport", "xlsx", RunReportSuccess, RunReportFailure);
                }
            }

            //This function is used to call ECSCashReport - Summary report
            function rbECSCashRepSumm_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE;
                        param = param + "+P_REP_TYPE=S" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSCashReport", "xlsx", RunReportSuccess, RunReportFailure);
                }
            }

            //This function is used to call ECSCashReportTrueup - Detail report
            function rbECSCashTrueupRepDetail_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE;
                        param = param + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSCashReportTrueup", "xlsx", RunReportSuccess, RunReportFailure);  
                }
            }

            //This function is used to call ECSCashReportTrueup - Summary report
            function rbECSCashTrueupRepSumm_OnClientClicked(sender, args) {
                if ($find("<%= rdpReportDate.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE;
                        param = param + "+P_REP_TYPE=S" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSCashReportTrueup", "xlsx", RunReportSuccess, RunReportFailure);  
                }
            }

            //This function is used to call Accrual_Allocation_Summary report
            function rbCSAccAllSumm_OnClientClicked(sender, args) {
                if ($find("<%= rdpfrmDte.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_REPORT_DATE = $find("<%= rdpfrmDte.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_REPORT_DATE=" + P_REPORT_DATE;
                        PageMethods.RunCashReportingReport(param, "Accrual_Allocation_Summary", "xlsx", RunReportSuccess, RunReportFailure);
                }
            }

            //This function is used to call Cash_allocation_Summary report
            function rbCSCashAllSumm_OnClientClicked(sender, args) {
                if ($find("<%= rdpfrmDte.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_REPORT_DATE = $find("<%= rdpfrmDte.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_REPORT_DATE=" + P_REPORT_DATE;
                        PageMethods.RunCashReportingReport(param, "Cash_allocation_Summary", "xlsx", RunReportSuccess, RunReportFailure);
                }
            }

            //This function is used to call ECSAccrualReport - Detail report
            function rbCSECSAccRepDetail_OnClientClicked(sender, args) {
                if ($find("<%= rdpfrmDte.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSAccrualReport", "xlsx", RunReportSuccess, RunReportFailure);  
                }
            }

            //This function is used to call ECSAccrualTrueupReport - Detail report
            function rbCSECSAccTrueupRepDetail_OnClientClicked(sender, args) {
                if ($find("<%= rdpfrmDte.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSAccrualTrueupReport", "xlsx", RunReportSuccess, RunReportFailure);
                }
            }

            //This function is used to call ECSCashReport - Detail report
            function rbCSECSCashRepDetail_OnClientClicked(sender, args) {
                if ($find("<%= rdpfrmDte.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSCashReport", "xlsx", RunReportSuccess, RunReportFailure);
                }
            }

            //This function is used to call ECSCashReportTrueup - Detail report
            function rbCSECSCashTrueupRepDet_OnClientClicked(sender, args) {
                if ($find("<%= rdpfrmDte.ClientID %>").get_selectedDate() != null) {
                    $find('<%= ralpCashReport.ClientID %>').show('<%= tblCashReporting.ClientID %>');
                        var P_FROM_RECV_DATE = $find("<%= rdpCashRepDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var P_TO_RECV_DATE = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_FROM_RECV_DATE=" + P_FROM_RECV_DATE;
                        param = param + "+P_TO_RECV_DATE=" + P_TO_RECV_DATE + "+P_REP_TYPE=D" + "+P_FOR_EXCEL=Y";
                        PageMethods.RunCashReportingReport(param, "ECSCashReportTrueup", "xlsx", RunReportSuccess, RunReportFailure);
                }
            }

            function GetServerCurrentDateFailure(retVal) {
                $find('<%= ralpCashReport.ClientID %>').hide('<%= tblCashReporting.ClientID %>');
                alert(retVal.get_message());
            }

            function RunReportSuccess(returnMsg) {
                if (returnMsg.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                    $find('<%= ralpCashReport.ClientID %>').hide('<%= tblCashReporting.ClientID %>');
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    $find('<%= ralpCashReport.ClientID %>').hide('<%= tblCashReporting.ClientID %>');
                    alert(returnMsg.split("|")[0]);
                }
            }

            function RunReportFailure(returnMsg) {
                $find('<%= ralpCashReport.ClientID %>').hide('<%= tblCashReporting.ClientID %>');
                alert(returnMsg.get_message());
            }            

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblCashReporting" runat="server">
            <tr>
                <td>
                    <asp:Button ID="btnFocus" runat="server" OnClientClick="return false" Style="display: none" />
                    <telerik:RadTabStrip ID="rtsCashReport" runat="server" MultiPageID="rmpCashReport">
                        <Tabs>
                            <telerik:RadTab Text="Create Transaction" runat="server" Value="CreateTrans" PageViewID="rpvCreatTrans"
                                Selected="true">
                            </telerik:RadTab>
                            <telerik:RadTab Text="AMC Reports" runat="server" Value="AMCReport" PageViewID="rpvAMCReports">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Cash Reports" runat="server" Value="CashReports" PageViewID="rpvCashReports">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpCashReport" runat="server">
                        <telerik:RadPageView ID="rpvCreatTrans" runat="server" Selected="true">
                            <fieldset>
                                <table id="tblCreateTrans" runat="server">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblFrmDate" runat="server" Text="From" SkinID="NoBold"></asp:Label>
                                            <telerik:RadDatePicker ID="rdpfrmDte" runat="server" Enabled="false" DateInput-DateFormat="MM-dd-yyyy"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Width="100px">
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblTo" runat="server" Text="To" SkinID="NoBold"></asp:Label>
                                            <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Enabled="false" Width="100px">
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2">
                                            <table>
                                                <tr>
                                                    <td style="padding-left: 50px">
                                                        <asp:CheckBox ID="cbAccTrans" runat="server" Text="1. Accrual Transaction" Checked="true"
                                                            SkinID="NoBold" Style="font-family: Segoe UI; font-size: 12px" />
                                                    </td>
                                                    <td style="padding-left: 50px">
                                                        <telerik:RadNumericTextBox ID="rtbAccTrans" runat="server" Width="50px" Value="0"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Enabled="false" NumberFormat-DecimalDigits="0" Style="text-align: right">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 50px">
                                                        <asp:CheckBox ID="cbAccTrueUp" runat="server" Text="2. Accrual True Up" SkinID="NoBold"
                                                            Checked="true" Style="font-family: Segoe UI; font-size: 12px" />
                                                    </td>
                                                    <td style="padding-left: 50px">
                                                        <telerik:RadNumericTextBox ID="rtbAccTrueUp" runat="server" Width="50px" Value="0"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Enabled="false" NumberFormat-DecimalDigits="0" Style="text-align: right">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 50px">
                                                        <asp:CheckBox ID="cbCashTrans" runat="server" Text="3. Cash Transaction" SkinID="NoBold"
                                                            Checked="true" Style="font-family: Segoe UI; font-size: 12px" />
                                                    </td>
                                                    <td style="padding-left: 50px">
                                                        <telerik:RadNumericTextBox ID="rtbCashTrans" runat="server" Width="50px" Value="0"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Enabled="false" NumberFormat-DecimalDigits="0" Style="text-align: right">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 50px">
                                                        <asp:CheckBox ID="cbCashTrueUp" runat="server" Text="4. Cash True Up" SkinID="NoBold"
                                                            Checked="true" Style="font-family: Segoe UI; font-size: 12px" />
                                                    </td>
                                                    <td style="padding-left: 50px">
                                                        <telerik:RadNumericTextBox ID="rtbCashTrueUp" runat="server" Width="50px" Value="0"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            NumberFormat-DecimalDigits="0" Enabled="false" Style="text-align: right">
                                                        </telerik:RadNumericTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 5px; padding-top: 5px">
                                                        <telerik:RadButton ID="rbCreateTrans" runat="server" Text="Create Transactions" Width="150px"
                                                            OnClientClicking="rbCreateTrans_OnClientClicking" ToolTip="Create Transactions">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="padding-left: 20px; padding-top: 5px; padding-right: 30px">
                                                        <telerik:RadButton ID="rbShowRecCount" runat="server" Text="Show record count" Width="150px"
                                                            ToolTip=" Show record Count">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvAMCReports" runat="server">
                            <fieldset>
                                <legend>
                                    <asp:Label Text="AMC Reports" runat="server" ID="lblAMCHead"></asp:Label></legend>
                                <table id="tblAMCReports" runat="server">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblReportDate" runat="server" Text="Report Date" SkinID="NoBold"></asp:Label>
                                            <telerik:RadDatePicker ID="rdpReportDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Enabled="false" Width="100px">
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbAMCExpenseData" runat="server" Text="1.AMC Expense Data" AutoPostBack="false"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 1.AMC Expense Data" 
                                                            OnClientClicked="rbAMCExpenseData_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbAMCExpenseDataTrueUp" runat="server" Text="2.AMC Expense Data trueup"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 2.AMC Expense Data trueup"
                                                            OnClientClicked="rbAMCExpenseDataTrueUp_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbCashReportSFMed" runat="server" Text="3.Cash Report SF Med"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 3.Cash Report SF Med"
                                                            OnClientClicked="rbCashReportSFMed_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbCashTrueup" runat="server" Text="4.Cash trueup Report SF Med"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 4.Cash trueup Report SF Med"
                                                            OnClientClicked="rbCashTrueup_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbECSAccReportDetail" runat="server" Text="5.ECS accrual report detail"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 5.ECS accrual report detail"
                                                            OnClientClicked="rbECSAccReportDetail_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbECSAccReportSummary" runat="server" Text="6.ECS accrual report summary"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 6.ECS accrual report summary"
                                                            OnClientClicked="rbECSAccReportSummary_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbECSAccTrueup" runat="server" Text="7.ECS accrual trueup report detail"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 7.ECS accrual trueup report detail"
                                                            OnClientClicked="rbECSAccTrueup_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbECSAccTrueupReportSumm" runat="server" Text="8.ECS accrual trueup report summary"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 8.ECS accrual trueup report summary"
                                                            OnClientClicked="rbECSAccTrueupReportSumm_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbECSCashReport" runat="server" Text="9.ECS cash report detail"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 9.ECS cash report detail"
                                                            OnClientClicked="rbECSCashReport_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbECSCashRepSumm" runat="server" Text="10.ECS cash report summary"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 10.ECS cash report summary"
                                                            OnClientClicked="rbECSCashRepSumm_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbECSCashTrueupRepDetail" runat="server" Text="11.ECS cash trueup report detail"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 11.ECS cash trueup report detail"
                                                            OnClientClicked="rbECSCashTrueupRepDetail_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbECSCashTrueupRepSumm" runat="server" Text="12.ECS cash trueup report summary"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 12.ECS cash trueup report summary"
                                                            OnClientClicked="rbECSCashTrueupRepSumm_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvCashReports" runat="server">
                            <fieldset>
                                <legend>
                                    <asp:Label Text="Cash Reports" runat="server" ID="Label1"></asp:Label></legend>
                                <table id="tblCashReports" runat="server">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblCashRepDate" runat="server" Text="Report Date" SkinID="NoBold"></asp:Label>
                                            <telerik:RadDatePicker ID="rdpCashRepDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Enabled="false" Width="100px">
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbCSAccAllSumm" runat="server" Text="1.Accrual allocations summary"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 1.Accrual allocations summary"
                                                            OnClientClicked="rbCSAccAllSumm_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbCashAllSumm" runat="server" Text="2.Cash allocations summary"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 2.Cash allocations summary"
                                                            OnClientClicked="rbCSCashAllSumm_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                        <%-- <telerik:RadButton ID="rbCSCarLifeLess" runat="server" Text="2.Carolyn madison life less250K"
                                                            Style="text-align: center" Width="220px" ToolTip="2.Carolyn madison life less250K">
                                                        </telerik:RadButton>--%>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbAccRepDet" runat="server" Text="3.ECS accrual report detail"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 3.ECS accrual report detail"
                                                            OnClientClicked="rbCSECSAccRepDetail_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                        <%-- <telerik:RadButton ID="rbCSCarLifeOver" runat="server" Text="3.Carolyn madison life Over250K"
                                                            Style="text-align: center" Width="220px" ToolTip="3.Carolyn madison life Over250K">
                                                        </telerik:RadButton>--%>
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbCSECSAccTrueupRepDetail" runat="server" Text="4.ECS accrual trueup report detail"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 4.ECS accrual trueup report detail"
                                                            OnClientClicked="rbCSECSAccTrueupRepDetail_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbCSECSCashRepDetail" runat="server" Text="5.ECS cash report detail"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 5.ECS cash report detail"
                                                            OnClientClicked="rbCSECSCashRepDetail_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbCSECSCashTrueupRepDet" runat="server" Text="6.ECS cash trueup report detail"
                                                            Style="text-align: center" Width="220px" ToolTip="Enter value for 6.ECS cash trueup report detail"
                                                            OnClientClicked="rbCSECSCashTrueupRepDet_OnClientClicked" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                    </td>
                                                </tr>
                                                <%--<tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbCSMNLFMOLess" runat="server" Text="9.MNLFMO life less250K"
                                                            Style="text-align: center" Width="220px" ToolTip="9.MNLFMO life less250K">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbCSMNLFMOOver" runat="server" Text="10.MNLFMO life over250K"
                                                            Style="text-align: center" Width="220px" ToolTip="10.MNLFMO life over250k">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbMNLFMOVolLess" runat="server" Text="11.MNLFMO VOL LIFE Less250K"
                                                            Style="text-align: center" Width="220px" ToolTip="11.MNLFMO VOL LIFE Less250K">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td style="padding-left: 25px; padding-right: 25px; padding-top: 6px;">
                                                        <telerik:RadButton ID="rbMNLFMOVolOver" runat="server" Text="12.MNLFMO VOL LIFE Over250K"
                                                            Style="text-align: center" Width="220px" ToolTip="12.MNLFMO VOL LIFE Over250K">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>--%>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <asp:Label ID="lblError" runat="server" SkinID="clserror"></asp:Label>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
