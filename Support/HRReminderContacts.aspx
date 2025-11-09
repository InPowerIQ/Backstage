<%@ Page Language="VB" AutoEventWireup="false" CodeFile="HRReminderContacts.aspx.vb"
    Inherits="Support_HRReminderContacts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
      <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmHrContacts" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmHrContacts" runat="server" EnablePageMethods="true">
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpHrContacts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbHrContacts" runat="server">
            <script type="text/javascript" language="javascript">
                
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

                function rbPrint_OnClientClicking(sender, args) {
                    $find("<%= ralpHrContacts.ClientID %>").show('<%= tblHrContacts.ClientID %>');                                          
                        PageMethods.RunHRReminderContactsReport("", RunReportSuccess, RunReportFailure);                   
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        $find('<%= ralpHrContacts.ClientID %>').hide('<%= tblHrContacts.ClientID %>');
                        document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[0]);
                        $find('<%= ralpHrContacts.ClientID %>').hide('<%= tblHrContacts.ClientID %>');
                    }
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpHrContacts.ClientID %>').hide('<%= tblHrContacts.ClientID %>');
                    alert(returnMsg.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblHrContacts" runat="server" style="height: 50px">
            <tr>
                <td style="padding-left: 13px">
                    <telerik:RadButton ID="rbPrint" runat="server" AutoPostBack="false" Text="Generete Report"
                        OnClientClicked="rbPrint_OnClientClicking">
                    </telerik:RadButton>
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
