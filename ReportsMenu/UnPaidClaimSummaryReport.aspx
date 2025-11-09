<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UnPaidClaimSummaryReport.aspx.vb"
    Inherits="ReportsMenu_UnPaidClaimSummaryReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUnpaidClaimSummaryReport" runat="server">
    <telerik:RadScriptManager ID="rsmUnpaidClaimSummaryReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpUnpaidClaimSummaryReport" runat="server" />
    <telerik:RadScriptBlock ID="rsbUnpaidClaimSummaryReport" runat="server">
        <script type="text/javascript" language="javascript">

            var alertFlag = "YES";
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

            function UnpaidClaimSummaryReport_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbTreaty_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function UnpaidClaimSummaryReport_OnClientItemsRequested(sender, args) {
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

            function rcbTreaty_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbTreaty.clientID %>").set_value(args.get_item().get_attributes().getAttribute("CarrierFull"));
                }
            }

            function rcbTreaty_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbTreaty.clientID %>").clear();
                    sender.clearItems();
                    sender.clearSelection();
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function rcbGroupSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbGroupName.clientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                }
            }

            function rcbGroupOnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGroupName.clientID %>").clear();
                    sender.clearItems();
                    sender.clearSelection();
                }
            }

            function rcbPlanType_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }



            function rcbPlanType_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {  
                    $find("<%= rtbPlanType.clientID %>").set_value(args.get_item().get_attributes().getAttribute("description"));
                }
            }

            function rcbPlanType_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbPlanType.clientID %>").clear();
                    sender.clearItems();
                    sender.clearSelection();
                }
            }

            function btnPrint_OnClientClicked(sender, args) {
                var recFromDate = "";
                var recToDate = "";
                $find("<%= ralpUnpaidClaimSummaryReport.ClientID %>").show("<%=tblUnpaidClaimSummaryReport.ClientID %>");
                var rcbTreaty = $find("<%= rcbTreaty.ClientID %>").get_value();
                var rtbTreaty = $find("<%= rtbTreaty.ClientID %>")._text;
                var groupID = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                var rcbPlanTypeValue = $find("<%= rcbPlanType.ClientID %>").get_value();
                var groupName = $find("<%= rtbGroupName.ClientID%>").get_value();
                if ($find("rdpIncurredFrmDate").get_dateInput().get_selectedDate() != null) {
                    recFromDate = $find("rdpIncurredFrmDate").get_dateInput().get_selectedDate().format("MM-dd-yyyy");
                }
                if ($find("rdpIncurredToDate").get_dateInput().get_selectedDate() != null) {
                    recToDate = $find("rdpIncurredToDate").get_dateInput().get_selectedDate().format("MM-dd-yyyy");
                }
                var rdfParamList = "+P_TRY_ID=" + rcbTreaty + "+P_GRP_ID=" + groupID + "+P_PLN_TYP_ID=" + rcbPlanTypeValue + "+P_INCURRED_DATE_FROM=" + recFromDate + "+P_INCURRED_DATE_TO=" + recToDate + "+P_TRY_NAME=" + rtbTreaty + "+P_GRP_NUM=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text() + "+P_GRP_NAME=" + groupName + "+P_PLN_TYP_CODE=" + $find("<%= rcbPlanType.ClientID %>").get_text();
                var trdxParamList = "+P_TRY_ID=" + rcbTreaty + "+P_GRP_ID=" + groupID + "+P_PLN_TYP_ID=" + rcbPlanTypeValue + "+P_INCURRED_DATE_FROM=" + recFromDate + "+P_INCURRED_DATE_TO=" + recToDate;
                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunUnpaidClaimSummaryReport(trdxParamList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("unpaid_clm_sum_rep", "PDF", rdfParamList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("unpaid_clm_sum_rep", "PDF", rdfParamList, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunUnpaidClaimSummaryReport(trdxParamList, RunReportSuccess, RunReportFailure);
                        }
                    }
                return false;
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
                $find('<%= ralpUnpaidClaimSummaryReport.ClientID %>').hide('<%= tblUnpaidClaimSummaryReport.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpUnpaidClaimSummaryReport.ClientID %>').hide('<%= tblUnpaidClaimSummaryReport.ClientID %>');
                alert(retval.get_message());
            }
            
            function rbPrint_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valUnClmSumRpt")) {
                    args.set_cancel(true);
                    return false;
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
        </script>
    </telerik:RadScriptBlock>
    <table id="tblUnpaidClaimSummaryReport" runat="server" width="100%">
        <tr>
            <td>
                <table>
                    <tr>
                        <td valign="top">
                            <asp:Label runat="server" ID="lblTreaty" Width="100px" Text="Treaty"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadComboBox ID="rcbTreaty" runat="server" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                                TabIndex="1" Width="152px" EmptyMessage="Select" MarkFirstMatch="true" Filter="StartsWith"
                                DropDownWidth="620px" DataTextField="ssn" AutoPostBack="false" EnableLoadOnDemand="true"
                                OnClientItemsRequesting="rcbTreaty_OnClientItemsRequesting" OnClientKeyPressing="UnpaidClaimSummaryReport_OnClientKeyPressing"
                                OnClientItemsRequested="UnpaidClaimSummaryReport_OnClientItemsRequested" OnClientDropDownClosed="rcbTreaty_OnClientDropDownClosed"
                                OnClientSelectedIndexChanged="rcbTreaty_OnClientSelectedIndexChanged" ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 200px;">
                                                <asp:Label ID="lblDesc" runat="server" Text="Treaty">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 300px;">
                                                <asp:Label ID="lblCarrier" runat="server" Text="Carrier">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 100px;">
                                                <asp:Label ID="lblTryID" runat="server" Text="Try ID">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td  valign="top"align="left" style="width: 200px;">
                                                                               #= Text #
                                                                         </td>
                                                                             <td  valign="top"align="left" style="width: 300px;" >
                                                                                   #= Attributes.CarrierFull #     
                                                                                  </td>
                                                                                  <td  valign="top"align="left" style="width: 100px;" >
                                                                                    #= Value #     
                                                                                  </td>
                                                                                  
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="UnPaidClaimSummaryReport.aspx" Method="Get_Treaties">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top" colspan="2">
                            <telerik:RadTextBox runat="server" ID="rtbTreaty" Width="350px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <asp:Label runat="server" ID="lblPlanType" Width="80px" Text="Plan Type"></asp:Label>
                        </td>
                        <td valign="top"> 
                            <telerik:RadComboBox ID="rcbPlanType" runat="server" AppendDataBoundItems="true"
                                HighlightTemplatedItems="true" TabIndex="2" Width="152px" EmptyMessage="Select"
                                MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="520px" DataTextField="ssn"
                                AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPlanType_OnClientItemsRequesting"
                                OnClientKeyPressing="UnpaidClaimSummaryReport_OnClientKeyPressing" OnClientItemsRequested="UnpaidClaimSummaryReport_OnClientItemsRequested"
                                OnClientDropDownClosed="rcbPlanType_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbPlanType_OnClientSelectedIndexChanged"
                                ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 150px;">
                                                <asp:Label ID="lblPlnType" runat="server" Text="Code">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 350px;">
                                                <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td  valign="top"align="left" style="width: 150px;">
                                                                               #= Text #
                                                                        </td>
                                                                        <td  valign="top"align="left" style="width: 350px;">
                                                                              #= Attributes.description #   
                                                                        </td>
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="UnPaidClaimSummaryReport.aspx" Method="GetPlanType">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top" colspan="2">
                            <telerik:RadTextBox runat="server" ID="rtbPlanType" Width="350px" ReadOnly="true"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <asp:Label runat="server" ID="lblGrp" Width="80px" Text="Group"></asp:Label>
                        </td>
                        <td valign="top" style="white-space: nowrap">
                            <table cellpadding="0">
                                <tr>
                                    <td>
                                        <uc:ucGroupForGrid runat="server" ID="ucGroupForGrid" />
                                    </td>
                                </tr>
                            </table>
                        </td>
                        <td valign="top" colspan="2">
                            <telerik:RadTextBox runat="server" ID="rtbGroupName" Width="350px" ReadOnly="true"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4" valign="top">
                            <table>
                                <tr>
                                    <td valign="top" style="white-space: nowrap">
                                        <asp:Label runat="server" ID="lblIncurredFrmDate" Width="100px" Text="Received From"></asp:Label>
                                    </td>
                                    <td colspan="2" valign="top" style="white-space: nowrap">
                                        <telerik:RadDatePicker ID="rdpIncurredFrmDate" runat="server" MaxDate="01-01-3000"
                                            DateInput-TabIndex="4" MinDate="01-01-1800"  
                                            onkeydown="PreventBackSpaceTemp(this, event);" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                             <DateInput ID="diIncurFromDate" runat="server"  ClientEvents-OnKeyPress="RestrictEnterKey"/>
                                        </telerik:RadDatePicker>
                                    </td>
                                    <td align="right" valign="top">
                                        <asp:Label runat="server" ID="lblIncurredToDate" Width="30px" Text="To"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadDatePicker ID="rdpIncurredToDate" runat="server" MaxDate="01-01-3000"
                                            DateInput-TabIndex="5" MinDate="01-01-1800" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                            <DateInput ID="diIncurToDate" runat="server"  ClientEvents-OnKeyPress="RestrictEnterKey"/>
                                        </telerik:RadDatePicker>
                                        <asp:CompareValidator ID="cvTo" runat="server" ControlToValidate="rdpIncurredToDate"
                                            Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="valUnClmSumRpt"
                                            ForeColor="Red" Type="Date" ControlToCompare="rdpIncurredFrmDate" ErrorMessage="<br>To Date should be greater than From Date"></asp:CompareValidator>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                        </td>
                        <td valign="top">
                            <telerik:RadButton runat="server" ID="rbPrint" Text="Generate Report" AutoPostBack="false"
                                ToolTip="Enter value of Generate Report" OnClientClicked="btnPrint_OnClientClicked" ValidationGroup="valUnClmSumRpt"
                                TabIndex="6" OnClientClicking="rbPrint_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
   <table>
            <tr>
                <td>
                    <asp:HiddenField ID="hfparam" runat="server" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                    <telerik:RadButton ID="rbfile" runat="server" Style="display: none;">
                    </telerik:RadButton>                
                </td>
            </tr>
        </table>
    </form>
</body>
</html>
