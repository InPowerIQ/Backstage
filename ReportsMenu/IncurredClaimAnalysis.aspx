<%@ Page Language="VB" AutoEventWireup="false" CodeFile="IncurredClaimAnalysis.aspx.vb"
    Inherits="ReportsMenu_IncurredClaimAnalysis" %>

<%@ Register Src="~/Tools/ucBankAccForGrid.ascx" TagName="ucBankAccForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmInCurredClaimAnalysis" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmIncurredClaimAnalysis" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpIncurredClaimAnalysis" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramIncurredClaimAnalysis" runat="server">
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbIncurredClaimAnalysis" runat="server">
                <script type="text/javascript" language="javascript">
                    var alertFlag = "";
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

                    function rcbBankAcc_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbDescription.ClientID  %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("Description"));
                            if (document.getElementById("<%= hfBNKID.ClientID %>").value != sender.get_value()) {
                                document.getElementById("<%= hfBNKID.ClientID %>").value = sender.get_value();
                                var rcbGroup = $find("<%= rcbGroup.ClientID %>");
                                rcbGroup.clearSelection();
                                rcbGroup.get_items().clear();
                                $find("<%= rtbname.ClientID %>").set_value("");
                            }
                        }
                    }


                    function rcbBankAcc_DropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbDescription.ClientID %>").clear();
                            document.getElementById("<%= hfBNKID.ClientID %>").value = "";
                            var rcbGroup = $find("<%= rcbGroup.ClientID %>");
                            rcbGroup.clearSelection();
                            rcbGroup.get_items().clear();
                            $find("<%= rtbname.ClientID %>").set_value("");

                        }
                    }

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

                    function getRadWindow() {
                        var oWindow = null;
                        if (window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }

                    function rbReport_OnClientClicking(sender, args) {
                        if (document.getElementById("<%= hfBNKID.ClientID %>").value == "") {
                            alert("Please select the Bank Account");
                            args.set_cancel(true);
                        }
                        else if (!Page_ClientValidate("ValInCurredDate")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= ralpIncurredClaimAnalysis.ClientID %>").show("<%=tblIncurrclaimAnalysis.ClientID %>");
                            var rcbbankacc = $find("<%=ucBankAccForGrid.ClientID%>" + "_rcbBankAcc").get_value();
                            var fromdate = $find("<%=rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            var todate = $find("<%=rdptoDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var group = $find("<%=rcbGroup.ClientID %>").get_value();
                            paramlist = "+P_BNK_ACC_ID=" + rcbbankacc + "+P_GRP_ID=" + group + "+P_FROM_PAID_DATE=" + fromdate + "+P_TO_PAID_DATE=" + todate;

                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunIncClaimAnalysis(paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("inc_claim_analysis", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("inc_claim_analysis", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunIncClaimAnalysis(paramlist, RunReportSuccess, RunReportFailure);
                                }
                            }

                             }
                    }

                    function rcbGroup_OnClientKeyPressing(sender, args) {

                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_text());
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbGroup_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                                var item = sender.findItemByValue(sender.get_value());
                                if (item != null) {
                                    item.select();
                                }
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

                    function rcbGroup_OnClientItemsRequesting(sender, args) {

                        args.get_context()["bnk_acc_id"] = document.getElementById("<%= hfBNKID.ClientID %>").value
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbGroup_DropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbname.ClientID %>").clear();

                        }
                    }


                    function rcbGroup_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbname.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));

                        }
                    }

                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                            $find("<%=rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retval.split("|")[0]);
                            return false;
                        }
                        $find('<%= ralpIncurredClaimAnalysis.ClientID %>').hide('<%= tblIncurrclaimAnalysis.ClientID %>');
                    }

                    function RunReportFailure(retval) {
                        $find('<%= ralpIncurredClaimAnalysis.ClientID %>').hide('<%= tblIncurrclaimAnalysis.ClientID %>');
                        alert(retval.get_message());
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblIncurrclaimAnalysis" runat="server">
                <tr>
                    <td>
                        <table id="tblIncurredClaimAnalysis" runat="server">
                            <tr>
                                <td width="100px" valign="top">
                                    <asp:Label ID="lblBankAccount" runat="server" Text="Bank Account: "></asp:Label>
                                </td>
                                <td valign="top" width="175px">
                                    <uc:ucBankAccForGrid ID="ucBankAccForGrid" runat="server"></uc:ucBankAccForGrid>
                                </td>
                                <td valign="top" colspan="2" style="width: 300px">
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" ReadOnly="true" Width="300px"
                                        ClientEvents-OnKeyPress=" RestrictEnterKey" MaxLength="40" onkeydown="PreventBackSpaceTemp(this,event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td width="100px" valign="top">
                                    <asp:Label ID="lblGroupname" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbGroup" MarkFirstMatch="true" Width="150px" DropDownWidth="450px"
                                        AutoPostBack="false" OnClientKeyPressing="rcbGroup_OnClientKeyPressing" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                        Filter="StartsWith" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true"
                                        TabIndex="2" OnClientItemsRequested="rcbGroup_OnClientItemsRequested" runat="server"
                                        OnClientSelectedIndexChanged="rcbGroup_SelectedIndexChanged">
                                        <WebServiceSettings Path="IncurredClaimAnalysis.aspx" Method="GetIncurredClaimAnalysis">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td alifn="left" style="width: 110px;">
                                            #= Text #
                                            </td>
                                            <td align="left" style="width: 250px;">
                                                #= Attributes.name #
                                             </td>
                                         </tr>
                                         </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="top" colspan="2" style="width: 300px">
                                    <telerik:RadTextBox ID="rtbname" runat="server" ReadOnly="true" Width="300px" ClientEvents-OnKeyPress=" RestrictEnterKey"
                                        MaxLength="40" onkeydown="PreventBackSpaceTemp(this,event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblFromPaidDate" runat="server" Text="From Paid Date: "></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px">
                                        <DateInput ID="diFromdate" runat="server" TabIndex="3" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblMandFromdate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                        Display="Dynamic" ErrorMessage="Please enter the Paid Date Range" ForeColor="Red"
                                        ValidationGroup="ValInCurredDate"></asp:RequiredFieldValidator>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblToDate" runat="server" Text="To Paid Date:"> </asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdptoDate" runat="server" Width="100px">
                                        <DateInput ID="diTodate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4" DisplayDateFormat="MM-dd-yyyy">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblManTodate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                        Display="Dynamic" ErrorMessage="<br/>Please enter the Paid Date Range" ForeColor="Red"
                                        ValidationGroup="ValInCurredDate"></asp:RequiredFieldValidator>
                                    <asp:CompareValidator ID="CVDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                                        ControlToCompare="rdpFromDate" Operator="GreaterThanEqual" ErrorMessage="<br/>Please check the Paid Date Range"
                                        Display="Dynamic" Font-Bold="false" ForeColor="Red" ValidationGroup="ValInCurredDate">             
                                    </asp:CompareValidator>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td align="center" width="500px" valign="top">
                                    <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" ToolTip="Enter value for Generate Report"
                                        TabIndex="5" OnClientClicking="rbReport_OnClientClicking" ValidationGroup="ValInCurredDate">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfBNKID" runat="server" />
                                    <asp:HiddenField ID="hfParam" runat="server" />
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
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
