<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimsLag.aspx.vb" Inherits="ReportsMenu_ClaimsLag" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmClaimsLag" runat="server">
    <telerik:RadScriptManager ID="rsmClaimsLag" runat="server" EnablePageMethods="true"
        AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClaimsLag" runat="server" BackgroundPosition="Center"
        IsSticky="false">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbClaimsLag" runat="server">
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

            function ClaimsLag_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbGroup_OnClientItemsRequested(sender, args) {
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
            function rcbGroup_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbFromGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbFromDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                }
            }

            function rcbFromGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    $find("<%= rtbFromDesc.ClientID %>").set_value("");
                }
            }

            function rcbToGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbToGrpDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                }
            }

            function rcbToGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    $find("<%= rtbToGrpDesc.ClientID %>").set_value("");
                }
            }

            function Report_OnClientClicking(sender, args) {
                var rcbFromGroup = $find("<%= rcbFromGroup.ClientID %>").get_text();
                var rcbToGroup = $find("<%= rcbToGroup.CLientID %>").get_text();
                if (rcbFromGroup != "" && rcbToGroup != "" && rcbFromGroup.trim().localeCompare(rcbToGroup.trim()) == 1) {
                    alert("Please check the Group Number Range");
                    args.set_cancel(true);
                }
                if (!Page_ClientValidate("vgClaimsLag")) {
                    args.set_cancel(true);
                }
            }

            function rbtnGenerateExcel_OnClientClicked(sender, args) {
                $find("<%= ralpClaimsLag.ClientID%>").show("<%= tblCLaimsLag.ClientID%>");
                var param = "";                
                var forexcel = "Y";
                var IncurredDateFrom = $find("<%= rdpIncurredDateFrom.ClientID%>").get_selectedDate();
                var Through = $find("<%= rdpthrough.ClientID%>").get_selectedDate();
                var PaidDateFrom = $find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate();
                var PaidDateThrough = $find("<%= rdpPaidDateThrough.ClientID%>").get_selectedDate();
                var treaty = $find("<%= rcbTreaty.ClientID%>").get_value();
                var plantype = $find("<%= rcbPlantype.ClientID%>").get_value();
                var fromgroup = $find("<%= rcbFromGroup.ClientID%>")._text;
                var togroup = $find("<%= rcbToGroup.ClientID%>")._text;
                param = "+P_FOR_EXCEL=" + forexcel;
                if (treaty != "") {
                    param = param + "+P_TREATY_ID=" + treaty;                  
                }                
                if (plantype != "") {
                    param = param + "+P_PLN_TYP_ID=" + plantype;                    
                }
                if (fromgroup != "") {
                    param = param + "+P_FROM_GROUP_NUM=" + fromgroup;
                }
                if (togroup != "") {
                    param = param + "+P_TO_GROUP_NUM=" + togroup;               
                }
                if (IncurredDateFrom != null) {
                    param = param + "+P_FROM_incurred_DATE=" + IncurredDateFrom.format("dd-MMM-yyyy");                   
                }
                if (Through != null) {
                    param = param + "+P_TO_incurred_DATE=" + Through.format("dd-MMM-yyyy");                    
                }
                if (PaidDateFrom != null) {
                    param = param + "+P_FROM_paid_DATE=" + PaidDateFrom.format("dd-MMM-yyyy");                    
                }
                if (PaidDateThrough != null) {
                    param = param + "+P_TO_paid_DATE=" + PaidDateThrough.format("dd-MMM-yyyy");                    
                }
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.CallTRDXStoredProcedure(IncurredDateFrom.format("dd-MMM-yyyy"), Through.format("dd-MMM-yyyy"), PaidDateFrom.format("dd-MMM-yyyy"), PaidDateThrough.format("dd-MMM-yyyy"), treaty, plantype, fromgroup, togroup, RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("claims_lag", "DELIMITEDDATA+DELIMITED_HDR=NO", param, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("claims_lag", "DELIMITEDDATA+DELIMITED_HDR=NO", param, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.CallTRDXStoredProcedure(IncurredDateFrom.format("dd-MMM-yyyy"), Through.format("dd-MMM-yyyy"), PaidDateFrom.format("dd-MMM-yyyy"), PaidDateThrough.format("dd-MMM-yyyy"), treaty, plantype, fromgroup, togroup, RunReportSuccess, RunReportFailure);
                    }
                }
            }

            function rbtnGenerateReport_OnClientClicked(sender, args) {
                $find("<%= ralpClaimsLag.ClientID%>").show("<%= tblCLaimsLag.ClientID%>");
                var param = "";
                var trdxparam = "";
                var rdfparam = "";
                var forexcel = "N";
                var IncurredDateFrom = $find("<%= rdpIncurredDateFrom.ClientID%>").get_selectedDate();
                var Through = $find("<%= rdpthrough.ClientID%>").get_selectedDate();
                var PaidDateFrom = $find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate();
                var PaidDateThrough = $find("<%= rdpPaidDateThrough.ClientID%>").get_selectedDate();
                var treaty = $find("<%= rcbTreaty.ClientID%>").get_value();
                var plantype = $find("<%= rcbPlantype.ClientID%>").get_value();
                var fromgroup = $find("<%= rcbFromGroup.ClientID%>")._text;
                var togroup = $find("<%= rcbToGroup.ClientID%>")._text;
                if ($find("<%= rdpIncurredDateFrom.ClientID%>").get_selectedDate() != null) {
                    IncurredDateFrom = IncurredDateFrom.format("dd-MMM-yyyy").toUpperCase();
                }
                else {
                    IncurredDateFrom = "";
                }
                if ($find("<%= rdpthrough.ClientID%>").get_selectedDate() != null) {
                    Through = Through.format("dd-MMM-yyyy").toUpperCase();
                }
                else {
                    Through = "";
                }
                if ($find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate() != null) {
                    PaidDateFrom = PaidDateFrom.format("dd-MMM-yyyy").toUpperCase();
                }
                else {
                    PaidDateFrom = "";
                }
                if ($find("<%= rdpPaidDateThrough.ClientID%>").get_selectedDate() != null) {
                    PaidDateThrough = PaidDateThrough.format("dd-MMM-yyyy").toUpperCase();
                }
                else {
                    PaidDateThrough = "";
                }
                param = "+P_TREATY_ID=" + treaty + "+P_PLN_TYP_ID=" + plantype + "+P_FROM_GROUP_NUM=" + fromgroup + "+P_TO_GROUP_NUM=" + togroup
                rdfparam = "+P_FOR_EXCEL=" + forexcel +  param + "+P_FROM_incurred_DATE=" + IncurredDateFrom + "+P_TO_incurred_DATE=" + Through + "+P_FROM_paid_DATE=" + PaidDateFrom + "+P_TO_paid_DATE=" + PaidDateThrough;
                trdxparam =  param + "+P_FROM_INCURRED_DATE=" + IncurredDateFrom + "+P_TO_INCURRED_DATE=" + Through + "+P_FROM_PAID_DATE=" + PaidDateFrom + "+P_TO_PAID_DATE=" + PaidDateThrough;
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunClaimsLagReport(trdxparam, RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("claims_lag", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("claims_lag", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunClaimsLagReport(trdxparam, RunReportSuccess, RunReportFailure);
                    }
                }
            }


            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find('<%=rbfile.ClientID %>').click();
                }
                else {
                    alert(retval.split("|")[1]);
                    return false;
                }
                $find('<%= ralpClaimsLag.ClientID %>').hide('<%= tblCLaimsLag.ClientID %>');

            }

            function RunReportFailure(retval) {
                $find('<%= ralpClaimsLag.ClientID %>').hide('<%= tblCLaimsLag.ClientID %>');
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
    <div>
        <table id="tblCLaimsLag" runat="server" width="600px">
            <tr>
                <td width="120px" valign="top">
                    <asp:Label ID="lblForTreaty" runat="server" Text="For Treaty"></asp:Label>
                </td>
                <td colspan="3" width="480px" valign="top">
                    <telerik:RadComboBox ID="rcbTreaty" runat="server" DataSourceID="sdsTreaty" DataTextField="description"
                        TabIndex="1" DropDownWidth="450px" Width="300px" DataValueField="try_id" EnableLoadOnDemand="true"
                        EmptyMessage="Select" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                        OnClientKeyPressing="ClaimsLag_OnClientKeyPressing" AppendDataBoundItems="true"
                        Filter="StartsWith" HighlightTemplatedItems="true">
                        <HeaderTemplate>
                            <table style="width: 400px">
                                <tr>
                                    <td align="left">
                                        <asp:Label ID="lblHeaderDesc" runat="server" Text="Description"></asp:Label>
                                    </td>
                                    <td style="width: 80px;" align="left">
                                        <asp:Label ID="lblHeaderEffDate" runat="server" Text="Eff Date"></asp:Label>
                                    </td>
                                    <td style="width: 80px;" align="left">
                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ItemTemplate>
                            <table style="width: 400px">
                                <tr>
                                    <td align="left" valign="top">
                                        <asp:Label ID="lblItemDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'> </asp:Label>
                                    </td>
                                    <td style="width: 80px;" align="left" valign="top">
                                        <asp:Label ID="lblItemEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("effective_date") %>'> </asp:Label>
                                    </td>
                                    <td style="width: 80px;" align="left" valign="top">
                                        <asp:Label ID="lblItemTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("termination_date") %>'> </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </ItemTemplate>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblPlanType" runat="server" Text="Plan Type"></asp:Label>
                </td>
                <td colspan="3" valign="top">
                    <telerik:RadComboBox ID="rcbPlantype" runat="server" DataSourceID="sdsPlanType" DataTextField="pln_typ_code"
                        TabIndex="2" Width="120px" EmptyMessage="Select" DataValueField="pln_typ_id"
                        OnClientKeyPressing="ClaimsLag_OnClientKeyPressing" Filter="StartsWith" EnableLoadOnDemand="true"
                        MarkFirstMatch="true" HighlightTemplatedItems="true" AppendDataBoundItems="true"
                        ChangeTextOnKeyBoardNavigation="true">
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblFromGroup" runat="server" Text="From Group"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbFromGroup" runat="server" EmptyMessage="" EnableLoadOnDemand="true"
                        DropDownWidth="520" TabIndex="3" AppendDataBoundItems="true" MarkFirstMatch="true"
                        Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                        OnClientItemsRequested="rcbGroup_OnClientItemsRequested" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                        OnClientDropDownClosed="rcbFromGroup_OnClientDropDownClosed" Width="120px" OnClientKeyPressing="ClaimsLag_OnClientKeyPressing"
                        OnClientSelectedIndexChanged="rcbFromGroup_OnClientSelectedIndexChanged">
                        <HeaderTemplate>
                            <table style="width: 480px">
                                <tr>
                                    <td style="width: 150px;" align="left">
                                        <asp:Label ID="lblHeaderGroupNum" runat="server" Width="100px" Text="Group Num"></asp:Label>
                                    </td>
                                    <td style="width: 330px;" align="left">
                                        <asp:Label ID="lblHeaderName" runat="server" Width="100px" Text="Name"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                                                <table style="width: 480px">
                                                    <tr>
                                                        <td style="width: 150px;">
                                                            #= Text #
                                                        </td>
                                                        <td style="width: 330px;">
                                                             #= Attributes.name # 
                                                        </td>
                                                    </tr>
                                                </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbGetGrp">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
                <td colspan="2" valign="top">
                    <telerik:RadTextBox ID="rtbFromDesc" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                        Width="300px" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblToGroup" runat="server" Text="To Group"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbToGroup" runat="server" EmptyMessage="" EnableLoadOnDemand="true"
                        DropDownWidth="520" TabIndex="4" AppendDataBoundItems="true" MarkFirstMatch="true"
                        Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                        OnClientItemsRequested="rcbGroup_OnClientItemsRequested" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                        OnClientSelectedIndexChanged="rcbToGroup_OnClientSelectedIndexChanged" Width="120px"
                        OnClientDropDownClosed="rcbToGroup_OnClientDropDownClosed" OnClientKeyPressing="ClaimsLag_OnClientKeyPressing">
                        <HeaderTemplate>
                            <table style="width: 480px">
                                <tr>
                                    <td style="width: 150px;" align="left">
                                        <asp:Label ID="lblHeaderGroupNum" runat="server" Width="100px" Text="Group Num"></asp:Label>
                                    </td>
                                    <td style="width: 330px;" align="left">
                                        <asp:Label ID="lblHeaderName" runat="server" Width="100px" Text="Name"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                                                <table style="width: 480px">
                                                    <tr>
                                                        <td style="width: 150px;">
                                                            #= Text #
                                                        </td>
                                                        <td style="width: 330px;">
                                                             #= Attributes.name # 
                                                        </td>
                                                    </tr>
                                                </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbGetGrp">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
                <td colspan="2" valign="top">
                    <telerik:RadTextBox ID="rtbToGrpDesc" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                        Width="300px" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblIncurredDateFrom" runat="server" Text="Incurred Date - From"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpIncurredDateFrom" runat="server" Width="110px">
                        <DateInput ID="diIncurredDateFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="5"
                            ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManIncurredDateFrom" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
                <td width="60px" valign="top">
                    <asp:Label ID="lblThrough" runat="server" Text="through"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpthrough" runat="server" Width="110px">
                        <DateInput ID="dithrough" runat="server" DateFormat="MM-dd-yyyy" TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManthrough" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td valign="top">
                    <asp:RequiredFieldValidator ID="rfvIncurredDateFrom" runat="server" ControlToValidate="rdpIncurredDateFrom"
                        ValidationGroup="vgClaimsLag" InitialValue="" ErrorMessage="Please enter the <br/> Incurred Date Range"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                </td>
                <td>
                </td>
                <td valign="top">
                    <asp:RequiredFieldValidator ID="rfvThrough" runat="server" ControlToValidate="rdpthrough"
                        ValidationGroup="vgClaimsLag" InitialValue="" ErrorMessage="Please enter the <br/> Incurred Date Range"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td>
                </td>
                <td>
                </td>
                <td valign="top">
                    <asp:CompareValidator ID="cvIncurredDateFrom" runat="server" ControlToCompare="rdpIncurredDateFrom"
                        ControlToValidate="rdpthrough" Operator="GreaterThanEqual" Type="Date" ForeColor="Red"
                        Display="Dynamic" ErrorMessage="Please enter the Incurred Date Range" ValidationGroup="vgClaimsLag">
                    </asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblPaidDateFrom" runat="server" Text="Paid Date - From"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpPaidDateFrom" runat="server" Width="110px">
                        <DateInput ID="diPaidDateFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="7"
                            ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManPaidDateFrom" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
                <td width="60px" valign="top">
                    <asp:Label ID="lblPaidDateThrogh" runat="server" Text="through"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpPaidDateThrough" runat="server" Width="110px">
                        <DateInput ID="diPaidDateThrough" runat="server" DateFormat="MM-dd-yyyy" TabIndex="8"
                            ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManPaidDateThrough" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td valign="top">
                    <asp:RequiredFieldValidator ID="rfvPaidDateFrom" runat="server" ControlToValidate="rdpPaidDateFrom"
                        ValidationGroup="vgClaimsLag" InitialValue="" ErrorMessage="Please enter the <br/> Paid Date Range"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                </td>
                <td>
                </td>
                <td valign="top">
                    <asp:RequiredFieldValidator ID="rfvPaidDateThrough" runat="server" ControlToValidate="rdpPaidDateThrough"
                        ValidationGroup="vgClaimsLag" InitialValue="" ErrorMessage="Please enter the <br/> Paid Date Range"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td>
                </td>
                <td>
                </td>
                <td valign="top">
                    <asp:CompareValidator ID="cvPaidDateFrom" runat="server" ControlToCompare="rdpPaidDateFrom"
                        ControlToValidate="rdpPaidDateThrough" Operator="GreaterThanEqual" Type="Date"
                        ForeColor="Red" Display="Dynamic" ErrorMessage="Please enter the Paid Date Range"
                        ValidationGroup="vgClaimsLag">
                    </asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <table>
                        <tr>
                            <td width="115px">
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbtnGenerateExcel" runat="server" Text="Generate Excel" TabIndex="9"
                                    ValidationGroup="vgClaimsLag" ToolTip="Enter value for Generate Excel" OnClientClicking="Report_OnClientClicking"
                                    OnClientClicked="rbtnGenerateExcel_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbtnGenerateReport" runat="server" Text="Generate Report"
                                    ValidationGroup="vgClaimsLag" OnClientClicking="Report_OnClientClicking" OnClientClicked="rbtnGenerateReport_OnClientClicked"
                                    ToolTip="Enter value for Generate Report" TabIndex="10">
                                </telerik:RadButton>
                            </td>
                            <td>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:SqlDataSource ID="sdsTreaty" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand=" SELECT
                                  try_id
                                , description
                                , TO_CHAR(effective_date,'dd-MON-yyyy')    effective_date
                                , TO_CHAR(termination_date,'dd-MON-yyyy')  termination_date
                           FROM 
                                treaties
                           ORDER BY
                                description ASC, effective_date DESC"></asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsPlanType" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
                                  pln_typ_id
                                , pln_typ_code
                           FROM 
                                plan_types
                           ORDER BY
                                pln_typ_code"></asp:SqlDataSource>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
