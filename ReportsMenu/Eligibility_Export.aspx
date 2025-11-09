<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Eligibility_Export.aspx.vb"
    Inherits="Eligibility_Export" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmElgRpt" runat="server">
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpElgRpt" runat="server" />
            <telerik:RadScriptManager ID="rsmElgRpt" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxManager ID="ramElgRpt" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblEligRptHdr">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblEligRptHdr" LoadingPanelID="ralpElgRpt" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rcbElgRpt" runat="server">
                <script type="text/javascript">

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

                    function ElpRpt_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function rcbTreaty_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find("<%= rtbTryId.clientID %>").set_value(sender.get_value());
                        }
                    }

                    function rcbPlan_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find("<%=rcbPlan.ClientID %>").set_value(sender.get_value());
                        }
                    }

                    function rcbTreaty_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbTryId.ClientID %>").set_value("");
                        }
                    }

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {                        
                        if (sender.get_value() != "") {
                            $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                            document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                        }
                        else {
                            $find("<%= rtbGrpName.ClientID %>").set_value("");
                            $find("<%= rcbPlan.ClientID %>").set_text("");
                            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        }
                    }

                    function rcbGroup_DropDownClosed(sender, args) {                      
                        if (sender.get_value() == "") {
                            $find("<%= rtbGrpName.ClientID %>").set_value("");
                            $find("<%= rcbPlan.ClientID %>").set_text("");
                            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        }
                    }

                    function rcbPlan_OnClientItemsRequesting(sender, args) {                        
                        args.get_context()["GrpID"] = $find("<%= ucGrpForGridGrp.ClientID %>" + "_rcbGroup").get_value();
                    }

                    function rbPlanExcel_OnClientClicking(sender, args)
                    {
                        if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                            alert("Please select Group");
                            args.set_cancel(true);
                        }   
                    }

                    function rbReport_OnClientClicked(sender, args) {                             
                            $find("<%= ralpElgRpt.ClientID %>").show("<%= tblEligRptHdr.ClientID %>");
                            var TryID = $find("<%= rtbTryId.ClientID %>").get_value();
                            var PlanNum = $find("<%= rcbPlan.ClientID %>").get_text().replace(/&/g, '~');
                            var PlanTypecode = $find("<%= rcbPlnType.ClientID %>").get_text();
                            if (PlanTypecode == "Select") {
                                PlanTypecode = "";
                            }
                            var P_AS_OF_DATE = "";
                            if ($find("<%= rdpAsOfDate.ClientID %>").get_selectedDate() != null) {
                                P_AS_OF_DATE = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            }

                            var mask_SSN;
                            if (document.getElementById("<%= cbMaskSSN.ClientID %>").checked == true)
                                mask_SSN = "Y";
                            else
                                mask_SSN = "N";

                            var report_type;
                            var trdxreport_type;
                            if (document.getElementById("<%= rbEmp.ClientID %>").checked == true) {
                                report_type = "L_pty.PTY_ID=L_GRP_INS.PTY_ID";
                                trdxreport_type = "EMP";
                            }
                            if (document.getElementById("<%= rbDep.ClientID %>").checked == true) {
                                report_type = "1=1";
                                trdxreport_type = "DEP";
                            }

                            var p_grp_num = $find("<%= ucGrpForGridGrp.ClientID %>" + "_rcbGroup").get_text();
                            var rdfparam = "+CG$P_REPORT_TYPE=" + report_type + "+CG$P_TREATY_ID=" + TryID + "+CG$P_PLN_TYP_CODE=" + PlanTypecode + "+CG$P_GRP_NUM=" + p_grp_num + "+CG$P_PLN_NUM=" + PlanNum + "+CG$P_AS_OF_DATE=" + P_AS_OF_DATE + "+CG$P_MASK_SSN=" + mask_SSN;
                            var trdxparam = "+P_REPORT_TYPE=" + trdxreport_type + "+P_TREATY_ID=" + TryID + "+P_PLN_TYP_CODE=" + PlanTypecode + "+P_GRP_NUM=" + p_grp_num + "+P_PLN_NUM=" + PlanNum + "+P_AS_OF_DATE=" + P_AS_OF_DATE + "+P_MASK_SSN=" + mask_SSN;
                            var format;
                            var rptName;
                            if (sender._uniqueID == "rbPDF") {
                                rptName = "RptEligiblityExp";
                                trdxparam = trdxparam + "+P_FOR_EXCEL=N";
                                format = "PDF";
                            }
                            else {
                                if (sender._uniqueID == "rbExcel") {
                                    rptName = "RptEligiblityExp";
                                    trdxparam = trdxparam + "+P_FOR_EXCEL=Y";
                                }
                                else if (sender._uniqueID == "rbPlanExcel") {
                                    rptName = "RptEligiblityPlanExp";
                                }
                                format = "xlsx";
                            }
                            //Report Conversion
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunEligibilityExportReport(rptName, trdxparam, format, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            if (sender._uniqueID == "rbPDF") {
                                                rdfparam = rdfparam + "+P_FOR_EXCEL=N";
                                                wsBackStage.GetReportFileName("rpt_eligibility_exp", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                            }
                                            else if (sender._uniqueID == "rbExcel") {
                                                rdfparam = rdfparam + "+P_FOR_EXCEL=Y";
                                                wsBackStage.GetReportFileName("rpt_eligibility_exp", "DELIMITEDDATA_ONLY", rdfparam, RunReportSuccess, RunReportFailure);
                                            }
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    if (sender._uniqueID == "rbPDF") {
                                        rdfparam = rdfparam + "+P_FOR_EXCEL=N";
                                        wsBackStage.GetReportFileName("rpt_eligibility_exp", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                    }
                                    else if (sender._uniqueID == "rbExcel") {
                                        rdfparam = rdfparam + "+P_FOR_EXCEL=Y";
                                        wsBackStage.GetReportFileName("rpt_eligibility_exp", "DELIMITEDDATA_ONLY", rdfparam, RunReportSuccess, RunReportFailure);
                                    }
                                }
                                else {
                                    PageMethods.RunEligibilityExportReport(rptName, trdxparam, format, RunReportSuccess, RunReportFailure);
                                }
                            }                      
                    }

                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                            $find("<%= ralpElgRpt.ClientID %>").hide("<%= tblEligRptHdr.ClientID %>");
                            $find("<%=rbFile.ClientID %>").click();
                        }
                        else {
                            $find("<%= ralpElgRpt.ClientID %>").hide("<%= tblEligRptHdr.ClientID %>");
                            alert(retval.split("|")[1]);
                        }
                    }

                    function RunReportFailure(retval) {
                        $find("<%= ralpElgRpt.ClientID %>").hide("<%= tblEligRptHdr.ClientID %>");
                        alert(retval.split("|")[0]);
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
            <asp:HiddenField ID="hfGrpID" runat="server" />
            <table id="tblEligRptHdr" runat="server">
                <tr>
                    <td>
                        <table>
                            <tr height="10px" />
                            <tr>
                                <td>
                                    <asp:Label ID="lblRptType" runat="server" Text="Report Type"></asp:Label>
                                </td>
                            </tr>
                            <tr height="10px" />
                            <tr>
                                <td>
                                    <asp:RadioButton ID="rbDep" runat="server" Checked="true" GroupName="Rpt" Text="Employee With Dependents"
                                        Font-Size="12px" Font-Names="Segoe UI" TabIndex="1" />
                                </td>
                                <td>
                                    <asp:RadioButton ID="rbEmp" runat="server" GroupName="Rpt" Text="Employee Only" Font-Size="12px"
                                        Font-Names="Segoe UI" TabIndex="2" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tblElgRpt" runat="server">
                            <tr height="10px" />
                            <tr>
                                <td>
                                    <asp:Label ID="lblElgExp" runat="server" Text="ELIGIBILITY EXPORT"></asp:Label>
                                </td>
                            </tr>
                            <tr height="10px" />
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lbltrty" runat="server" Text="Treaty : "></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbTreaty" runat="server" Width="350px" DataSourceID="sdsTreaties"
                                        OnClientKeyPressing="ElpRpt_OnClientKeyPressing" EnableLoadOnDemand="true" AppendDataBoundItems="true"
                                        Filter="StartsWith" TabIndex="3" OnClientDropDownClosed="rcbTreaty_OnClientDropDownClosed"
                                        MarkFirstMatch="true" AutoPostBack="false" OnClientSelectedIndexChanged="rcbTreaty_OnClientSelectedIndexChanged"
                                        DataTextField="description" DataValueField="try_id" EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true"
                                        HighlightTemplatedItems="true">
                                    </telerik:RadComboBox>
                                    <asp:SqlDataSource ID="sdsTreaties" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand="SELECT
    try_id 
    , description 
FROM
    treaties 
ORDER BY 
    description"></asp:SqlDataSource>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblTry" runat="server" Text="Try Id :"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbTryId" runat="server" TabIndex="4" Width="150px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblGrp" runat="server" Text="Group :"></asp:Label>
                                </td>
                                <td valign="top">
                                    <UC:ucGroupForGrid ID="ucGrpForGridGrp" runat="server" />
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblGrpName" runat="server" Text="Grp Name :"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="350px" ReadOnly="true"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblPlnTyp" runat="server" Text="Plan Type :"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbPlnType" runat="server" DataSourceID="sdsplnTypes" DataTextField="pln_typ_code"
                                        Width="160px" AppendDataBoundItems="true" DataValueField="pln_typ_id" TabIndex="7"
                                        EnableLoadOnDemand="true" EmptyMessage="Select" MarkFirstMatch="true" Filter="StartsWith"
                                        OnClientKeyPressing="ElpRpt_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                        HighlightTemplatedItems="true">
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblPln" runat="server" Text="Plan :"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbPlan" runat="server" EnableLoadOnDemand="true" DataSourceID="sdsPlans"
                                        Filter="StartsWith" TabIndex="8" AppendDataBoundItems="true" OnItemsRequested="rcbplan_OnItemsRequested"
                                        HighlightTemplatedItems="true" MarkFirstMatch="true" DataTextField="pln_num"
                                        DataValueField="pln_id" OnClientItemsRequesting="rcbPlan_OnClientItemsRequesting"
                                        DropDownWidth="550px" OnClientKeyPressing="ElpRpt_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbPlan_OnClientSelectedIndexChanged"
                                        ChangeTextOnKeyBoardNavigation="true">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblPlnnum" Text="Plan Num" runat="server"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblEffDate" Text="Eff Date" runat="server"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblTermdate" Text="Term Date" runat="server"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblDesc" Text="Description" runat="server"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblplnNumber" runat="server" SkinID="NoBold" Text='<%#Eval("pln_num")%>'></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblEffDte" runat="server" SkinID="NoBold" Text='<%#Eval("effective_date", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 100px;">
                                                        <asp:Label ID="lblTermDte" runat="server" SkinID="NoBold" Text='<%#Eval("termination_date", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%#Eval("description")%>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblDate" runat="server" Text="As of Date :"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy"
                                        MinDate="01-01-1900" MaxDate="01-01-3000">
                                        <DateInput ID="diAsOfDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="9" />
                                    </telerik:RadDatePicker>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top" colspan="2" style="width: 225px;">
                                    <asp:CheckBox ID="cbMaskSSN" runat="server" Checked="false" TabIndex="10" Text=" Mask SSN ?" />
                                </td>
                                <td>
                                    <table>
                                        <tr>
                                            <td valign="top">
                                                <telerik:RadButton ID="rbExcel" runat="server" Text="Generate Excel" TabIndex="11"
                                                    AutoPostBack="false" ToolTip="Enter Value for Generate Excel" OnClientClicked="rbReport_OnClientClicked">
                                                </telerik:RadButton>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadButton ID="rbPDF" runat="server" Text="Generate Report" TabIndex="12"
                                                    AutoPostBack="false" ToolTip="Enter Value for Generate Report" OnClientClicked="rbReport_OnClientClicked">
                                                </telerik:RadButton>
                                                <asp:HiddenField ID="hfParam" runat="server" />
                                            </td>
                                            <td valign="top">
                                                <telerik:RadButton ID="rbPlanExcel" runat="server" Text="Generate Plan Excel" TabIndex="13"
                                                    AutoPostBack="false" ToolTip="Enter Value for Generate Plan Excel" OnClientClicking="rbPlanExcel_OnClientClicking" OnClientClicked="rbReport_OnClientClicked">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:SqlDataSource ID="sdsPlans" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT 
	pln_id
	, grp_id
	, pln_num
	, effective_date
	, termination_Date
	, description
FROM
	plans
WHERE
	grp_id = :P_GRP_ID
ORDER BY	
	effective_date DESC, pln_num">
                <SelectParameters>
                    <asp:Parameter Name="P_GRP_ID" DbType="Int32" />
                </SelectParameters>
            </asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsplnTypes" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
	pln_typ_id 
    , pln_typ_code
FROM
	plan_types
ORDER BY	
	pln_typ_code"></asp:SqlDataSource>
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        </div>
    </form>
</body>
</html>
