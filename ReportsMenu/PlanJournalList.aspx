<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PlanJournalList.aspx.vb"
    Inherits="ReportsMenu_PlanJournalList" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPlanJournalList" runat="server">
    <telerik:RadScriptManager ID="rsmPlanJournalList" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPlanJournalList" runat="server" />
    <telerik:RadScriptBlock ID="rsPlanJournalList" runat="server">
        <script type="text/javascript" language="javascript">

            var alertFlag = "YES";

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

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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
                            }
                            else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find(sender.get_id().replace("rcbSSN", "rtbFirstName")).set_value(sender.get_selectedItem().get_attributes().getAttribute("first_name"));
                    $find(sender.get_id().replace("rcbSSN", "rtbName")).set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                }
            }

            function rcbSSN_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbFirstName.ClientID %>").set_value("");
                    $find("<%= rtbName.ClientID %>").set_value("");
                }
            }

            function rcbSSN_OnClientItemsRequesting(sender, args) {
                args.get_context()["match"] = sender.get_text();
            }

            function rcbSSN_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        sender.commitChanges();
                    }

                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                            return false;
                        }
                    }

                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }
            function rbPrint_OnClientClicked(sender, args) {
                $find("<%= ralpPlanJournalList.ClientID %>").show("<%= tblPlanJournalList.ClientID %>");
                var ParamList = "+P_SSN=" + $find("<%= rcbSSN.ClientID %>").get_text();
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunPlanJournalListReport(ParamList, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("plans_jn_rpt", "PDF", ParamList, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                        }
                    }

                }
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("plans_jn_rpt", "PDF", ParamList, GetReportFileNameSuccess, GetReportFileNameFailure);
                    }
                    else {
                        PageMethods.RunPlanJournalListReport(ParamList, GetReportFileNameSuccess, GetReportFileNameFailure);
                    }
                }
            }

            function GetReportFileNameSuccess(retval) {

                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }

                else {
                    alert(retval.split("|")[0]);
                }
                $find("<%= ralpPlanJournalList.ClientID %>").hide("<%= tblPlanJournalList.ClientID %>");
            }

            function GetReportFileNameFailure(retval) {
                $find("<%= ralpPlanJournalList.ClientID %>").hide("<%= tblPlanJournalList.ClientID %>");
                alert(retval.get_message());
            }
      
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblPlanJournalList" runat="server">
            <tr>
                <td width="40px" align="left">
                    <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                </td>
                <td width="180px" align="left">
                    <telerik:RadComboBox ID="rcbSSN" runat="server" AppendDataBoundItems="true" EnableLoadOnDemand="true"
                        DropDownWidth="540px" Filter="StartsWith" HighlightTemplatedItems="true" EmptyMessage=""
                        OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged" AutoPostBack="false"
                        Width="150px" TabIndex="1" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting"
                        OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed" OnClientItemsRequested="rcbSSN_OnClientItemsRequested"
                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing">
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td style="width: 100px;" align="left" valign="top">
                                        <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                    </td>
                                    <td style="width: 200px;" align="left" valign="top">
                                        <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                    </td>
                                    <td style="width: 200px;" align="left" valign="top">
                                        <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                             <table>
                                   <tr>
                                       <td align="left" style="width: 100px; " align="left" valign="top">
                                            #= Text #
                                       </td> 
                                       <td align="left" style="width: 200px; " align="left" valign="top">
                                            #= Attributes.name #     
                                       </td>
                                       <td align="left" style="width: 200px; " align="left" valign="top">
                                            #= Attributes.first_name #     
                                       </td>                                                            
                                   </tr>
                            </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="PlanJournalList.aspx" Method="GetcardSSN">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
                <td width="70px" align="left">
                    <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                </td>
                <td width="280px" align="left">
                    <telerik:RadTextBox ID="rtbFirstName" runat="server" ReadOnly="true" Width="250px"
                        ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this,event);">
                    </telerik:RadTextBox>
                </td>
                <td width="50px" align="left">
                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                </td>
                <td width="280px" align="left">
                    <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="250px" ClientEvents-OnKeyPress=" RestrictEnterKey"
                        onkeydown="PreventBackSpaceTemp(this,event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td height="30px" valign="middle">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="2" OnClientClicked="rbPrint_OnClientClicked"
                        ToolTip="Enter value for Print">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
