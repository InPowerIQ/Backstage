<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UnPaidClaimDetails.aspx.vb"
    Inherits="ReportsMenu_UnPaidClaimDetails" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .clsBorderTd
        {
            border-right: #cbdff2 1px solid;
            border-top: #cbdff2 1px solid;
            border-left: #cbdff2 1px solid;
            border-bottom: #cbdff2 1px solid;
        }
    </style>
</head>
<body>
    <form id="frmUnpaidClmDetails" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpUnpaidClmDetails" runat="server" />
    <telerik:RadScriptManager ID="rsmUnpaidClmDetails" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsbUnpaidClmDetails" runat="server">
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

            function UnpaidClmDetails_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbTreaty_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }


            function rcbTreaty_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbTreaty.clientID %>").set_value(args.get_item().get_attributes().getAttribute("CarrierFull"));
                }
            }

            function rcbTreaty_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbTreaty.clientID %>").set_value("");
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
                    document.getElementById("<%= hfGrpID.clientID %>").value = sender.get_value();
                    $find("<%= rtbGroupName.clientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    $find("<%= rcbLocation.ClientID %>").clearItems();
                    $find("<%= rcbLocation.ClientID %>").clearSelection();
                    $find("<%= rtbLocation.ClientID %>").clear();
                    $find("<%= rcbPlanType.ClientID %>").clearItems();
                    $find("<%= rcbPlanType.ClientID %>").clearSelection();
                    $find("<%= rcbEmpSSN.ClientID %>").clearItems();
                    $find("<%= rcbEmpSSN.ClientID %>").clearSelection();
                    $find("<%= rtbEmpSSN.ClientID %>").clear();
                }
            }

            function rcbGroupOnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfGrpID.clientID %>").value = "";
                    $find("<%= rtbGroupName.clientID %>").set_value("");
                    $find("<%= rcbLocation.ClientID %>").clearItems();
                    $find("<%= rcbLocation.ClientID %>").clearSelection();
                    $find("<%= rtbLocation.ClientID %>").clear();
                    $find("<%= rcbPlanType.ClientID %>").clearItems();
                    $find("<%= rcbPlanType.ClientID %>").clearSelection();
                    $find("<%= rcbEmpSSN.ClientID %>").clearItems();
                    $find("<%= rcbEmpSSN.ClientID %>").clearSelection();
                    $find("<%= rtbEmpSSN.ClientID %>").clear();
                }
            }

 

            function rcbLocation_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["GrpID"] = document.getElementById("<%=hfGrpID.clientID %>").value;
            }



            function rcbLocation_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbLocation.clientID %>").set_value(args.get_item().get_attributes().getAttribute("description"));
                }
            }

            function rcbLocation_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbLocation.clientID %>").set_value("");
                    sender.clearItems();
                    sender.clearSelection();
                }
            }


            function rcbClaimStatus_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbClaimStatus_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
                }
            }


            function rcbPlanType_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["GrpID"] = document.getElementById("<%=hfGrpID.clientID %>").value;
            }



            function rcbPlanType_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
                }
            }

            function rcbEmpSSN_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["GrpID"] = document.getElementById("<%=hfGrpID.clientID %>").value;
            }


            function rcbEmpSSN_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbEmpSSN.clientID %>").set_value(args.get_item().get_attributes().getAttribute("pty_name"));
                }
            }

            function rcbEmpSSN_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbEmpSSN.clientID %>").set_value("");
                    sender.clearItems();
                    sender.clearSelection();
                }
            }

            function UnpaidClaimDetails_OnClientItemsRequested(sender, args) {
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


            function rcbForms_OnClientSelectedIndexChanged(sender, args) {
                $find("<%=rtbForms.clientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
            }


            function rcbForms_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbForms.ClientID %>").set_value("");
                    sender.clearItems();
                    sender.clearSelection();
                }
            }

            function btnPrint_OnClientClicked(sender, args) {
                if (($find("<%= rdpReceivedDateFrom.ClientID %>").get_selectedDate() != null) && ($find("<%= rdpReceivedToDate.ClientID %>").get_selectedDate() != null)) {
                    $find("<%= ralpUnpaidClmDetails.ClientID %>").show("<%=tblUnpaidClmDetails.ClientID %>");
                    var groupId = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    var treatyId = $find("<%= rcbTreaty.ClientID %>").get_value();
                    var recDateFrom = ($find("<%= rdpReceivedDateFrom.clientID %>").get_selectedDate() != null) ? $find("<%= rdpReceivedDateFrom.clientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                    var recToDate = ($find("<%= rdpReceivedToDate.clientID %>").get_selectedDate() != null) ? $find("<%= rdpReceivedToDate.clientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                    var empSSN = $find("<%= rcbEmpSSN.clientID %>").get_value();
                    var planType = $find("<%= rcbPlanType.ClientID %>").get_value();
                    var forms = $find("<%=rcbForms.ClientID %>").get_value();
                    var claimStatus = $find("<%= rcbClaimStatus.ClientID %>").get_value();
                    var location = $find("<%= rcbLocation.ClientID %>").get_value();
                    var rdfParamlist = "+P_GRP_ID=" + groupId + "+P_TRY_ID=" + treatyId + "+P_INCURRED_DATE_FROM=" + recDateFrom + "+P_INCURRED_DATE_TO=" + recToDate + "+P_EMP_PTY_ID="
                        + empSSN + "+P_PLN_TYP_ID=" + planType + "+P_FRM_TYP_ID=" + forms + "+P_CLM_STA_ID=" + claimStatus + "+P_REP_LOC_ID=" + location;
                    var paramlist = "+P_GRP_ID=" + groupId + "+P_TRY_ID=" + treatyId + "+P_INCURRED_DATE_FROM=" + recDateFrom + "+P_INCURRED_DATE_TO=" + recToDate + "+P_EMP_PTY_ID="
                       + empSSN + "+P_PLN_TYP_ID=" + planType + "+P_FRM_TYP_ID=" + forms + "+P_CLM_STA_ID=" + claimStatus + "+P_REP_LOC_ID=" + location + "+P_FOR_EXCEL=N";
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunUnpaidClaimDetailsReport(paramlist, "PDF", RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("unpaid_clm_det_rep", "PDF", rdfParamlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                           wsBackStage.GetReportFileName("unpaid_clm_det_rep", "PDF", rdfParamlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunUnpaidClaimDetailsReport(paramlist, "PDF", RunReportSuccess, RunReportFailure);
                        }
                    }
                }
            }
  
            function btnPrintXls_OnClientClicked(sender, args) {
                if (($find("<%= rdpReceivedDateFrom.ClientID %>").get_selectedDate() != null) && ($find("<%= rdpReceivedToDate.ClientID %>").get_selectedDate() != null)) {
                    $find("<%= ralpUnpaidClmDetails.ClientID %>").show("<%=tblUnpaidClmDetails.ClientID %>");
                    var groupId = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    var treatyId = $find("<%= rcbTreaty.clientID %>").get_value();
                    var recDateFrom = ($find("<%= rdpReceivedDateFrom.clientID %>").get_selectedDate() != null) ? $find("<%= rdpReceivedDateFrom.clientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                    var recToDate = ($find("<%= rdpReceivedToDate.clientID %>").get_selectedDate() != null) ? $find("<%= rdpReceivedToDate.clientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                    var empSSN = $find("<%= rcbEmpSSN.clientID %>").get_value();
                    var planType = $find("<%= rcbPlanType.ClientID %>").get_value();
                    var forms = $find("<%=rcbForms.clientID %>").get_value();
                    var claimStatus = $find("<%= rcbClaimStatus.clientID %>").get_value();
                    var location = $find("<%= rcbLocation.clientID %>").get_value();
                    var paramlist = "+P_GRP_ID=" + groupId + "+P_TRY_ID=" + treatyId + "+P_INCURRED_DATE_FROM=" + recDateFrom + "+P_INCURRED_DATE_TO=" + recToDate + "+P_EMP_PTY_ID="
                    + empSSN + "+P_PLN_TYP_ID=" + planType + "+P_FRM_TYP_ID=" + forms + "+P_CLM_STA_ID=" + claimStatus + "+P_REP_LOC_ID=" + location + "+P_FOR_EXCEL=Y" ;
                    PageMethods.RunUnpaidClaimDetailsReport(paramlist, "xlsx", RunReportSuccess, RunReportFailure);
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
                $find('<%= ralpUnpaidClmDetails.ClientID %>').hide('<%= tblUnpaidClmDetails.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpUnpaidClmDetails.ClientID %>').hide('<%= tblUnpaidClmDetails.ClientID %>');
                alert(retval.get_message());
            }

            function rbReport_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valUnpaidClmDetails")) {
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
    <table id="tblUnpaidClmDetails" runat="server" width="100%">
        <tr>
            <td>
                <asp:HiddenField runat="server" ID="hfGrpID" />
            </td>
        </tr>
        <tr>
            <td style="height: 50px">
                <asp:Label runat="server" ID="lblMandParamters" Text="Mandatory Parameters"></asp:Label>
            </td>
        </tr>
        <tr>
            <td style="padding-left: 25px">
                <table width="650px" class="clsBorderTd" cellspacing="4px">
                    <tr>
                        <td valign="top" style="white-space: nowrap; width: 110px">
                            <asp:Label runat="server" ID="lblIReceivedDateFrom" Width="110px" Text="Received Date From"></asp:Label>
                        </td>
                        <td valign="top" style="white-space: nowrap; width: 120px">
                            <telerik:RadDatePicker ID="rdpReceivedDateFrom" runat="server" MaxDate="01-01-3000"
                                DateInput-TabIndex="1" MinDate="01-01-1800"  
                                onkeydown="PreventBackSpaceTemp(this, event);" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                 <DateInput ID="diRecFromDate" runat="server"  ClientEvents-OnKeyPress="RestrictEnterKey"/>
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblrfvReceivedDateFrom" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        </td>
                        <td valign="top" style="white-space: nowrap; width: 30px">
                            <asp:Label runat="server" ID="lblReceivedToDate" Width="30px" Text="To"></asp:Label>
                        </td>
                        <td valign="top" style="white-space: nowrap; width: 120px">
                            <telerik:RadDatePicker ID="rdpReceivedToDate" runat="server" MaxDate="01-01-3000"
                                DateInput-TabIndex="2" MinDate="01-01-1800" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event);" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                  <DateInput ID="diRecToDate" runat="server"  ClientEvents-OnKeyPress="RestrictEnterKey"/>
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblrfvReceivedToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        </td>
                        <td style="width: 300px">
                        </td>
                    </tr>
                    <tr>
                        <td>
                        </td>
                        <td>
                            <asp:RequiredFieldValidator ID="rfvReceivedDateFrom" runat="server" ErrorMessage="Please enter incurred date FROM"
                                Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rdpReceivedDateFrom"
                                ValidateEmptyText="true" ForeColor="Red" ValidationGroup="valUnpaidClmDetails"
                                Display="Dynamic"></asp:RequiredFieldValidator>
                        </td>
                        <td>
                        </td>
                        <td>
                            <asp:RequiredFieldValidator ID="rfvReceivedToDate" runat="server" ErrorMessage="Please enter Incurred date To"
                                Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rdpReceivedToDate"
                                ValidateEmptyText="true" ForeColor="Red" ValidationGroup="valUnpaidClmDetails"
                                Display="Dynamic"></asp:RequiredFieldValidator>
                            <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpReceivedToDate"
                                Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="valUnpaidClmDetails"
                                ForeColor="Red" Type="Date" ControlToCompare="rdpReceivedDateFrom" ErrorMessage="To Date should be greater than From Date"></asp:CompareValidator>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td style="height: 50px">
                <asp:Label runat="server" ID="lblOptionalParameters" Text="Optional Parameters"></asp:Label>
            </td>
        </tr>
        <tr>
            <td style="padding-left: 25px">
                <table width="650px" class="clsBorderTd" cellspacing="5px">
                    <tr>
                        <td>
                            <asp:Label runat="server" ID="lblTreaty" Width="80px" Text="Treaty"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbTreaty" runat="server" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                                TabIndex="3" Width="152px" EmptyMessage="Select" MarkFirstMatch="true" Filter="StartsWith"
                                DropDownWidth="520px" DataTextField="ssn" AutoPostBack="false" EnableLoadOnDemand="true"
                                OnClientItemsRequesting="rcbTreaty_OnClientItemsRequesting" OnClientKeyPressing="UnpaidClmDetails_OnClientKeyPressing"
                                OnClientItemsRequested="UnpaidClaimDetails_OnClientItemsRequested" OnClientDropDownClosed="rcbTreaty_OnClientDropDownClosed"
                                OnClientSelectedIndexChanged="rcbTreaty_OnClientSelectedIndexChanged" ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 400px;">
                                                <asp:Label ID="lblDesc" runat="server" Text="Description">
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
                                                                       <td  valign="top"align="left" style="width: 400px;">
                                                                               #= Text #
                                                                         </td>
                                                                             
                                                                                  <td  valign="top"align="left" style="width: 100px;" >
                                                                                    #= Value #     
                                                                                  </td>
                                                                                  
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="UnPaidClaimDetails.aspx" Method="Get_Treaties">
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
                        <td>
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
                        <td>
                            <asp:Label runat="server" ID="lblLocation" Width="80px" Text="Locations"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbLocation" runat="server" AppendDataBoundItems="true"
                                HighlightTemplatedItems="true" TabIndex="5" Width="152px" EmptyMessage="Select"
                                MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="860px" DataTextField="ssn"
                                AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbLocation_OnClientItemsRequesting"
                                OnClientKeyPressing="UnpaidClmDetails_OnClientKeyPressing" OnClientItemsRequested="UnpaidClaimDetails_OnClientItemsRequested"
                                OnClientDropDownClosed="rcbLocation_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbLocation_OnClientSelectedIndexChanged"
                                ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 120px;">
                                                <asp:Label ID="lblLocation" runat="server" Text="Location">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 300px;">
                                                <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 120px;">
                                                <asp:Label ID="lblGrp" runat="server" Text="Group">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 300px;">
                                                <asp:Label ID="lblGrpname" runat="server" Text="Name">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                    <table >
                                                                           <tr>
                                                                       <td  valign="top"align="left" style="width: 120px;">
                                                                               #= Text #
                                                                         </td>
                                                                             <td  valign="top"align="left" style="width: 300px;" >
                                                                                   #= Attributes.description #     
                                                                                  </td>
                                                                                  <td  valign="top"align="left" style="width: 120px;" >
                                                                                   #= Attributes.grp_num #     
                                                                                  </td>
                                                                                  <td  valign="top"align="left" style="width: 300px;" >
                                                                                   #= Attributes.name #     
                                                                                  </td>
                                                                                  
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="UnPaidClaimDetails.aspx" Method="GetLocation">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top">
                            <telerik:RadTextBox runat="server" ID="rtbLocation" Width="350px" ReadOnly="true"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap">
                            <asp:Label runat="server" ID="lblEmpSSN" Width="80px" Text="Emp SSN"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbEmpSSN" runat="server" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                                TabIndex="6" Width="152px" EmptyMessage="Select" MarkFirstMatch="true" Filter="StartsWith"
                                DropDownWidth="620px" DataTextField="ssn" AutoPostBack="false" EnableLoadOnDemand="true"
                                OnClientItemsRequesting="rcbEmpSSN_OnClientItemsRequesting" OnClientKeyPressing="UnpaidClmDetails_OnClientKeyPressing"
                                OnClientItemsRequested="UnpaidClaimDetails_OnClientItemsRequested" OnClientDropDownClosed="rcbEmpSSN_OnClientDropDownClosed"
                                OnClientSelectedIndexChanged="rcbEmpSSN_OnClientSelectedIndexChanged" ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 100px;">
                                                <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 300px;">
                                                <asp:Label ID="lblName" runat="server" Text="Name">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 100px;">
                                                <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 100px;">
                                                <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td  valign="top"align="left" style="width: 100px;">
                                                                               #= Text #
                                                                         </td>
                                                                             <td  valign="top"align="left" style="width: 300px;" >
                                                                                   #= Attributes.pty_name #     
                                                                                  </td>
                                                                                  <td  valign="top"align="left" style="width: 100px;" >
                                                                                    #= Attributes.birth_date #     
                                                                                  </td>
                                                                                  <td  valign="top"align="left" style="width: 100px;" >
                                                                                    #= Attributes.gender #     
                                                                                  </td>
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="UnPaidClaimDetails.aspx" Method="GetEmpSSN">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top">
                            <telerik:RadTextBox runat="server" ID="rtbEmpSSN" Width="350px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap">
                            <asp:Label runat="server" ID="lblClaimType" Width="80px" Text="Claim Type"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox Filter="StartsWith" ID="rcbForms" runat="server" AppendDataBoundItems="true"
                                Width="152px" EmptyMessage="Select" MarkFirstMatch="true" DropDownWidth="300px"
                                DataValueField="frm_typ_id" DataTextField="frm_typ_code" HighlightTemplatedItems="true"
                                TabIndex="7" AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequested="UnpaidClaimDetails_OnClientItemsRequested"
                                OnClientDropDownClosed="rcbForms_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbForms_OnClientSelectedIndexChanged"
                                ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="UnpaidClmDetails_OnClientKeyPressing">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" style="width: 80px; white-space: nowrap">
                                                <asp:Label ID="lblForm" runat="server" Text="Form Type">
                                                </asp:Label>
                                            </td>
                                            <td align="left" style="width: 200px;">
                                                <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                    <table>
                                                                   <tr>
                                                                      <td align="left" style="width: 80px;" >
                                                                                   #= Attributes.frm_typ_code #     
                                                                                  </td>
                                                                             <td align="left" style="width: 200px;" >
                                                                                   #= Attributes.description #     
                                                                                  </td>
                                                                                
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbForms">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top">
                            <telerik:RadTextBox runat="server" ID="rtbForms" Width="350px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label runat="server" ID="lblPlanType" Width="80px" Text="Plan Type"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbPlanType" runat="server" AppendDataBoundItems="true"
                                HighlightTemplatedItems="true" TabIndex="8" Width="152px" EmptyMessage="Select"
                                MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="152px" DataTextField="pln_typ_code"
                                DataValueField="pln_typ_id" AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPlanType_OnClientItemsRequesting"
                                OnClientKeyPressing="UnpaidClmDetails_OnClientKeyPressing" OnClientItemsRequested="UnpaidClaimDetails_OnClientItemsRequested"
                                OnClientDropDownClosed="rcbPlanType_OnClientDropDownClosed" ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 150px;">
                                                <asp:Label ID="lblPlnType" runat="server" Text="Plan Type">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td  valign="top"align="left" style="width: 100px;">
                                                                               #= Text #
                                                                        
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsReportClaims.asmx" Method="GetPlanTypes">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label runat="server" ID="lblClaimStatus" Width="80px" Text="Claim Status"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbClaimStatus" runat="server" AppendDataBoundItems="true"
                                HighlightTemplatedItems="true" TabIndex="9" Width="152px" EmptyMessage="Select"
                                MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="420px" DataTextField="ssn"
                                AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbClaimStatus_OnClientItemsRequesting"
                                OnClientKeyPressing="UnpaidClmDetails_OnClientKeyPressing" OnClientItemsRequested="UnpaidClaimDetails_OnClientItemsRequested"
                                OnClientDropDownClosed="rcbClaimStatus_OnClientDropDownClosed" ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 150px;">
                                                <asp:Label ID="lblCode" runat="server" Text="Code">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 250px;">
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
                                                                                  <td  valign="top"align="left" style="width: 250px;" >
                                                                                    #= Attributes.description #     
                                                                                  </td>
                                                                                  
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="UnPaidClaimDetails.aspx" Method="GetClaimStatus">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                    </tr>
                </table>
                <table width="650px">
                    <tr>
                        <td align="right">
                            <telerik:RadButton runat="server" ID="rbPrint" Text="Print (Pdf)" AutoPostBack="false"
                                ToolTip="Print Pdf" OnClientClicked="btnPrint_OnClientClicked" ValidationGroup="valUnpaidClmDetails" OnClientClicking="rbReport_OnClientClicking"
                                TabIndex="10">
                            </telerik:RadButton>
                            <telerik:RadButton runat="server" ID="rbPrintExcel" Text="Print (Xls)" AutoPostBack="false" 
                                ToolTip="Print Excel" OnClientClicked="btnPrintXls_OnClientClicked" ValidationGroup="valUnpaidClmDetails" OnClientClicking="rbReport_OnClientClicking"
                                TabIndex="11">
                            </telerik:RadButton>
                            <asp:HiddenField ID="hfParam" runat="server" />
                             <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
   </form>      
</body>
</html>
