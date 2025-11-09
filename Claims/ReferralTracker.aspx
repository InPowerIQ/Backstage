<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReferralTracker.aspx.vb"
    Inherits="Claims_ReferralTracker" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmRefTracker" runat="server">
        <telerik:RadScriptManager ID="rsmRefTrack" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReferralTracker" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbRefTrack" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    $find("<%= rcbGroup.ClientID %>").get_inputDomElement().focus();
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

                function rcbGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {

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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert("Problem in getting Groups. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbGroup_OnClientDropDownOpening(sender, args) {
                    sender.requestItems(sender.get_text());
                }

                function rcbGroup_OnClientKeyPressing(sender, args) {
                    if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                        sender.showDropDown();
                    }
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_value();
                    $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rbGenerateExcel_OnClientClicking(sender, args) {
                    if (($find("<%=rdpInjuryFrom.ClientID %>").get_selectedDate() == null) && ($find("<%=rdpInjuryTo.ClientID %>").get_selectedDate() != null) || ($find("<%=rdpInjuryFrom.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpInjuryTo.ClientID %>").get_selectedDate() == null)) {
                    alert("Please enter both Injury Date FROM and TO")
                    return false;
                }

                if (!Page_ClientValidate("vgReferralTracker")) {
                    args.set_cancel(true);
                }

                else {
                    var grpid = document.getElementById("hfGroupId").value;
                    var injuryfrom = "";
                    var injuryto = "";
                    $find("<%=ralpReferralTracker.ClientID %>").show("<%=tblReferral.ClientID %>");
                    if (($find("<%=rdpInjuryFrom.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpInjuryTo.ClientID %>").get_selectedDate() != null)) {
                        injuryfrom = $find("<%=rdpInjuryFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        injuryto = $find("<%=rdpInjuryTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        var trdxParam = "+P_GRP_ID=" + grpid + "+P_INJ_FROM=" + injuryfrom + "+P_INJ_TO=" + injuryto;
                        PageMethods.RunReferralTrackerReport(trdxParam, RunReportSuccess, RunReportFailure);
                    }
                    return false;
                }

                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal.split("|")[1]);
                }
                $find("<%=ralpReferralTracker.ClientID %>").hide("<%=tblReferral.ClientID %>");
                    return false;

                }

                function RunReportFailure(retVal) {
                    $find("<%= ralpReferralTracker.ClientID%>").hide("<%= tblReferral.ClientID%>");
                    alert(retVal.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblReferral" style="white-space: nowrap" runat="server">
                <tr>
                    <td style="width: 80px">
                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num :" Height="20px"></asp:Label>
                    </td>
                    <td style="width: 210px">
                        <telerik:RadComboBox ID="rcbGroup" runat="server" Width="120px" DropDownWidth="300px"
                            OnClientItemsRequested="rcbGroup_OnClientItemsRequested" AppendDataBoundItems="true"
                            HighlightTemplatedItems="true" OnClientDropDownOpening="rcbGroup_OnClientDropDownOpening"
                            OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientKeyPressing="rcbGroup_OnClientKeyPressing"
                            OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" EnableLoadOnDemand="true"
                            OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                            AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true" Filter="Contains" TabIndex="1">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 80px;">
                                            <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                            </asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                               <table>
                                     <tr>
                                          <td align="left" style="width: 80px;">
                                                 #= Text #
                                           </td>
                                           <td align="left" >
                                                 #= Attributes.name #     
                                           </td>
                                     </tr>
                               </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="ReferralTracker.aspx" Method="GetGroups">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                        <asp:Label ID="lblReqToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                    <td style="width: 100px">
                        <asp:Label ID="lblName" runat="server" Text=" Name :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="320px" ClientEvents-OnKeyPress="RestrictEnterKey"
                            onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td colspan="3" style="white-space: nowrap; vertical-align: top; padding-left: 110px">
                        <asp:RequiredFieldValidator ID="rfvGroup" runat="server" ErrorMessage="Please select a group"
                            Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rtbName"
                            ValidateEmptyText="true" ForeColor="Red" ValidationGroup="vgReferralTracker"
                            Display="Dynamic"></asp:RequiredFieldValidator>
                    </td>
                </tr>
                <tr>
                    <td valign="top" style="white-space: nowrap; width: 80px;">
                        <asp:Label ID="lblInjuryDt" runat="server" Text="Injury From Date:"></asp:Label>
                    </td>
                    <td valign="top" style="white-space: nowrap; width: 80px;">
                        <telerik:RadDatePicker ID="rdpInjuryFrom" runat="server" Width="100px">
                            <DateInput ID="diInjuryDt" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event)" DateInput-DateFormat="MM-dd-yyyy"
                                DisplayDateFormat="MM-dd-yyyy" TabIndex="2">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                    <td valign="top" style="white-space: nowrap; vertical-align: top; width: 80px;">
                        <asp:Label ID="lblInjuryTo" runat="server" Text="Injury To Date:"></asp:Label>
                    </td>
                    <td valign="top" style="white-space: nowrap; width: 80px;">
                        <telerik:RadDatePicker ID="rdpInjuryTo" runat="server" Width="100px">
                            <DateInput ID="diInjuryTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event)" DateInput-DateFormat="MM-dd-yyyy"
                                DisplayDateFormat="MM-dd-yyyy" TabIndex="3">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:CompareValidator ID="cvInjDt" runat="server" Type="Date" Display="Dynamic" ControlToValidate="rdpInjuryTo"
                            Operator="GreaterThanEqual" ControlToCompare="rdpInjuryFrom" ValidationGroup="vgReferralTracker"
                            ErrorMessage=" <br/> To date should be greater than from date" ForeColor="Red"></asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td valign="top" colspan="5" align="center" style="padding-top: 5px">
                        <telerik:RadButton ID="rbGenerateXl" runat="server" Text="Generate Report" TabIndex="4"
                            AutoPostBack="false" OnClientClicking="rbGenerateExcel_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                    <td>
                        <asp:HiddenField ID="hfGroupId" runat="server" />
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
