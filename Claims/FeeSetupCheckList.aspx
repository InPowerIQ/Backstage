<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FeeSetupCheckList.aspx.vb"
    Inherits="Claims_FeeSetupCheckList" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />     
</head>
<body>
    <form id="frmFeeSetupCheckList" runat="server">
    <telerik:RadScriptManager ID="rsmFeeSetupCheckList" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel runat="server" ID="ralpFeeSetupCheckList" />
    <telerik:RadScriptBlock ID="rsbFeeSetupCheckList" runat="server">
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

            function FeeSetupCheckList_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            // Added by Vignesh Babu.S.S on 10-06-2016 for Client Validation Check and Report Generation  -- Start
            function rbtnPrint_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgFeeSetupCheckList")) {
                    args.set_cancel(true);
                }
                else {
                    var asOfDate = $find("<%=rdpAsOfDate.ClientID %>");
                    $find("<%= ralpFeeSetupCheckList.ClientID %>").show("<%=tblFeeSetupCheckList.ClientID %>");
                    var rdfparamList = "+P_AS_OF_DATE=" + asOfDate.get_selectedDate().format("MM-dd-yyyy") + "+P_REPORT_FLAG=" + $find("<%= rcbSelectFor.ClientID %>").get_value() + "+PARAMFORM=NO";
                    var trdxparamList = "+P_AS_OF_DATE=" + asOfDate.get_selectedDate().format("MM-dd-yyyy") + "+P_REPORT_FLAG=" + $find("<%= rcbSelectFor.ClientID %>").get_value();
                    //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunFeeSetupCheckListReport(trdxparamList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("network_setup_chk_list", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }

                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("network_setup_chk_list", "PDF", rdfparamList, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunFeeSetupCheckListReport(trdxparamList, RunReportSuccess, RunReportFailure);
                        }
                    }
                }
            }
              

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[0]);                    
                }
                $find('<%= ralpFeeSetupCheckList.ClientID %>').hide('<%= tblFeeSetupCheckList.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpFeeSetupCheckList.ClientID %>').hide('<%= tblFeeSetupCheckList.ClientID %>');
                alert(retval.get_message());
            }   
            // --End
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
    <table id="tblFeeSetupCheckList" runat="server">
        <tr>
            <td>
                <table>
                    <tr>
                        <td valign="top" style="white-space: nowrap" width="110px">
                            <asp:Label ID="lblAsOfDate" runat="server" Text="As Of Date"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" Width="100px">
                                <DateInput ID="diAsOfDate" DateFormat="MM-dd-yyyy" 
                                    MinDate="01/01/1800" MaxDate="01/01/3000" TabIndex="1" runat="server">
                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                </DateInput>
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblStar" runat="server" Text="*" ForeColor="Red" />
                            <asp:RequiredFieldValidator runat="server" ID="rfvAsOfDate" ErrorMessage="</br> Enter As of date"
                                ControlToValidate="rdpAsOfDate" ValidateEmptyText="true" ForeColor="Red" ValidationGroup="vgFeeSetupCheckList"
                                Display="Dynamic" />
                        </td>
                    </tr>
                    <tr>
                        <td valign="top" style="white-space: nowrap" width="110px">
                            <asp:Label ID="lblSelectFor" runat="server" Text="Select For"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadComboBox ID="rcbSelectFor" runat="server" ResolvedRenderMode="Classic"
                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                HighlightTemplatedItems="true" TabIndex="2" OnClientKeyPressing="FeeSetupCheckList_OnClientKeyPressing">
                                <Items>
                                    <telerik:RadComboBoxItem runat="server" Text="All List" Value="A" />
                                    <telerik:RadComboBoxItem runat="server" Text="Check List" Value="S" />
                                    <telerik:RadComboBoxItem runat="server" Text="Exception List" Value="E" />
                                    <telerik:RadComboBoxItem runat="server" Text="Missing Abstract" Value="M" />
                                    <telerik:RadComboBoxItem runat="server" Text="Data mismatch" Value="D" />
                                    <telerik:RadComboBoxItem runat="server" Text="No Network Setup" Value="N" />
                                </Items>
                            </telerik:RadComboBox>
                        </td>
                    </tr>
                    <tr align="left">
                        <td align="left" colspan="2" valign="top">
                            <telerik:RadButton ID="rbtnPrint" runat="server" Width="100px" Text="Print" TabIndex="3"
                                OnClientClicking="rbtnPrint_OnClientClicking" ToolTip="Enter value for Print"
                                ValidationGroup="vgFeeSetupCheckList" >
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
    </telerik:RadButton>
    <asp:HiddenField ID="hfParam" runat="server" />
    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </form>
</body>
</html>
