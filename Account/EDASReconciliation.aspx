<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EDASReconciliation.aspx.vb"
    Inherits="Account_EDASReconciliation" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="fmEDASReconciliation" runat="server">
    <asp:ScriptManager ID="smEDASReconciliation" runat="server" EnablePageMethods ="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </asp:ScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpEDASRecon" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbEDASReconciliation" runat="server">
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
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }

            function rbGenerate_OnClientClicking(sender, args) {                
                if (!Page_ClientValidate("valEDASRec")) {
                    return false;
                }
                $find('<%= ralpEDASRecon.ClientID %>').show('<%= tblControls.ClientID %>');

                var p_from_date = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                var p_to_date = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");               
                PageMethods.runEdasReconciliationReport(p_from_date, p_to_date, runReportSuccess, runReportFailure);                
            }

            function runReportSuccess(retVal) {              
                retVal = retVal.split("|");
                if (retVal[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    //changed by madan on 12-27-19 to show the error message directly
                    alert(retVal[1]);
                }
                $find('<%= ralpEDASRecon.ClientID %>').hide('<%= tblControls.ClientID %>');
            }

            function runReportFailure(result) {
                $find('<%= ralpEDASRecon.ClientID %>').hide('<%= tblControls.ClientID %>');
                alert(result.get_message());
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblControls" runat="server" style="white-space:nowrap;">
            <tr>
                <td>
                    <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                </td>
                <td width="115px" align="left">
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="1">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblMandFromDates" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
                <td>
                    <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                </td>
                <td width="115px" align="left">
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                        DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                        <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="2">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblMandToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
                <td width="20px" align="left">
                    <telerik:RadButton ID="rbGenerate" runat="server" Text="Generate Excel" ValidationGroup="valEDASRec"
                        TabIndex="3" AutoPostBack="false" OnClientClicking="rbGenerate_OnClientClicking">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" />
                     <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                        ValidationGroup="valEDASRec" InitialValue="" ErrorMessage="Please select From Date"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                </td>
                <td>
                </td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                        ValidationGroup="valEDASRec" InitialValue="" ErrorMessage="Please select To Date"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                        ControlToCompare="rdpFromDate" Operator="GreaterThanEqual" ValidationGroup="valEDASRec"
                        Type="Date" ForeColor="Red" ErrorMessage="Please check the date range" Display="Dynamic"></asp:CompareValidator>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
