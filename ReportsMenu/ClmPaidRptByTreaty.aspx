<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClmPaidRptByTreaty.aspx.vb"
    Inherits="ReportsMenu_ClmPaidRptByTreaty" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formTreaty" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmclmRptByTry" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpClmRptByTry" runat="server" />
        <telerik:RadScriptBlock ID="rsbClmRptByTry" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function GroupSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                        $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGroups_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["TryID"] = document.getElementById("<%= hfTryID.ClientID %>").value;
                }

                function rcbGroups_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = ""
                        sender.clearSelection();
                    }
                }

                var alertFlag = "YES";

                function rcbGroups_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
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

                function rcbTreaties_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= hfTryID.ClientID %>").value = sender.get_value();
                        $find("<%= rcbGroups.ClientID %>").clearSelection();
                        $find("<%= rcbGroups.ClientID %>").get_items().clear();
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = ""
                    }
                }

                function rcbTreaties_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.set_value("");
                        document.getElementById("<%= hfTryID.ClientID %>").value = ""
                        sender.clearSelection();
                    }
                }

                function rbGenReport_OnClientClicked(sender, args) {
                   if ($find("<%= rcbTreaties.ClientID %>").get_value() != "") {
                        $find("<%= ralpClmRptByTry.ClientID %>").show("<%=tblClmRptByTry.ClientID %>");
                        var thresholdAmt = $find("<%=rntbThresholdamt.ClientID %>").get_value();
                        var treaty = $find("<%= rcbTreaties.ClientID %>").get_value();
                        var groupID = document.getElementById("<%= hfGroupId.ClientID%>").value;
                        var paramList = "+P_TRY_ID=" + treaty + "+P_GRP_ID=" + groupID + "+P_THRESHOLD_AMOUNT=" + thresholdAmt;
                         // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunClaimsPaidReportByTreatyReport(paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("claims_paid_report_by_treaty", "EXCEL", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("claims_paid_report_by_treaty", "EXCEL", paramList, RunReportSuccess, RunReportFailure);

                            }
                            else {
                                PageMethods.RunClaimsPaidReportByTreatyReport(paramList, RunReportSuccess, RunReportFailure);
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
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpClmRptByTry.ClientID %>').hide('<%= tblClmRptByTry.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpClmRptByTry.ClientID %>').hide('<%= tblClmRptByTry.ClientID %>');
                    alert(retval.get_message());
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
        <table id="tblClmRptByTry" runat="server">
            <tr>
                <td>
                    <table runat="server">
                        <tr>
                            <td>
                                <asp:Label ID="lblReqParams" runat="server" Text="[ Required Parameters ]"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblTrty" runat="server" Text="Treaty :"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbTreaties" runat="server" MarkFirstMatch="true" DataSourceID="sdsTreaties"
                                    OnClientKeyPressing="OnClientKeyPressing" TabIndex="1" Width="410px" OnClientDropDownClosed="rcbTreaties_OnClientDropDownClosed"
                                    HighlightTemplatedItems="true" Filter="StartsWith" OnClientSelectedIndexChanged="rcbTreaties_OnClientSelectedIndexChanged"
                                    EmptyMessage="Select" AppendDataBoundItems="true" DropDownWidth="500px" EnableLoadOnDemand="true"
                                    DataTextField="Description" DataValueField="Try_id">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 240px;">
                                                    <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 120px;">
                                                    <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <td>
                                                <tr>
                                                    <td align="left" style="width: 260px;">
                                                        <asp:Label ID="lblDescTxt" runat="server" SkinID="NoBold" Text='<%#Eval("Description")%>'></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 130px;">
                                                        <asp:Label ID="lblEffDateTxt" runat="server" SkinID="NoBold" Text='<%#Eval("eff_date")%>'></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 100px;">
                                                        <asp:Label ID="lblTermDtTxt" runat="server" SkinID="NoBold" Text='<%#Eval("term_date")%>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </td>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvTreaty" runat="server" ErrorMessage="Please select a Treaty"
                                    Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rcbTreaties"
                                    ValidateEmptyText="true" ForeColor="Red" Display="Dynamic" ValidationGroup="vgValidation"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblThrAmt" runat="server" Text="Threshold Amount :"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadNumericTextBox ID="rntbThresholdamt" runat="server" Width="160px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="2" Value="10000" MaxLength="9" NumberFormat-GroupSeparator="," NumberFormat-DecimalDigits="0">
                                </telerik:RadNumericTextBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblOptParams" runat="server" Text="[ Optional Parameters ]"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblGrp" runat="server" Text="Group :"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbGroups" runat="server" DataTextField="GRP_NUM" DataValueField="GRP_ID"
                                    TabIndex="3" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                    OnClientSelectedIndexChanged="GroupSelectedIndexChanged" EnableLoadOnDemand="true"
                                    OnClientDropDownClosed="rcbGroups_OnClientDropDownClosed" EmptyMessage="Select"
                                    MarkFirstMatch="true" OnClientItemsRequesting="rcbGroups_OnClientItemsRequesting"
                                    Width="160px" DropDownWidth="480px" OnClientItemsRequested="rcbGroups_OnClientItemsRequested"
                                    ChangeTextOnKeyBoardNavigation="true">
                                    <WebServiceSettings Method="GetGroup" Path="ClmPaidRptByTreaty.aspx">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table id="tblHead" runat="server" width="400px">
                                            <tr>
                                                <td align="left" style="width: 150px;">
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 200px;">
                                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                        <table id="tblitemNw" runat="server" width="400px">
                            <td>
                                <tr>
                                     <td valign="top" width="160px">
                                        #= Text #
                                    </td>
                                    <td valign="top">
                                        #= Attributes.name #
                                    </td>
                                </tr>
                            </td>
                        </table>
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="250px" ReadOnly="true"
                                    onkeydown="PreventBackSpaceTemp(this,event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table width="550px" id="tblReport">
                        <tr align="center">
                            <td>
                                <telerik:RadButton ID="rbGenReport" runat="server" Text="Generate Report" OnClientClicked="rbGenReport_OnClientClicked"
                                    TabIndex="4" ToolTip="Enter value for Generate Report" ValidationGroup="vgValidation">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfGroupId" runat="server" />
                                <asp:HiddenField ID="hfTryID" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
       <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
        <asp:SqlDataSource ID="sdsTreaties" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="Select
                                Try_id
                                , description
                                , TO_CHAR(effective_date, 'MM-dd-yyyy') eff_date
                                , TO_CHAR(termination_date, 'MM-dd-yyyy') term_Date
                            FROM
                                Treaties
                            ORDER BY
                                effective_Date desc , description"></asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
