<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PPOHeadcountReport.aspx.vb"
    Inherits="ReportsMenu_PPOHeadcountReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPPOHeadcountReport" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpPPOheadcountreport" runat="server" BackgroundPosition="Center"
        IsSticky="false" />
    <telerik:RadScriptManager ID="rsmPPOHeadcountReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsPPOHeadcountReport" runat="server">
        <script type="text/javascript" language="javascript">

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

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });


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
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }
            function getRadWindow() {
                 //Added by Vinoth S for Rdf to Trdx conversion
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
            function Group_SelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                    document.getElementById("<%= hfGrpNum.ClientID %>").value = sender.get_text();
                }
            }

            function Group_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGrpName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    document.getElementById("<%= hfGrpNum.ClientID %>").value = "";
                }
            }

            function rbPrint_OnClientClicked(sender, args) {              
                //Added by Vinoth S for Rdf to Trdx conversion
                if ($find("<%= rcbPlanType.ClientID %>").get_value() != "") {
                    if ($find("<%= rdpAsOfDate.ClientID %>").get_selectedDate() != null) {
                        $find("<%= ralpPPOheadcountreport.ClientID %>").show("<%=tblPPO.ClientID %>");

                        var reportname = "";
                        var paramlist = "";
                        var trdxParamList = "";

                        var asofdate = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                        var rcbnetwork = $find("<%= rcbNetworks.ClientID %>").get_text();
                        var rcbPlanTyp = $find("<%= rcbPlanType.ClientID %>").get_value();
                        var hfGrpNum = document.getElementById("hfGrpNum").value;
                        var trdxAsOfDate = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        if (rcbnetwork == "Select") {
                            rcbnetwork = "";
                        }
                        // Added by Rekha M on 06-20-2020
                        if (document.getElementById("<%=cbShow.ClientID%>").checked == true) {
                            reportname = "rpt_ppo_by_rep_loc";
                            trdxName = "RptPpoByRepLoc";
                        }
                        else {
                            reportname = "rpt_ppo_by_grp";
                            trdxName = "RptPpoByGrp";
                        }

                        paramlist = "+CG$P_P_AS_OF_DATE=" + asofdate + "+CG$P_P_PLN_TYP_ID=" + rcbPlanTyp + "+CG$P_P_NETWORK=" + rcbnetwork + "+CG$P_P_GRP_NUM=" + hfGrpNum + "  ";
                        trdxParamList = "+P_AS_OF_DATE=" + trdxAsOfDate + "+P_PLN_TYP_ID=" + rcbPlanTyp + "+P_NETWORK=" + rcbnetwork + "+P_GRP_NUM=" + hfGrpNum;

                       
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.PPOHeadCountReport(trdxName, trdxParamList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName(reportname, "DELIMITEDDATA", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName(reportname, "DELIMITEDDATA", paramlist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.PPOHeadCountReport(trdxName, trdxParamList, RunReportSuccess, RunReportFailure);
                                }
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
                $find('<%= ralpPPOheadcountreport.ClientID %>').hide('<%= tblPPO.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpPPOheadcountreport.ClientID %>').hide('<%= tblPPO.ClientID %>');
                alert(retval.get_message());
            }

            function rbPrint_OnClientClicking(sender, args) {
                var cbShow = document.getElementById("<%= cbShow.ClientID %>");
                if (cbShow.checked == true) {
                    alert("Warning: 'By location' will not work for all groups");
                }
                else if (!Page_ClientValidate("vgPPOHcstate")) {
                    args.set_cancel(true);
                }

            }
                          
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblPPO" runat="server">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblPlanType" runat="server" Text="Plan Type"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbPlanType" runat="server" DataSourceID="sdsPlanType" EnableLoadOnDemand="true"
                        DataValueField="pln_typ_id" DataTextField="pln_typ_code" MarkFirstMatch="true"
                        TabIndex="1" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select">
                    </telerik:RadComboBox>
                    <asp:Label ID="lblErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvPlanType" runat="server" ControlToValidate="rcbPlanType"
                        ErrorMessage="Please enter Plan Type" ValidationGroup="vgPPOHcstate" ForeColor="Red"></asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td width="90px" valign="top">
                    <asp:Label ID="lblGrpNum" runat="server" Text="Group"></asp:Label>
                </td>
                <td width="175px" valign="top">
                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="350px"
                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblNetwork" runat="server" Text="Network">
                    </asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbNetworks" runat="server" DataSourceID="sdsNetwork" DataTextField="pty_num"
                        DataValueField="pty_id" EmptyMessage="Select" Width="160px" DropDownWidth="500px"
                        EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                        TabIndex="3" HighlightTemplatedItems="true">
                        <HeaderTemplate>
                            <table width="550px">
                                <tr>
                                    <td align="left" style="width: 150px;">
                                        <asp:Label ID="lblPtNum" runat="server" Text="Pty Num"></asp:Label>
                                    </td>
                                    <td align="left" style="width: 300px;">
                                        <asp:Label ID="lblNme" runat="server" Text="Name"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ItemTemplate>
                            <table>
                                <tr>
                                    <td style="width: 150px;">
                                        <asp:Label ID="lblItPtNu" runat="server" SkinID="NoBold" Text='<%# Eval("pty_num") %>'></asp:Label>
                                    </td>
                                    <td style="width: 300px;">
                                        <asp:Label ID="lblItNme" runat="server" SkinID="NoBold" Text='<%# Eval("name") %>'></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </ItemTemplate>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblAsOfDate" runat="server" Text="From Date">
                    </asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="105px">
                        <DateInput ID="diAsof" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="Label1" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvAsofdate" runat="server" ControlToValidate="rdpAsofDate"
                        ErrorMessage="Please enter As Of Date" ValidationGroup="vgPPOHcstate" ForeColor="Red"></asp:RequiredFieldValidator>
                </td>
                <td valign="top">
                    <asp:CheckBox ID="cbShow" runat="server" TabIndex="5" />
                    <asp:Label ID="lblShowLoc" runat="server" Text="Show by location?">
                    </asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td height="30px" valign="middle">
                    <telerik:RadButton ID="rbPrint" runat="server" TabIndex="6" ToolTip="Enter value for Print"
                        Text="Print" OnClientClicking="rbPrint_OnClientClicking" OnClientClicked="rbPrint_OnClientClicked"
                        ValidationGroup="vgPPOHcstate">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <asp:SqlDataSource ID="sdsNetwork" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	                                        nv.pty_id
	                                        , nv.pty_num
                                            , nv.name
                                       FROM
	                                        network_view nv
                                       "></asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsPlanType" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	                                        pln_typ_id
	                                        , pln_typ_code
                                       FROM
	                                        plan_types
                                       ORDER BY
	                                        pln_typ_code"></asp:SqlDataSource>
                </td>
                <td>
                    <asp:HiddenField ID="hfGrpID" runat="server" />
                    <asp:HiddenField ID="hfParam" runat="server" Value="" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfGrpNum" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
