<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ASODraftList.aspx.vb" Inherits="ASO_ASODraftList" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmCommStatement" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpASODraftList" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbASODraftList" runat="server">
                <script type="text/javascript">
                    //Add Prem 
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
                    //Add prem End

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                            args.set_cancel(true);
                        }
                    }

                    //Add Prem
                    function rbPrint_OnClientClicked(sender, args) {
                        if ($find("<%= rdpASODraftDate.ClientID %>").get_selectedDate() != null) {
                            $find('<%= ralpASODraftList.ClientID %>').show('<%= tblASODraftList.ClientID %>');
                            var paramlist = "+P_DRAFT_DATE=" + $find("<%= rdpASODraftDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunASODraftListReport(paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("asodraft_list", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("asodraft_list", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunASODraftListReport(paramlist, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }

                    }

                    function RunReportSuccess(retVal) {
                        if (retVal.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retVal.split("|")[1]);
                        }
                        $find('<%= ralpASODraftList.ClientID %>').hide('<%= tblASODraftList.ClientID %>');
                    }

                    function RunReportFailure(result) {
                        $find('<%= ralpASODraftList.ClientID %>').hide('<%= tblASODraftList.ClientID %>');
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
                //add prem end                                    
                </script>
            </telerik:RadScriptBlock>
            <table id="tblASODraftList" runat="server" style="height: 50px">
                <tr>
                    <td style="width: 100px" valign="top">
                        <asp:Label ID="lblASODraftDate" runat="server" Text="ASO Draft Date"></asp:Label>
                    </td>
                    <td style="width: 120px" valign="top">
                        <telerik:RadDatePicker ID="rdpASODraftDate" runat="server" Width="100px" MinDate="1800-01-01"
                            MaxDate="3000-01-01">
                            <DateInput ID="diASODraftDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblrfvASODraftDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvASODraftDate" runat="server" ErrorMessage="Please enter ASO draft date"
                            Display="Dynamic" ControlToValidate="rdpASODraftDate" ForeColor="Red" ValidationGroup="vgASODraftList"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top">
                        <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="vgASODraftList"
                            OnClientClicked="rbPrint_OnClientClicked" TabIndex="2" ToolTip="Enter value for Print">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
