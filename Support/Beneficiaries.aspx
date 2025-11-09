<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Beneficiaries.aspx.vb" Inherits="Support_Beneficiaries" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagPrefix="UC" TagName="ucGroupForGrid" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBeneficiaries" runat="server">
        <telerik:RadScriptManager ID="rsmBeneficiaries" runat="server" EnablePageMethods ="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpBeneficiaries" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbBeneficiaries" runat="server">
            <script type="text/javascript" lang="javascript">
                var alertFlag = "YES";
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function rcbGrp_SelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbGrpName.ClientID%>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        $find("<%= rcbPlans.ClientID %>").get_items().clear();
                        $find("<%= rcbPlans.ClientID %>").clearSelection();
                        $find("<%= rtbPlnName.ClientID%>").set_value("");
                        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                            $find("<%= rdpAsOfDate.ClientID%>").set_selectedDate(retDate);
                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });
                    }
                }

                function rcbGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID%>").set_value("");
                        $find("<%= rcbPlans.ClientID %>").get_items().clear();
                        $find("<%= rcbPlans.ClientID %>").clearSelection();
                        $find("<%= rtbPlnName.ClientID%>").set_value("");
                        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                            $find("<%= rdpAsOfDate.ClientID%>").set_selectedDate(retDate);
                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });
                    }
                }

                function rdpAsOfDate_OnValueChanged(sender, args) {
                    $find("<%= rcbPlans.ClientID %>").get_items().clear();
                    $find("<%= rcbPlans.ClientID %>").clearSelection();
                    $find("<%= rtbPlnName.ClientID%>").set_value("");
                }

                function rcbPlans_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() == "") {
                        alert("Please select Group")
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rdpAsOfDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please enter As of Date")
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= rcbPlans.ClientID %>").requestItems();
                    }
                }

                function rcbPlans_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbPlans_OnClientItemsRequesting(sender, args) {
                    if ($find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() != "") {
                        args.get_context()["GrpID"] = $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value();
                        args.get_context()["AsOfDate"] = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        args.get_context()["matchStr"] = sender.get_text();
                    }
                }

                function rcbPlans_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                item.set_selected(true);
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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert("Problem in getting Plans. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbPlnName.ClientID%>").set_value(args.get_item().get_attributes().getAttribute("description"));
                    }
                }

                function rcbPlans_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbPlnName.ClientID%>").set_value("");
                    }
                }

                function rbGenerate_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("VgGroup") || ($find("<%= rdpAsOfDate.ClientID %>").get_selectedDate() == null)) {
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        $find("<%= ralpBeneficiaries.ClientID %>").show("<%= tblBeneficiaries.ClientID %>");
                        var NewDate = new Date().format("MMddyyyyhhmmss");
                        var ParamList = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() + "+P_PLN_ID=" + $find("<%= rcbPlans.ClientID %>").get_value() + "+P_AS_OF_DATE=" + $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        PageMethods.RunBeneficiaryReport(ParamList, RunReportSuccess, RunReportFailure);
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find("<%= ralpBeneficiaries.ClientID %>").hide("<%= tblBeneficiaries.ClientID %>");
                }

                function RunReportFailure() {
                    $find("<%= ralpBeneficiaries.ClientID %>").hide("<%= tblBeneficiaries.ClientID %>");
                    alert(retval.get_message());
                }


            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblBeneficiaries" runat="server">
                <tr>
                    <td style="vertical-align: top; width: 70px;">
                        <asp:Label ID="lblGrpNum" runat="server" Text="Group : "></asp:Label>
                    </td>
                    <td style="vertical-align: top;">
                        <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                        <asp:RequiredFieldValidator ID="rfvGroup" runat="server" Display="Dynamic" ValidationGroup="VgGroup"
                            ControlToValidate="rtbGrpName" ErrorMessage="Please select Group" ForeColor="Red">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td style="vertical-align: top;">
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                            ClientEvents-OnKeyPress="RestrictEnterKey" Onkeydown="PreventBackSpaceTemp(this,event;)">
                        </telerik:RadTextBox>
                        <asp:Label ID="lblGrpMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td style="vertical-align: top">
                        <asp:Label ID="lblAsOfDate" runat="server" Text="As of Date :"></asp:Label>
                    </td>
                    <td style="vertical-align: top;">
                        <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                            Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                            <DateInput ID="diEditAsOfDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                ClientEvents-OnValueChanged="rdpAsOfDate_OnValueChanged" OnKeydown="PreventBackSpaceTemp(this,event;)"
                                TabIndex="2">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblAsOfDateMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                        <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" Display="Dynamic" ValidationGroup="VgGroup"
                            ControlToValidate="rdpAsOfDate" ErrorMessage="Please enter As of Date" ForeColor="Red">
                        </asp:RequiredFieldValidator>
                    </td>
                </tr>
                <tr>
                    <td style="vertical-align: top; width: 70px;">
                        <asp:Label ID="lblPlan" runat="server" Text="Plan : "></asp:Label>
                    </td>
                    <td style="vertical-align: top; width: 100px">
                        <telerik:RadComboBox ID="rcbPlans" runat="server" Width="150px" MarkFirstMatch="true"
                            DataValueField="pln_id" DataTextField="pln_num" TabIndex="3" DropDownWidth="610px"
                            HighlightTemplatedItems="true" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPlans_OnClientItemsRequesting"
                            OnClientItemsRequested="rcbPlans_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbPlans_OnClientSelectedIndexChanged"
                            OnClientDropDownClosed="rcbPlans_OnClientDropDownClosed" OnClientDropDownOpening="rcbPlans_OnClientDropDownOpening">
                            <WebServiceSettings Path="Beneficiaries.aspx" Method="GetPlanDetails">
                            </WebServiceSettings>
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 100px; vertical-align: top;">
                                            <asp:Label ID="lblHdrPlnNum" runat="server" Text="Plan Num"></asp:Label>
                                        </td>
                                        <td style="width: 100px; vertical-align: top;">
                                            <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                        </td>
                                        <td style="width: 100px; vertical-align: top;">
                                            <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                        </td>
                                        <td style="width: 100px; vertical-align: top;">
                                            <asp:Label ID="lblHdrPlnDesc" runat="server" Text="Pln Desc"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width:100px; vertical-align=top;">
                                            #= Text #
                                        </td>
                                        <td align="left" style="width:100px; vertical-align=top;">
                                            #= Attributes.effective_date #
                                        </td>
                                        <td align="left" style="width:100px; vertical-align=top;">
                                            #= Attributes.termination_date #
                                        </td>
                                        <td align="left" style="width:200px; vertical-align=top;">
                                            #= Attributes.description #
                                        </td>
                                    </tr>
                                </table>
                            </ClientItemTemplate>
                        </telerik:RadComboBox>
                    </td>
                    <td style="vertical-align: top;">
                        <telerik:RadTextBox ID="rtbPlnName" runat="server" ReadOnly="true" Width="300px"
                            ClientEvents-OnKeyPress="RestrictEnterKey" OnKeydown="PreventBackSpaceTemp(this,event;)">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr align="center">
                    <td colspan="3" style="vertical-align: top;">
                        <telerik:RadButton ID="rbGenerate" runat="server" Text="Generate Report" Width="100px" TabIndex="4"
                            ToolTip="Generate Report" AutoPostBack="false" OnClientClicking="rbGenerate_OnClientClicking"
                            ValidationGroup="VgGroup">
                        </telerik:RadButton>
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
