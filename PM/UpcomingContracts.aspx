<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UpcomingContracts.aspx.vb"
    Inherits="PM_UpcomingContracts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUpcomingContracts" runat="server">
        <telerik:RadScriptManager ID="rsmUpcomingContracts" runat="server" EnablePageMethods= "True">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>

        <telerik:RadAjaxLoadingPanel ID="ralpUpcomingContracts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCobraDisbursementDetails" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES";
                function pageload() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function Redirecttowelcomescreen() {
                    var ur1 = location.href;
                    var ur1parts = ur1.split("/");
                    var refloc = '';
                    if (ur1parts[2].substr(9, 1) == ":") {
                        refloc = "/" + ur1parts[3];
                    }
                    window.top.location.href = ur1parts[0] + "//" + ur1parts[2] + refloc + "/welcomescreen.aspx";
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

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                        $find("<%=rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    }
                }


                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rcbGroupWithHC_OnClientSelectedIndexChanged(sender, args) {
                    if (args.get_item() != null) {
                        document.getElementById("<%= hfGrpID.ClientID %>").value = args.get_item().get_attributes().getAttribute("GrpID");
                        $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("GrpName"));
                        $find("<%=rcbHealthCenter.ClientID%>").set_value(args.get_item().get_value("hc_id"));
                        $find("<%=rcbHealthCenter.ClientID%>").set_text(sender.get_selectedItem().get_attributes().getAttribute("HCName"));
                        document.getElementById("<%= hfHealthCenter.ClientID %>").value = args.get_item().get_value("hc_id");
                        $find("<%=rcbEdAccMan.ClientID%>").set_value(args.get_item().get_value("acc_mgr_org_usr_id"));
                        $find("<%=rcbEdAccMan.ClientID%>").set_text(sender.get_selectedItem().get_attributes().getAttribute("username"));
                        document.getElementById("<%= hfAccMgrOrgUserId.ClientID %>").value = args.get_item().get_attributes().getAttribute("acc_mgr_org_usr_id");
                    }
                }

                function rcbGroupWithHC_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        document.getElementById("<%= hfHealthCenter.ClientID %>").value = "";
                        $find("<%= rcbHealthCenter.ClientID%>").set_text("");
                        sender.clearSelection();
                        $find("<%= rcbHealthCenter.ClientID%>").clearSelection();
                        $find("<%= rcbEdAccMan.ClientID%>").set_text("");
                        $find("<%= rcbEdAccMan.ClientID%>").clearSelection();
                        document.getElementById("<%= hfAccMgrOrgUserId.ClientID %>").value = "";
                    }
                }

                function rcbHealthCenter_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfHealthCenter.ClientID %>").value = "";
                        $find("<%= rcbHealthCenter.ClientID%>").set_text("");
                        $find("<%= rcbHealthCenter.ClientID%>").clearSelection();
                    }
                }

                function rcbEdAccMan_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfAccMgrOrgUserId.ClientID %>").value = "";
                        $find("<%= rcbEdAccMan.ClientID%>").set_text("");
                        $find("<%= rcbEdAccMan.ClientID%>").clearSelection();
                    }
                }

                function rcbGroupWithHC_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroupWithHC_OnClientItemsRequesting(sender, args) {
                    args.get_context()["MatchStr"] = sender.get_text();
                }

                function rcbGroupWithHC_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                // item.select();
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

                function rcbHealthCenter_OnClientItemsRequesting(sender, args) {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value != "") {
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    }
                    else {
                        if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                            alert("Please select a school");
                            args.set_cancel(true);
                        }
                    }
                }

                function rcbEdAccMan_OnClientItemsRequesting(sender, args) {
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                }

                function rcbHealthCenter_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value != "") {
                        document.getElementById("<%= hfHealthCenter.ClientID %>").value = sender.get_value();
                    }
                }

                function rcbEdAccMan_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value != "") {
                        document.getElementById("<%= hfAccMgrOrgUserId.ClientID %>").value = sender.get_value();
                    }
                }


                function rbRenewalListExcel_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
                    }
                    else {
                        if ($find("<%=rdpAsOnDate.ClientID %>").get_selectedDate() != null) {
                            $find("<%= ralpUpcomingContracts.ClientID %>").show("<%=tblUpcomingContracts.ClientID %>");
                            var grpId = document.getElementById("<%= hfGrpID.ClientID %>").value;
                            var helCenId = document.getElementById("<%= hfHealthCenter.ClientID %>").value;
                            var accMgrId = document.getElementById("<%= hfAccMgrOrgUserId.ClientID %>").value;
                            var p_as_of_date = $find("<%= rdpAsOnDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var days = $find("<%= rntbUpcomingDays.ClientID %>").get_value();
                            var date = new Date;
                            var ExcelDate = date.format("MMddHmmss");
                            var paramlist = "+P_grp_id=" + grpId + "+p_hc_id=" + helCenId + "+p_acc_mgr_org_user_id=" + accMgrId + "+p_as_of_date=" + p_as_of_date + "+p_days=" + days
                            PageMethods.RunUpcomingReport(paramlist, GetReportFileNameSuccess, GetReportFileNameFailure)
                            
                        }
                    }
                }

                function GetReportFileNameSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();

                    }
                    else {
                        alert(retval.split("|")[0]);
                        return false;
                    }
                    $find('<%= ralpUpcomingContracts.ClientID %>').hide('<%= tblUpcomingContracts.ClientID %>');
                }

                function GetReportFileNameFailure(retVal) {
                    $find('<%= ralpUpcomingContracts.ClientID %>').hide('<%= tblUpcomingContracts.ClientID %>');
                    alert(retVal.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblUpcomingContracts" runat="server">
            <tr>
                <td valign="top" style="white-space: nowrap; padding-bottom: 5px" colspan="3">
                    <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <td valign="top" style="width: 70px">
                                    <asp:Label ID="lblAsOnDate" runat="server" Text="As On Date "></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpAsOnDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                        MaxDate="01-01-3000" MinDate="01-01-1800" Width="100px">
                                        <DateInput ID="diAsOnDate" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvAsOnDate" runat="server" ControlToValidate="rdpAsOnDate"
                                        Display="Dynamic" ErrorMessage="<br/> Please select As On Date" ForeColor="Red"
                                        ValidationGroup="valDate">
                                    </asp:RequiredFieldValidator>

                                </td>
                                <td valign="top" style="width: 90px">
                                    <asp:Label ID="lblUpcomingDays" runat="server" Text="Upcoming Days ">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadNumericTextBox ID="rntbUpcomingDays" runat="server" Width="50px" Wrap="false"
                                        ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="2" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0">
                                    </telerik:RadNumericTextBox>
                                    <asp:Label ID="lblUpcomingday" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvUpcomingDays" runat="server" ControlToValidate="rntbUpcomingDays"
                                        Display="Dynamic" ErrorMessage="<br/> Please select Upcoming Days" ForeColor="Red"
                                        ValidationGroup="valDate">
                                    </asp:RequiredFieldValidator>
                                </td>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top" style="white-space: nowrap; padding-bottom: 5px" colspan="3">
                    <asp:Label ID="lblOptional" runat="server" Text="Optional Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <table>

                                    <tr>
                                        <td valign="top" style="width: 100px;">
                                            <asp:Label ID="lblGroupName" runat="server" Text="School ">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 210px;">
                                            <telerik:RadComboBox ID="rcbGroupWithHC" runat="server" Width="200px" Filter="Contains"
                                                ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select" HighlightTemplatedItems="true"
                                                EnableLoadOnDemand="true" DropDownWidth="600px" AppendDataBoundItems="true" MarkFirstMatch="true"
                                                OnClientSelectedIndexChanged="rcbGroupWithHC_OnClientSelectedIndexChanged" AutoPostBack="false" OnClientDropDownClosed="rcbGroupWithHC_OnClientDropDownClosed"
                                                OnClientKeyPressing="rcbGroupWithHC_OnClientKeyPressing" OnClientItemsRequesting="rcbGroupWithHC_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbGroupWithHC_OnClientItemsRequested" TabIndex="3">
                                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetGroupsWithHC">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                                <asp:Label ID="lblGrpNum" runat="server" Text="School #">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 230px">
                                                                <asp:Label ID="lblName" runat="server" Text="School Name">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 250px;">
                                                                <asp:Label ID="lblHCName" runat="server" Text="Health Center">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 80px;">
                                            #= Text #
                                        </td>
                                        <td align="left" valign="top" style="width: 230px; white-space: normal;">
                                            #= Attributes.GrpName #
                                        </td>
                                        <td align="left" valign="top" style="width: 250px; white-space: normal;">
                                            #= Attributes.HCName #
                                        </td>
                                    </tr>
                                </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 350px;">
                                            <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="285px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="width: 100px;">
                                            <asp:Label ID="lblHealthCenter" runat="server" Text="Health Center">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 210px">
                                            <telerik:RadComboBox ID="rcbHealthCenter" runat="server" OnClientItemsRequested="rcbGroupWithHC_OnClientItemsRequested" EnableLoadOnDemand="true"
                                                Width="200px" EmptyMessage="Select" DataTextField="hc_name" AutoPostBack="false" OnClientItemsRequesting="rcbHealthCenter_OnClientItemsRequesting"
                                                ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanged="rcbHealthCenter_OnClientSelectedIndexChanged"
                                                Filter="StartsWith" MarkFirstMatch="true" HighlightTemplatedItems="true" DataValueField="hc_id" TabIndex="4" OnClientDropDownClosed="rcbHealthCenter_OnClientDropDownClosed">
                                                <ClientItemTemplate>
                                        #= Text #
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="UpcomingContracts.aspx" Method="GetHealthCenter">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 70px" colspan="3">
                                            <asp:Label ID="lblAccountManager" runat="server" Width="110" Text="Account Manager">
                                            </asp:Label>
                                        </td>
                                        <td style="width: 70px">
                                            <telerik:RadComboBox ID="rcbEdAccMan" runat="server" DataTextField="username" DataValueField="org_usr_id" OnClientItemsRequested="rcbGroupWithHC_OnClientItemsRequested"
                                                MarkFirstMatch="true" Width="169px" DropDownWidth="200px" AutoPostBack="false" OnClientItemsRequesting="rcbEdAccMan_OnClientItemsRequesting"
                                                Filter="StartsWith" OnClientSelectedIndexChanged="rcbEdAccMan_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing" EnableLoadOnDemand="true"
                                                ChangeTextOnKeyBoardNavigation="true" EmptyMessage="select" HighlightTemplatedItems="true" TabIndex="5" OnClientDropDownClosed="rcbEdAccMan_OnClientDropDownClosed">
                                                <ClientItemTemplate>
                                        #= Text #
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="UpcomingContracts.aspx" Method="GetAccountManager">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td></td>
                        </tr>
                        <tr>
                            <td style="width: 230px"></td>
                            <td valign="top" align="center">
                                <telerik:RadButton ID="rbRenewalListExcel" runat="server" Text="Renewal List"
                                    Width="150px" ToolTip="Enter value for Renewal List" ValidationGroup="valDate"
                                    TabIndex="6" AutoPostBack="false" OnClientClicking="rbRenewalListExcel_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>


        <asp:HiddenField ID="hfGrpID" runat="server" />
        <asp:HiddenField ID="hfReportName" runat="server" />
        <asp:HiddenField ID="hfHealthCenter" runat="server" />
        <asp:HiddenField ID="hfAccMgrOrgUserId" runat="server" />
    </form>
</body>
</html>
