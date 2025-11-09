<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GroupCharacteristicsReport.aspx.vb"
    Inherits="ReportsMenu_GroupCharacteristicsReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
    <body>
    <form id="frmGroupCharacteristics" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpGroupCharacteristics" runat="server" BackgroundPosition="center"
        IsSticky="false" />
    <div>
        <telerik:RadScriptManager ID="rsmGroupCharacteristics" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbGroupCharacteristics" runat="server">
            <script type="text/javascript" language="javascript">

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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbTreaty_OnClientItemsRequesting(sender, args) {
                    args.get_context()["match"] = sender.get_text();
                }

                var alertFlag = "YES";

                function rcbTreaty_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbTreaty_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbTreatyDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    }
                }

                function rcbTreaty_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbTreatyDesc.ClientID %>").set_value("");
                    }
                }

                function rcbFundingType_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbFundingType.ClientID %>").set_value($telerik.findElement(args.get_item().get_element(), "lblCode").innerHTML);
                    }
                }

                function rcbFundingType_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbFundingType.ClientID %>").set_value("");
                    }
                }

                function rbGenerateExcel_OnClientClicked(sender, args) {
                    $find("<%= ralpGroupCharacteristics.ClientID %>").show("<%=tblGroupCharacteristics.ClientID %>");
                    var treaty = $find("<%=rcbTreaty.ClientID %>").get_value();
                    var asOfDate = "";  
                    if ($find("<%=rdpAsOfDate.ClientID %>").get_selectedDate() != null) {
                        asOfDate = $find("<%=rdpAsOfDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    } 
                    var paramList = "+P_TRY_ID=" + treaty + "+P_AS_OF_DATE=" + asOfDate;

                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunGroupCharacteristicsReport(paramList, RunReportSuccess, RunReportFailure);
                                    // To call new trdx report via webservice call
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    // To Call  rdf report
                                    wsBackStage.GetReportFileName("group_characteristic", "EXCEL", paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            // To Call  rdf report
                            wsBackStage.GetReportFileName("group_characteristic", "EXCEL", paramList, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunGroupCharacteristicsReport(paramList, RunReportSuccess, RunReportFailure);
                            // To call new trdx report via webservice call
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

                    $find('<%= ralpGroupCharacteristics.ClientID %>').hide('<%= tblGroupCharacteristics.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpGroupCharacteristics.ClientID %>').hide('<%= tblGroupCharacteristics.ClientID %>');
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
        <table id="tblGroupCharacteristics" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="width: 100px">
                                <asp:Label ID="lblAsOfDate" runat="server" Text="As of Date"></asp:Label>
                            </td>
                            <td style="width: 160px; vertical-align: top">
                                <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" Width="110px" MinDate="01-01-1900"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="diAsOfDate" runat="server" TabIndex="1" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblTreatyNumber" runat="server" Text="Treaty Number"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbTreaty" runat="server" TabIndex="2" Width="150px" DropDownWidth="400px"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true"
                                    AppendDataBoundItems="true" OnClientItemsRequesting="rcbTreaty_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbTreaty_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbTreaty_OnClientSelectedIndexChanged"
                                    OnClientDropDownClosed="rcbTreaty_OnClientDropDownClosed">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>                                                                                     
                                                <td align="right" valign="top" style="width: 50px">
                                                    <asp:Label ID="lblHdrTretyId" runat="server" Text="Try Id"></asp:Label>
                                                </td>
                                                <td style="width:20px">                                              
                                                </td>                                                
                                                <td align="right" valign="top">
                                                    <asp:Label ID="lblHdrTretyDesc" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>                                                                                                                                                                                         
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="right" valign="top" style="width: 50px">
                                                    #= Text #
                                                </td>
                                                <td style="width:20px">
                                                </td>
                                                 <td align="left" valign="top">
                                                    #= Attributes.description #
                                                </td>                                    
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="GroupCharacteristicsReport.aspx" Method="GetTreaties">
                                    </WebServiceSettings>
                                    </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbTreatyDesc" runat="server" Width="300px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblFundType" runat="server" Text="Funding Type" Visible="false"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbFundingType" runat="server" TabIndex="3" Width="150px" Visible="false"
                                    DropDownWidth="200px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                    EnableLoadOnDemand="true" AppendDataBoundItems="true" DataSourceID="sdsFundingType"
                                    DataTextField="pln_fnd_id" DataValueField="pln_fnd_id" EmptyMessage="Select"
                                    OnClientSelectedIndexChanged="rcbFundingType_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbFundingType_OnClientDropDownClosed">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 70px;" align="right" valign="top">
                                                    <asp:Label ID="lblHdrPlnFndID" runat="server" Text="Pln Fnd Id"></asp:Label>
                                                </td>
                                                <td valign="top"" width="20px">
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblHdrCode" runat="server" Text="Code"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td valign="top" align="right" style="width: 70px;">
                                                    <asp:Label ID="lblPlnFndID" runat="server" SkinID="NoBold" Text='<%# Eval("pln_fnd_id") %>'></asp:Label>
                                                </td>
                                                <td valign="top"" width="20px">
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("pln_fnd_typ_code") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:SqlDataSource ID="sdsFundingType" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                                    pln_fnd_id
	                                                  , pln_fnd_typ_code
                                                   FROM
	                                                    plan_funding_types
                                                   ORDER BY
	                                                    pln_fnd_typ_code">
                               </asp:SqlDataSource>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbFundingType" runat="server" Width="300px" ReadOnly="true" Visible="false"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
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
                            <td style="padding-left: 200px; vertical-align: top">
                                <telerik:RadButton ID="rbGenerateExcel" runat="server" Text="Generate Excel" TabIndex="4"
                                    Font-Bold="true" ToolTip="Enter value for Generate Excel" OnClientClicked="rbGenerateExcel_OnClientClicked" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
