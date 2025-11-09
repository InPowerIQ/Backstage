<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexElectionSummary.aspx.vb"
    Inherits="Flex_FlexElectionSummary" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmFlexElection" runat="server">
        <telerik:RadScriptManager ID="rsmFlexElection" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpFlexElection" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbFlexElection" runat="server">
                <script language="javascript" type="text/javascript">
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

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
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

                    function rcbGroup_OnDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbDesc.ClientID %>").set_value("");
                        }
                    }

                    function cvGroup_ClientValidationFunction(sender, args) {
                        if ($find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup")).get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function rbPrint_OnClientClicking(sender, args) {
                        var rdfFormat, trdxFormat;
                        if (!Page_ClientValidate("vgElecSummary")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find('<%= ralpFlexElection.ClientID %>').show('<%= tblFlexelection.ClientID %>');
                            var inActive = (document.getElementById("<%=cbSSN.ClientID%>").checked == true) ? "Y" : "N";

                            if (sender.get_id() == "rbPDF") {
                                // Added by Muthukaalai G on 24-Aug-2019 - To Change the report calling method
                                rdfFormat = "PDF";
                                trdxFormat = "pdf";
                                var trdxParamList = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() + "+P_MASK_SSN=" + inActive + "+P_AS_OF_DATE=" + $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "+P_FOR_EXCEL=N";
                            }
                            else {
                                rdfFormat = "DELIMITEDDATA_ONLY";
                                trdxFormat = "xlsx";
                                var trdxParamList = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() + "+P_MASK_SSN=" + inActive + "+P_AS_OF_DATE=" + $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "+P_FOR_EXCEL=Y";
                            }

                            var rdfparamlist = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() + "+P_MASK_SSN=" + inActive + "+P_AS_OF_DATE=" + $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunFlexElectionRptReport(trdxFormat, trdxParamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("flex_election_rpt", rdfFormat, rdfparamlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("flex_election_rpt", rdfFormat, rdfparamlist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunFlexElectionRptReport(trdxFormat, trdxParamList, RunReportSuccess, RunReportFailure);
                                }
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
                        }
                        $find("<%= ralpFlexElection.ClientID%>").hide("<%= tblFlexelection.ClientID%>");
                    }

                    function RunReportFailure(retval) {
                        $find("<%= ralpFlexElection.ClientID%>").hide("<%= tblFlexelection.ClientID%>");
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
            <table id="tblFlexelection" runat="server">
                <tr>
                    <td>
                        <asp:Label ID="lblGrpDate" runat="server" Text="Select Group and Date"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tblFlexElec" style="table-layout: fixed" runat="server">
                            <tr>
                                <td style="vertical-align: top;">
                                    <asp:Label ID="lblGrp" runat="server" Width="150px" Text="Group"></asp:Label>
                                </td>
                                <td style="vertical-align: top; white-space: nowrap">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                    <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rtbDesc" Display="Dynamic"
                                        Style="font-family: Verdana; font-size: 8pt;" ForeColor="Red" ValidateEmptyText="true"
                                        ErrorMessage="Please select the Group" ValidationGroup="vgElecSummary" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                                <td style="vertical-align: top;">
                                    <telerik:RadTextBox ID="rtbDesc" runat="server" ReadOnly="true" Width="320px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td style="white-space: nowrap; vertical-align: top;">
                                    <asp:Label ID="lblPlnActiveDate" runat="server" Text="Plans active as of date"></asp:Label>
                                </td>
                                <td style="vertical-align: top;">
                                    <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                        Width="100px">
                                        <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblAsOfDate" runat="server" ForeColor="Red" Text="*" />
                                    <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" Display="Dynamic" ControlToValidate="rdpAsOfDate"
                                        Style="font-family: Verdana; font-size: 8pt;" ValidationGroup="vgElecSummary"
                                        ErrorMessage="</br>Please enter as of date for the plans" ForeColor="Red"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                        </table>
                        <table style="table-layout: fixed">
                            <tr>
                                <td style="width: 150px">
                                    <asp:CheckBox ID="cbSSN" runat="server" Text="Mask SSN?" Checked="true" TabIndex="3" />
                                </td>
                                <td style="width: 160px">
                                    <telerik:RadButton ID="rbPDF" runat="server" ToolTip="Enter value for Print PDF"
                                        AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking" Text="Print PDF"
                                        TabIndex="4" ValidationGroup="vgElecSummary">
                                    </telerik:RadButton>
                                </td>
                                <td style="width: 150px">
                                    <telerik:RadButton ID="rbExcel" runat="server" Text="Print Excel" ToolTip="Enter value for Print Excel"
                                        AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking" TabIndex="5"
                                        ValidationGroup="vgElecSummary">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfparam" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />

            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
