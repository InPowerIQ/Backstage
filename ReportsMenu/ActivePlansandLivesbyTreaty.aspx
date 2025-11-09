<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ActivePlansandLivesbyTreaty.aspx.vb"
    Inherits="ReportsMenu_ActivePlansandLivesbyTreaty" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmActivePlansandLivesbyTreaty" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmClaimEntry" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpActivePlansandLivesbyTreaty" runat="server"
            BackgroundPosition="Center" IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock runat="server">
            <script type="text/javascript">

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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rbExportExcel_OnClientClicked(sender, args) {
                    if ($find("<%= rdpAsOfDate.ClientID %>").get_selectedDate() != null) {
                        $find("<%= ralpActivePlansandLivesbyTreaty.ClientID%>").show("<%= tblActivePlansandLivesbyTreaty.ClientID%>");
                            var P_AS_OF_DATE = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var param = "+P_AS_OF_DATE=" + P_AS_OF_DATE;
                            PageMethods.RunActivePlansandLivesbyTreatyReport(param, RunReportSuccess, RunReportFailure);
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
                    $find("<%= ralpActivePlansandLivesbyTreaty.ClientID%>").hide("<%= tblActivePlansandLivesbyTreaty.CLientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpActivePlansandLivesbyTreaty.ClientID%>").hide("<%= tblActivePlansandLivesbyTreaty.CLientID%>");
                    alert(retval.get_message());
                }          
           
            </script>
        </telerik:RadScriptBlock>
        <table id="tblActivePlansandLivesbyTreaty" runat="server">
            <tr>
                <td>
                    <table cellspacing="1" runat="server">
                        <tr>
                            <td>
                                <table cellspacing="1" runat="server">
                                    <tr>
                                        <td>
                                            <asp:Label runat="server" Width="70px" Text="As of Date" ID="lblAsOfDate"></asp:Label>
                                            <telerik:RadDatePicker ID="rdpAsOfDate" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                runat="server" Width="110px">
                                                <DateInput ID="diReceivedDate" runat="server" TabIndex="1" DateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" ControlToValidate="rdpAsOfDate"
                                                Display="Dynamic" ErrorMessage="Please select As of Date " ForeColor="Red" ValidationGroup="valDate">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr align="right">
                            <td>
                                <telerik:RadButton runat="server" ID="rbExportExcel" Text="Generate Excel" TabIndex="2"
                                    AutoPostBack="false" OnClientClicked="rbExportExcel_OnClientClicked" ToolTip="Enter value for Date"
                                    ValidationGroup="valDate">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfParam" runat="server" />
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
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
