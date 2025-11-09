<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FilersProductivity.aspx.vb"
    Inherits="ReportsMenu_FilersProductivity" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmFilerProductivity" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmFilerProductivity" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpFilersProductivity" runat="server" BackgroundPosition="Center"
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbFilersProductivity" runat="server">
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
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }


                function rcbUser_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("FullName"));
                    }
                    else {
                        $find("<%= rtbName.ClientID %>").set_value("ALL USERS")
                    }
                }



                function rcbUser_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbUser_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbUser_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").clear();
                        $find("<%= rtbName.ClientID %>").set_value("ALL USERS")

                    }
                }

                function rcbUser_OnClientItemsRequested(sender, args) {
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
                                    alert(sender.get_items().getItem(0).Attributes("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rbReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("ValFilerProd")) {
                        args.set_cancel(true);
                        return false;
                    }

                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        var tday = retDate;
                        if ($find("<%=rdpFromDate.ClientID %>").get_selectedDate() > tday || $find("<%=rdptoDate.ClientID %>").get_selectedDate() > tday) {
                            alert("Please Check the Date Range");
                            args.set_cancel(true);
                        }
                        else {
                            if ($find("<%= rtbName.ClientID %>").get_value() == "") {
                                $find("<%= rtbName.ClientID %>").set_value("ALL USERS");
                            }
                            $find('<%= ralpFilersProductivity.ClientID %>').show('<%= tblFilersProductivity.ClientId %>');
                            var rcbUser = $find("<%= rcbUser.ClientID %>").get_value();

                            var p_from_date = "";
                            var p_to_date = "";
                            if ($find("<%=rdpFromDate.ClientID %>").get_selectedDate() != null) {
                                var p_from_date = $find("<%=rdpFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                            }
                            if ($find("<%=rdptoDate.ClientID %>").get_selectedDate() != null) {
                                var p_to_date = $find("<%=rdptoDate.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                            }

                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            var paramlist = "+P_ORG_USR_ID=" + rcbUser + "+P_FROM_DATE=" + p_from_date + "+P_TO_DATE=" + p_to_date;
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunFilersProductivityReport(paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("filers_productivity", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("filers_productivity", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunFilersProductivityReport(paramlist, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });
                }


                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID  %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[0]);
                        return;
                    }
                    $find('<%= ralpFilersProductivity.ClientID %>').hide('<%=  tblFilersProductivity.ClientID  %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpFilersProductivity.ClientID %>').hide('<%= ralpFilersProductivity.ClientID  %>');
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
        <table id="tblFilersProductivity" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td align="left" valign="top">
                                <asp:Label ID="lblUserName" runat="server" Text="User"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbUser" MarkFirstMatch="true" Width="140px" DropDownWidth="450px"
                                    AutoPostBack="false" OnClientKeyPressing="rcbUser_OnClientKeyPressing" OnClientItemsRequesting="rcbUser_OnClientItemsRequesting"
                                    TabIndex="1" Filter="StartsWith" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true"
                                    OnClientItemsRequested="rcbUser_OnClientItemsRequested" OnClientDropDownClosed="rcbUser_OnClientDropDownClosed"
                                    OnClientSelectedIndexChanged="rcbUser_SelectedIndexChanged" runat="server">
                                    <WebServiceSettings Path="FilersProductivity.aspx" Method="GetFilersProductivity">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left">
                                                    <asp:Label ID="lblUserName" runat="server" Text="User Name"></asp:Label>
                                                </td>
                                                <td align="right" width="100px">
                                                    <asp:Label ID="lblLastName" runat="server" Text="Last Name"></asp:Label>
                                                </td>
                                                <td align="right" width="100px">
                                                    <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 110px;">
                                                               #= Text #
                                                            </td>
                                                            <td align="left" style="width: 110px;">
                                                                #= Attributes.Last_Name #     
                                                            </td>
                                                             <td align="left" style="width: 110px">
                                                                #= Attributes.First_Name #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                            <td align="left" valign="top">
                                <asp:Label ID="lblName" runat="server" Text="Name" Width="50px"></asp:Label>
                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="True" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblTransactionFromDate" runat="server" Text="Txn Date From"></asp:Label>
                            </td>
                            <td align="left" width="160px" valign="top">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px">
                                    <DateInput ID="diFromdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        ClientEvents-OnKeyPress=" RestrictEnterKey" TabIndex="2">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top" align="left">
                                <asp:Label ID="lblToDate" runat="server" Text="Through"> </asp:Label>
                                <telerik:RadDatePicker ID="rdptoDate" runat="server" Width="100px">
                                    <DateInput ID="diTodate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        ClientEvents-OnKeyPress=" RestrictEnterKey" TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <br />
                                <asp:CompareValidator ID="CVToDate" runat="server" Type="Date" ControlToValidate="rdptoDate"
                                    ControlToCompare="rdpFromDate" Operator="GreaterThanEqual" ErrorMessage="Please Check the Date Range"
                                    Display="Dynamic" Font-Bold="false" ForeColor="Red" ValidationGroup="ValFilerProd">             
                                </asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td align="center" width="600px">
                                <telerik:RadButton ID="rbReport" runat="server" Text="Report" TabIndex="4" ToolTip="Enter value for Report"
                                    OnClientClicking="rbReport_OnClientClicking" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
