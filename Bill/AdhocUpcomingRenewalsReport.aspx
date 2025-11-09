<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdhocUpcomingRenewalsReport.aspx.vb" Inherits="PM_AdhocUpcomingRenewalsReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAdhocUpcomingRenewalsReport" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmAdhocUpcomingRenewalsReport" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpAdhocUpcomingRenewalsReport" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbAdhocUpcomingRenewalRpt" runat="server">
                <script type="text/javascript" language="javascript">

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                            $find("<%= rdpAsOnDate.ClientID %>").set_selectedDate(retDate);
                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });
                    }

                    // Redirect to WelcomeScreen.aspx

                    function RedirectToWelcomeScreen() {
                        var url = location.href;
                        var urlparts = url.split("/")
                        var refloc = '';
                        if (urlparts[2].substr(9, 1) == ":") {
                            refloc = "/" + urlparts[3];
                        }
                        window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                    function rcbGroup_OnSelectedIndexChanged(sender, args) {                       
                        if (sender.get_value() != "") {
                            $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                            document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                        }
                    }

                    function rcbGroup_OnDropDownClosed(sender, args) {                        
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.clearItems();
                            $find("<%= rtbGroupName.ClientID %>").set_value("");
                            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        }
                    }

                    function rcbCompany_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbCompany_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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

                    function rbGenerateReport_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgAdhocRpt")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= ralpAdhocUpcomingRenewalsReport.ClientID %>").show("<%= tblAdhocUpcomingRenewalsReport.ClientID %>");
                            var GrpId = document.getElementById("<%= hfGrpID.ClientID %>").value;
                            var CompanyId = document.getElementById("<%= hfCompanyId.ClientID %>").value;
                            var p_as_of_date = $find("<%= rdpAsOnDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var UpcomingDays = $find("<%= rntbUpcomingDays.ClientID %>").get_value();
                            var paramlist = "+P_GRP_ID=" + GrpId + "+P_ADH_INV_COMP_ID=" + CompanyId + "+P_AS_OF_DATE=" + p_as_of_date + "+P_DAYS=" + UpcomingDays
                            PageMethods.RunAdhocUpcomingRenewalsReport(paramlist, RunAdhUpcmngRenewReportSuccess, RunAdhUpcmngRenewReportFailure);
                        }
                    }

                    function RunAdhUpcmngRenewReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID%>").value = retval.split("|")[1];
                            $find("<%= rbfile.ClientID%>").click();
                        }
                        else {
                            alert(retval.split("|")[1]);
                        }
                        $find("<%= ralpAdhocUpcomingRenewalsReport.ClientID %>").hide("<%= tblAdhocUpcomingRenewalsReport.ClientID %>");
                    }

                    function RunAdhUpcmngRenewReportFailure(retval) {
                        $find("<%= ralpAdhocUpcomingRenewalsReport.ClientID %>").hide("<%= tblAdhocUpcomingRenewalsReport.ClientID %>");
                        alert(retval.get_message());
                    }

                    function rcbCompany_OnClientSelectedIndexChanged(sender, args) {                        
                        if (sender.get_value() != "") {
                            document.getElementById("<%= hfCompanyId.ClientID %>").value = sender.get_value();
                        }
                    }

                    function rcbCompany_OnClientDropDownClosed(sender, args) {                        
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.clearItems();
                            document.getElementById("<%= hfCompanyId.ClientID %>").value = sender.get_value();
                        }
                    }
                    function rcbCompany_OnClientKeyPressing(sender, args) {                        
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "10") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblAdhocUpcomingRenewalsReport" runat="server">
                <tr>
                    <td style="white-space: nowrap; padding-bottom: 5px; vertical-align: top;" colspan="5">
                        <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td style="vertical-align: middle; width: 65px">
                        <asp:Label ID="lblAsOnDate" runat="server" Text="As On Date "></asp:Label>
                    </td>
                    <td style="vertical-align: middle">
                        <telerik:RadDatePicker ID="rdpAsOnDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                            MaxDate="01-01-3000" MinDate="01-01-1800" TabIndex="1" Width="100px">
                            <DateInput ID="diAsOnDate" runat="server"  ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </td>
                    <td style="vertical-align: middle; width:100px;">
                        <asp:Label ID="lblUpcomingDays" runat="server" Text="Upcoming Days ">
                        </asp:Label>
                    </td>
                    <td>
                        <telerik:RadNumericTextBox ID="rntbUpcomingDays" runat="server" Width="50px" Wrap="false"
                            NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                            onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadNumericTextBox>
                        <asp:Label ID="lblUpcoming" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td style="vertical-align: top"></td>
                    <td style="vertical-align: top">
                        <asp:RequiredFieldValidator ID="rfvAsOnDate" runat="server" ControlToValidate="rdpAsOnDate"
                            Display="Dynamic" ErrorMessage="Please select As On Date" ForeColor="Red" ValidationGroup="vgAdhocRpt">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td style="vertical-align: top"></td>
                    <td style="vertical-align: top">
                        <asp:RequiredFieldValidator ID="rfvUpcomingDays" runat="server" ControlToValidate="rntbUpcomingDays" Display="Dynamic"
                            ErrorMessage="Please enter Upcoming Days" ForeColor="Red" ValidationGroup="vgAdhocRpt">
                        </asp:RequiredFieldValidator>
                    </td>
                </tr>
                <tr>
                    <td style="white-space: nowrap; vertical-align: top;" colspan="3">
                        <asp:Label ID="lblOptional" runat="server" Text="Optional Parameters"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td style="vertical-align: middle">
                        <asp:Label ID="lblGroupNumber" runat="server" Text="Group ">
                        </asp:Label>
                    </td>
                    <td style="vertical-align: middle">
                        <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                    </td>
                    <td style="vertical-align: middle" colspan="4">
                        <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="350px"
                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td style="vertical-align: middle">
                        <asp:Label ID="lblCompany" runat="server" Text="Company">
                        </asp:Label>
                    </td>
                    <td style="vertical-align: middle">
                        <telerik:RadComboBox ID="rcbCompany" runat="server" AutoPostBack="false" EnableLoadOnDemand="true"
                            ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequesting="rcbCompany_OnClientItemsRequesting"
                            DataValueField="adh_inv_comp_id" DataTextField="company_name" HighlightTemplatedItems="true" Filter="StartsWith"
                            MarkFirstMatch="true" AppendDataBoundItems="true" Width="150px" Wrap="false" OnClientItemsRequested="rcbCompany_OnClientItemsRequested"
                            DropDownWidth="300px" EmptyMessage="All Companies" OnClientSelectedIndexChanged="rcbCompany_OnClientSelectedIndexChanged"
                            OnClientKeyPressing="rcbCompany_OnClientKeyPressing" OnClientDropDownClosed="rcbCompany_OnClientDropDownClosed" TabIndex="4">
                            <WebServiceSettings Path="../wsAdhocInvoice.asmx" Method="AdhocCompany"></WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                </tr>
                <tr>
                    <td colspan="4" align="center">
                        <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" Width="120px" AutoPostBack="false"
                            OnClientClicking="rbGenerateReport_OnClientClicking" TabIndex="5">
                        </telerik:RadButton>
                    </td>
                    <td>
                        <asp:HiddenField ID="hfGrpId" runat="server" />
                        <asp:HiddenField ID="hfCompanyId" runat="server" />
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;"></telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
