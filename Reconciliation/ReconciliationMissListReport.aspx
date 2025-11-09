<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReconciliationMissListReport.aspx.vb"
    Inherits="Reconciliation_ReconciliationMissListReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmReconMissingList" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpReconMissingList" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsmReconsMissList" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsbReconsMissList" runat="server">
        <script type="text/javascript" language="javascript">
            var P_ECS_BILL_DATE = "";
            var P_SHOW_PAID = "";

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

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rbPrint_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgReconMissList")) {
                    args.set_cancel(true);
                }
            }

            function rbPrintPDF_OnClientClicked(sender, args) {
              $find('<%= ralpReconMissingList.ClientID %>').show('<%= tblReconMissingList.ClientID %>');

                if ($find("<%= rdpBillDate.ClientID %>").get_selectedDate() != null) {
                    P_ECS_BILL_DATE = $find("<%= rdpBillDate.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                }

                if (document.getElementById("<%= cbIncludePaidBill.ClientID %>").checked == true) {
                    P_SHOW_PAID = "Y";
                }
                else {
                    P_SHOW_PAID = "N";
                }
                 // To call new trdx report via webservice call
                var paramlist = "+P_ECS_BILL_DATE=" + P_ECS_BILL_DATE + "+P_SHOW_PAID=" + P_SHOW_PAID + "+P_ORDER_BY_GROUP=" + $find("<%= rcbOrderBy.ClientID %>").get_value() + "+P_PLN_TYP_ID=" + $find("<%= rcbPlanType.ClientID %>").get_value() + "+P_FOR_EXCEL=" + "N";
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunReconciliationMissListReport(paramlist, "pdf", RunReportSuccess, RunReportFailure);
                               
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("reconc_missing_list", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                break;

                            }
                        }
                    }

                }
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("reconc_missing_list", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunReconciliationMissListReport(paramlist, "pdf", RunReportSuccess, RunReportFailure);
                    }
                }
            }
            
            function rbPrintExcel_OnClientClicked(sender, args) {  
               
                $find('<%= ralpReconMissingList.ClientID %>').show('<%= tblReconMissingList.ClientID %>');

                if ($find("<%= rdpBillDate.ClientID %>").get_selectedDate() != null) {

                    P_ECS_BILL_DATE = $find("<%= rdpBillDate.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                }

                if (document.getElementById("<%= cbIncludePaidBill.ClientID %>").checked == true) {
                    P_SHOW_PAID = "Y";
                }
                else {
                    P_SHOW_PAID = "N";
                }
                 // To call new trdx report via webservice call
                var paramlist = "+P_ECS_BILL_DATE=" + P_ECS_BILL_DATE + "+P_SHOW_PAID=" + P_SHOW_PAID + "+P_ORDER_BY_GROUP=" + $find("<%= rcbOrderBy.ClientID %>").get_value() + "+P_PLN_TYP_ID=" + $find("<%= rcbPlanType.ClientID %>").get_value() + "+P_FOR_EXCEL=" + "Y";
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                
                                PageMethods.RunReconciliationMissListReport(paramlist, "xlsx", RunReportSuccess, RunReportFailure);
                               
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("reconc_missing_list_xls", "DELIMITEDDATA", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                            
                        }
                    }
                }

                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("reconc_missing_list_xls", "DELIMITEDDATA", paramlist, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunReconciliationMissListReport(paramlist, "xlsx", RunReportSuccess, RunReportFailure);
                    }
                }
            }   
            
            
                 

            function RunReportSuccess(retval) {
               
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[0]);
                }
                $find('<%= ralpReconMissingList.ClientID %>').hide('<%= tblReconMissingList.ClientID %>');
            }

            function RunReportFailure(result) {
                $find('<%= ralpReconMissingList.ClientID %>').hide('<%= tblReconMissingList.ClientID %>');
                alert(result.get_message());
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
        <table id="tblReconMissingList" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="width: 80px">
                                <asp:Label ID="lblBillDate" runat="server" Text="ECS Bill Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpBillDate" runat="server" Width="110px">
                                    <DateInput ID="diBillDate" runat="server" DateFormat="MM-dd-yyyy" MinDate="01-01-1900"
                                        MaxDate="01-01-3000" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvBillDate" runat="server" ControlToValidate="rdpBillDate"
                                    Display="Dynamic" ErrorMessage="<br>Please enter the ECS Bill Date" ForeColor="Red"
                                    ValidationGroup="vgReconMissList"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:CheckBox ID="cbIncludePaidBill" runat="server" Text="Include PAID Bills" Checked="true"
                                    TabIndex="2" />
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblOrderBy" runat="server" Text="Order By"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbOrderBy" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                    TabIndex="3">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="Status - Group" Value="N" Selected="true" />
                                        <telerik:RadComboBoxItem Text="Group - Status" Value="Y" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblPlanType" runat="server" Text="Plan Type"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbPlanType" runat="server" DataSourceID="sdsPlanType" EnableLoadOnDemand="true"
                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" Filter="StartsWith"
                                    ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select" HighlightTemplatedItems="true"
                                    Height="250px" DataValueField="pln_typ_id" DataTextField="pln_typ_code" AppendDataBoundItems="true"
                                    TabIndex="4">
                                </telerik:RadComboBox>
                                <asp:SqlDataSource ID="sdsPlanType" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT 
                        pln_typ_id
                        , pln_typ_code
                FROM 
                        plan_types  
                ORDER BY
                        pln_typ_code"></asp:SqlDataSource>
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
                                <telerik:RadButton ID="rbPrintPDF" runat="server" Text="Print PDF" TabIndex="5" ValidationGroup="vgReconMissList"
                                    Font-Bold="true" AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking"
                                    OnClientClicked="rbPrintPDF_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfReportName" runat="server" />
                            </td>
                            <td>
                                <telerik:RadButton ID="rbPrintExcel" runat="server" Text="Print Excel" TabIndex="6"
                                    ValidationGroup="vgReconMissList" Font-Bold="true" AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking"
                                    OnClientClicked="rbPrintExcel_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
                 <td>
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
