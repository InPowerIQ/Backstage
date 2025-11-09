<%@ Page Language="VB" AutoEventWireup="false" CodeFile="LifeBenefitDetails.aspx.vb"
    Inherits="Account_LifeBenefitDetails" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style runat="server" type="text/css">
        .rbDecorated
        {
            width: 110px;
        }
    </style>
</head>
<body>
    <form id="fmLifeBenDet" runat="server">
    <telerik:RadScriptManager ID="rsmLifeBenDet" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpLifeBenDet" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbLifeBenDet" runat="server">
        <script type="text/javascript" language="javascript">
            var alertFlag = "YES", alertTreatyFlag = "YES";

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
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                var grpname;
                if (sender.get_text() != "")
                    grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                else
                    grpname = "";
                rtbGroupName.set_value(grpname);
                document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
            }
           
            function rcbGroup_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                }
            }

            function ibSearchGroup_OnClientClick(sender) {
                ucSearchGroup('', 'N');
                return false;
            }

            function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                $find("<%= rtbGroupName.ClientID %>").set_value(grp_name);
                document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup");
                rcbGroup.set_text(grp_num);
            }

            function imgSearchTreaty_OnClientClick(sender, args) {               
                $find("<%= rtbTryDesc.ClientID %>").set_value("");
                $find("<%= rntbTryId.ClientID %>").set_value("");
                BindEmptyTreatiesGrid();
                $find("<%= rwTreaty.ClientID %>").show();
                return false;
            }

            function rcbPlanType_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbPlanType_OnClientSelectedIndexChanged(sender, args) {
                var rtbPlanDesc = $find("<%= rtbPlanDesc.ClientID %>");
                var desc;
                if (sender.get_text() != "")
                    desc = sender.get_selectedItem().get_attributes().getAttribute("desc");
                else
                    desc = "";
                rtbPlanDesc.set_value(desc);
                document.getElementById("<%= hfPlnTypID.ClientID %>").value = sender.get_value();
            }

            function rcbPlanType_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        var err_msg = sender.get_items().getItem(0).get_attributes().getAttribute("err_msg");
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert(err_msg);
                            return false;
                        }
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                        }
                        sender.get_items().clear();
                    }
                }
            }

            function rcbPlanType_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.get_highlightedItem().select();
                    }
                }
            }

            function rcbPlanType_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbPlanDesc.ClientID %>").set_value("");
                    document.getElementById("<%= hfPlnTypID.ClientID %>").value = "";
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

            //Plan Type search option
            function ibSearchPlanTypes_OnClientClick(sender, args) {               
                $find("<%= rtbCode.ClientID %>").set_value("");
                $find("<%= rtbDesc.ClientID %>").set_value("");
                BindEmptyplanTypeGrid();
                $find("<%= rwPlanTypes.ClientID %>").show();
                return false;
            }

            function BindEmptyplanTypeGrid() {
                var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>").get_masterTableView();
                rgPlanTypes.clearSelectedItems();
                rgPlanTypes.set_dataSource(new Array());
                rgPlanTypes.dataBind();
                rgPlanTypes_OnGridCreated($find("<%= rgPlanTypes.ClientID %>"), '');
            }

            function rbFndButton_OnClientClicking(sender, args) {
                var rtbCode = $find("<%= rtbCode.ClientID %>").get_value();
                var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
                if (rtbCode == "" && rtbDesc == "") {
                    alert("Please enter Search Condition");
                }
                else
                    BindPlanTypesGrid();
                args.set_cancel(true);
            }

            function BindPlanTypesGrid() {
                var rtbCode = $find("<%= rtbCode.ClientID %>").get_value();
                var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
                var sortExpressions = $find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpression = "";
                if (rtbCode != "")
                    filterExpression = "p.pln_typ_code like '" + rtbCode + "%'";
                if (rtbDesc != "") {
                    if (filterExpression == "")
                        filterExpression = "p.description like '" + rtbDesc + "%'";
                    else
                        filterExpression = filterExpression + "AND p.description like '" + rtbDesc + "%'";
                }
                sortExpressionsAsSQL = sortExpressions.toString();
                $find("<%= ralplifeBeneDet.ClientID %>").show("<%= tblFind.ClientID %>");
                PageMethods.GetPlanTypesList(sortExpressionsAsSQL, filterExpression, GetPlanTypesListSuccess, GetPlanTypesListFailure);
                return false;
            }

            function GetPlanTypesListSuccess(PlanTypesList) {
                var rgPlanTypes = $find("<%= rgPlanTypes.ClientID %>").get_masterTableView();
                if (PlanTypesList.length > 0) {
                    if (PlanTypesList[0].ErrMsg == "SUCCESS") {
                        rgPlanTypes.clearSelectedItems();
                        rgPlanTypes.set_virtualItemCount(PlanTypesList[0].RowCount);
                        rgPlanTypes.set_dataSource(PlanTypesList)
                        rgPlanTypes.dataBind();

                        //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                        var grid = $find("<%= rgPlanTypes.ClientID %>");
                        var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                        for (var i = 0; i < altRow.length; i++) {
                            altRow[i].style.background = "#E0E0E0";
                        }
                        rgPlanTypes_OnGridCreated($find('<%= rgPlanTypes.ClientID %>'), '');
                    }
                    else {
                        alert(PlanTypesList[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyplanTypeGrid();
                }

                $find("<%= rwPlanTypes.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rwPlanTypes.ClientID %>").set_width(document.getElementById("<%= rgPlanTypes.ClientID %>").clientWidth + 30 + "px");
                $find("<%= ralplifeBeneDet.ClientID %>").hide("<%= tblFind.ClientID %>");
            }

            function GetPlanTypesListFailure(result) {
                alert(result.get_message());
            }

            function rgPlanTypes_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
                if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHeight = browserWinHeight / 2;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rgPlanTypes_OnCommand(sender, args) {
                args.set_cancel(true);
                var rtbCode = $find("<%= rtbCode.ClientID %>").get_value();
                var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
                if (rtbCode == "" && rtbDesc == "") {
                    BindEmptyplanTypeGrid();
                }
                else
                    BindPlanTypesGrid();
            }

            function rgPlanTypes_OnRowSelected(sender, args) {
                document.getElementById("<%= hfPlnTypID.ClientID %>").value = $find("<%= rgPlanTypes.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("pln_typ_id");
                var rcbPlanType = $find("<%= rcbPlanType.ClientID %>");
                rcbPlanType.set_text(args.get_item()._dataItem.pln_typ_code);
                var rtbPlanDesc = $find("<%= rtbPlanDesc.ClientID %>");
                rtbPlanDesc.set_value(args.get_item()._dataItem.desc);
                $find("<%= rwPlanTypes.ClientID %>").close();
            }

            function rcbTreaties_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_text() != "") {
                    document.getElementById("<%= hfTryID.ClientID %>").value = sender.get_value();
                }
            }

            function rcbTreaties_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    document.getElementById("<%= hfTryID.ClientID %>").value = "";
                    sender.clearSelection();
                }
            }

            function rcbFundAllocType_OnClientBlur(sender, args) {
                if (sender.get_text() == "")
                    sender.clearSelection();
            }

            // search treaties option
            function rcbTreaties_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbTreaties_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        sender.commitChanges();
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertTreatyFlag == "YES") {
                            alertTreatyFlag = "NO";
                            alert("Session Expired");
                            return false;
                        }
                    }
                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertTreatyFlag == "YES") {
                                alertTreatyFlag = "NO";
                                alert("Problem in getting Groups. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbTreaties_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function rcbTreaties_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() != null)
                    sender.set_text(sender.get_highlightedItem().get_text());
            }

            function BindEmptyTreatiesGrid() {
                var rgTreaty = $find("<%= rgTreaty.ClientID %>").get_masterTableView();
                rgTreaty.clearSelectedItems();
                rgTreaty.set_dataSource(new Array());
                rgTreaty.dataBind();
                rgTreaty_OnGridCreated($find("<%= rgTreaty.ClientID %>"), '');
            }

            function rbFindButton_OnClientClicking(sender, args) {
                var rtbTryDesc = $find("<%= rtbTryDesc.ClientID %>").get_value();
                var rntbTryId = $find("<%= rntbTryId.ClientID %>").get_value();
                if (rtbTryDesc == "" && rntbTryId == "") {
                    alert("Please enter Search Condition");
                }
                else
                    BindTreatiesGrid();
                args.set_cancel(true);
            }

            function BindTreatiesGrid() {
                var rtbTryDesc = $find("<%= rtbTryDesc.ClientID %>").get_value();
                var rntbTryId = $find("<%= rntbTryId.ClientID %>").get_value();
                var sortExpressions = $find("<%= rgTreaty.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpression = "";
                if (rtbTryDesc != "") {
                    filterExpression = "AND Description like '%" + rtbTryDesc + "%'";
                }
                if (rntbTryId != "") {
                    filterExpression = filterExpression + "AND TryID =" + rntbTryId;
                }
                sortExpressionsAsSQL = sortExpressions.toString();
                if (sortExpressionsAsSQL == "")
                    sortExpressionsAsSQL = "description, effective_date desc";
                $find("<%= ralplifeBeneDet.ClientID %>").show("<%= tblTryFind.ClientID %>");
                wsBackStage.GetTreatyList(sortExpressionsAsSQL, filterExpression, new Array(), GetTreatiesSuccess, GetTreatyFailure);
                return false;
            }

            function GetTreatiesSuccess(TreatyList) {
                var rgTreaty = $find("<%= rgTreaty.ClientID %>").get_masterTableView();
                if (TreatyList.length > 0) {
                    if (TreatyList[0].ErrMsg == "SUCCESS") {
                        rgTreaty.clearSelectedItems();
                        rgTreaty.set_virtualItemCount(TreatyList[0].RowCount);
                        rgTreaty.set_dataSource(TreatyList)
                        rgTreaty.dataBind();

                        //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                        var grid = $find("<%= rgTreaty.ClientID %>");
                        var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                        for (var i = 0; i < altRow.length; i++) {
                            altRow[i].style.background = "#E0E0E0";
                        }
                        rgTreaty_OnGridCreated($find('<%= rgTreaty.ClientID %>'), '');
                    }
                    else {
                        alert(TreatyList[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyTreatiesGrid();
                }

                $find("<%= rwTreaty.ClientID %>").set_height(document.getElementById("<%= tblTryFind.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rwTreaty.ClientID %>").set_width(document.getElementById("<%= rgTreaty.ClientID %>").clientWidth + 30 + "px");
                $find("<%= ralplifeBeneDet.ClientID %>").hide("<%= tblTryFind.ClientID %>");
            }

            function GetTreatyFailure(result) {
                alert(result.get_message());
            }

            function rgTreaty_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
                if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHeight = browserWinHeight / 2;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            function rgTreaty_OnCommand(sender, args) {
                args.set_cancel(true);
                var rtbTryDesc = $find("<%= rtbTryDesc.ClientID %>").get_value();
                var rntbTryId = $find("<%= rntbTryId.ClientID %>").get_value();
                if (rtbTryDesc == "" && rntbTryId == "") {
                    BindEmptyTreatiesGrid();
                }
                else
                    BindTreatiesGrid();
            }

            function rgTreaty_OnRowSelected(sender, args) {
                var try_id = $find("<%= rgTreaty.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("TrtyId");
                document.getElementById("<%= hfTryID.ClientID %>").value = try_id;
                $find("<%= rcbTreaties.ClientID %>").set_text(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_cell("Description").innerHTML.trim());
                $find("<%= rwTreaty.ClientID %>").close();
            }

            function getRadWindow() {
                //Added by Anisha A on 29-Jun-2020 for Rdf to Trdx conversion
                        var oWindow = null;
                        if (window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
            }

            function rbGenerateReport_OnClientClicking(sender, args) {
                //Added by Anisha A on 29-Jun-2020 for Rdf to Trdx conversion
                var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                var p_try_id = document.getElementById("<%= hfTryID.ClientID %>").value;
                var p_pln_typ_id = document.getElementById("<%= hfPlnTypID.ClientID %>").value;
                var p_fnd_type = $find("<%= rcbFundAllocType.ClientID %>").get_text().toString();
                var p_fnd_all_type_rdf = p_fnd_type.replace(" ", "~");
                var p_fnd_all_type_trdx = p_fnd_type;
                var p_bill_date = $find("<%= rdpBillDate.ClientID %>").get_selectedDate();
                var p_bil_ben_amt = $find("<%= rntbPlanVolume.ClientID %>").get_value();
                var p_flag;

                if (p_bill_date == null)
                    p_bill_date = "";
                else
                    p_bill_date = p_bill_date.format("MM-dd-yyyy");

                if (p_fnd_all_type_rdf == "Select") {
                    p_fnd_all_type_rdf = "";
                    p_fnd_all_type_trdx = "";
                }

                if (p_try_id == "")
                    p_flag = "N";
                else
                    p_flag = "Y";

                var rdfFormat = "", trdxFormat = ""; p_for_excel = "";
                if (sender.get_id().toString().indexOf("rbGenerateReport") != -1) {
                    rdfFormat = "PDF";
                    trdxFormat = "pdf";
                    p_for_excel = "N";
                }
                else {
                    rdfFormat = "DELIMITEDDATA";
                    trdxFormat = "xlsx";
                    p_for_excel = "Y";
                }
                $find('<%= ralpLifeBenDet.ClientID %>').show('<%= divControl.ClientID %>');
                var rdfParam = "+P_FOR_EXCEL=" + p_for_excel + "+CG$P_P_GRP_ID=" + p_grp_id + "+CG$P_P_TREATY_ID=" + p_try_id + "+CG$P_P_PLN_TYP_ID=" + p_pln_typ_id + "+CG$P_P_FND_ALL_TYPE=" + p_fnd_all_type_rdf +
                            "+CG$P_P_BILL_DATE=" + p_bill_date + "+CG$P_P_BIL_BEN_AMT=" + p_bil_ben_amt + "+CG$P_P_flag=" + p_flag;
                var trdxParam = "+P_FOR_EXCEL=" + p_for_excel + "+P_GRP_ID=" + p_grp_id + "+P_TREATY_ID=" + p_try_id + "+P_PLN_TYP_ID=" + p_pln_typ_id + "+P_FND_ALL_TYPE=" + p_fnd_all_type_trdx +
                            "+P_BILL_DATE=" + p_bill_date + "+P_BIL_BEN_AMT=" + p_bil_ben_amt + "+P_FLAG=" + p_flag;
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.LifeBenefitDetails(trdxFormat, trdxParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                         wsBackStage.GetReportFileName("bill_benefit_rep_01", rdfFormat, rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                }
                            }

                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("bill_benefit_rep_01", rdfFormat, rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                            else {
                                PageMethods.LifeBenefitDetails(trdxFormat, trdxParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                        }
            }

            function GetReportFileNameSuccess(retVal) {
                retVal = retVal.split("|");
                if (retVal[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal[0]);
                }
                $find('<%= ralpLifeBenDet.ClientID %>').hide('<%= divControl.ClientID %>');
            }

            function GetReportFileNameFailure(result) {
                $find('<%= ralpLifeBenDet.ClientID %>').hide('<%= divControl.ClientID %>');
                alert(result.get_message());
            }
        </script>
    </telerik:RadScriptBlock>
    <div id="divControl" runat="server" style="width: 630px;">
        <table>
            <tr>
                <td colspan="3">
                    <asp:Label ID="lblMand" runat="server" Text="Mandatory Parameter"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td style="height: 30px;">
                    <asp:Label ID="lblBillDate" runat="server" Text="Bill Date"></asp:Label>
                </td>
                <td colspan="3">
                    <telerik:RadDatePicker ID="rdpBillDate" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diBillDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="1">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td colspan="3">
                    <asp:Label ID="lblOpt" runat="server" Text="Optional Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td style="height=30px;">
                    <asp:ImageButton ID="imgSearchTreaty" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                        Height="18px" Width="18px" ToolTip="Search Treaty" OnClientClick="return imgSearchTreaty_OnClientClick(this)" />
                </td>
                <td>
                    <asp:Label ID="lblTreaty" runat="server" Text="NCM Life Treaty"></asp:Label>
                </td>
                <td colspan="3">
                    <telerik:RadComboBox ID="rcbTreaties" runat="server" AppendDataBoundItems="true"
                        OnClientBlur="rcbTreaties_OnClientBlur" TabIndex="2" EmptyMessage="" Width="250px"
                        DropDownWidth="350px" EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbTreaties_OnClientSelectedIndexChanged"
                        MarkFirstMatch="true" DataTextField="description" OnClientItemsRequesting="rcbTreaties_OnClientItemsRequesting"
                        OnClientKeyPressing="rcbTreaties_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbTreaties_OnClientItemsRequested"
                        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                        <HeaderTemplate>
                            <table style="table-layout: fixed;">
                                <tr>
                                    <td align="left" style="width: 250px">
                                        <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                    </td>
                                    <td align="left">
                                        <asp:Label ID="lblTryId" runat="server" Text="Try Id"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                            <table runat="server" style="table-layout:fixed;">
                                <tr>
                                    <td align="left" style="width:250px; vertical-align:top">
                                    #= Text #
                                    </td>
                                    <td align="left" style="vertical-align:top" runat="server">
                                    #= Value #     
                                    </td>                                                                                                                                  
                                </tr>
                            </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="~/wsAccount.asmx" Method="GetTreaties">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td style="height: 30px;">
                    <asp:Label ID="lblFundAllocType" runat="server" Text="Fund Allocation Type"></asp:Label>
                </td>
                <td colspan="3">
                    <telerik:RadComboBox ID="rcbFundAllocType" runat="server" DataSourceID="sdsFundAllocType"
                        EmptyMessage="Select" OnClientBlur="rcbFundAllocType_OnClientBlur" Width="150px"
                        TabIndex="3" HighlightTemplatedItems="true" DataTextField="FND_ALL_TYPE" AllowCustomText="true"
                        AppendDataBoundItems="true" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                        <HeaderTemplate>
                            <asp:Label ID="lblType" runat="server" Text="Fnd All Type"></asp:Label>
                        </HeaderTemplate>
                        <ItemTemplate>
                            <%# Eval("FND_ALL_TYPE")%>
                        </ItemTemplate>
                    </telerik:RadComboBox>
                    <asp:SqlDataSource ID="sdsFundAllocType" ProviderName="System.Data.OracleClient"
                        runat="server" SelectCommand="SELECT 
                                        distinct(pfa.fnd_all_type)                                        
                                    FROM 
                                        plan_fund_allocations pfa
                                    ORDER BY
                                        pfa.fnd_all_type"></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:ImageButton ID="ibSearchPlanTypes" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                        Height="18px" Width="18px" ToolTip="Search Plan Type" OnClientClick="return ibSearchPlanTypes_OnClientClick(this)" />
                </td>
                <td style="height: 30px;">
                    <asp:Label ID="lblPlanType" runat="server" Text="Life Plan Type"></asp:Label>
                </td>
                <td>
                    <telerik:RadComboBox ID="rcbPlanType" runat="server" EmptyMessage="" OnClientBlur="rcbPlanType_OnClientBlur"
                        MarkFirstMatch="true" HighlightTemplatedItems="true" Width="150px" AppendDataBoundItems="true"
                        TabIndex="4" OnClientKeyPressing="rcbPlanType_OnClientKeyPressing" Filter="Contains"
                        ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPlanType_OnClientItemsRequesting"
                        OnClientSelectedIndexChanged="rcbPlanType_OnClientSelectedIndexChanged" OnClientItemsRequested="rcbPlanType_OnClientItemsRequested"
                        DropDownWidth="400px">
                        <WebServiceSettings Path="LifeBenefitDetails.aspx" Method="GetPlanTypes">
                        </WebServiceSettings>
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 100px;">
                                        <asp:Label ID="lblCode" runat="server" Text="Code">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 250px;">
                                        <asp:Label ID="lblDesc" runat="server" Text="Description">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 100px;">
                                            #= Text #
                                        </td>
                                       
                                        <td align="left" valign="top" style="width: 250px; white-space: normal;">
                                            #= Attributes.desc #
                                        </td>
                                    </tr>
                                </table>
                        </ClientItemTemplate>
                    </telerik:RadComboBox>
                </td>
                <td colspan="2">
                    <telerik:RadTextBox ID="rtbPlanDesc" runat="server" Width="300px" ReadOnly="true"
                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td style="width: 20px; height: 30px;">
                    <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                        ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                </td>
                <td>
                    <asp:Label ID="lblGroup" runat="server" Text="Group Num"></asp:Label>
                </td>
                <td style="width: 165px;">
                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                    <telerik:RadTextBox ID="rtbHiddenText" runat="server" Style="display: none;">
                    </telerik:RadTextBox>
                </td>
                <td colspan="2">
                    <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" ReadOnly="true"
                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td>
                    <asp:Label ID="lblPlanVolume" runat="server" Text="All Life Plan Volume"></asp:Label>
                </td>
                <td colspan="3">
                    <telerik:RadNumericTextBox ID="rntbPlanVolume" runat="server" Width="100px" TabIndex="6">
                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                        <NumberFormat DecimalDigits="0" GroupSeparator="" />
                    </telerik:RadNumericTextBox>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td style="width: 186px;">
                </td>
                <td>
                    <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" TabIndex="7"
                        OnClientClicking="rbGenerateReport_OnClientClicking" AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbGenerateExcel" runat="server" Text="Generate Excel" TabIndex="8"
                        OnClientClicking="rbGenerateReport_OnClientClicking" AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                    <asp:HiddenField ID="hfGrpID" runat="server" Value="" />
                    <asp:HiddenField ID="hfTryID" runat="server" Value="" />                    
                    <asp:HiddenField ID="hfPlnTypID" runat="server" Value="" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwPlanTypes" runat="server" AutoSize="True" Behaviors="Close, Move"
            Modal="True" Title="Plan Types" VisibleStatusbar="false" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblFind" runat="server" width="100%" style="white-space: nowrap; table-layout: fixed;">
                    <tr>
                        <td style="width: 40px;">
                        </td>
                        <td style="width: 35px;">
                            <asp:Label ID="lblCode" runat="server" Text="Code"></asp:Label>
                        </td>
                        <td style="width: 130px;">
                            <telerik:RadTextBox ID="rtbCode" runat="server" TabIndex="31" Width="100px">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 70px;">
                            <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                        </td>
                        <td style="width: 120px;">
                            <telerik:RadTextBox ID="rtbDesc" runat="server" TabIndex="32">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                        </td>
                    </tr>
                    <tr align="center">
                        <td colspan="6">
                            <telerik:RadButton ID="rbFndButton" Text="Find Plan Type" runat="server" OnClientClicking="rbFndButton_OnClientClicking"
                                TabIndex="33">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6">
                            <telerik:RadGrid ID="rgPlanTypes" runat="server" AllowFilteringByColumn="false" AllowPaging="false"
                                AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                Width="500px" AllowMultiRowSelection="false">
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings ClientEvents-OnCommand="rgPlanTypes_OnCommand" ClientEvents-OnRowSelected="rgPlanTypes_OnRowSelected"
                                    ClientEvents-OnGridCreated="rgPlanTypes_OnGridCreated">
                                    <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                                </ClientSettings>
                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                    TableLayout="Fixed" ClientDataKeyNames="pln_typ_id" Width="480px">
                                    <NoRecordsTemplate>
                                        <center>
                                            No records to display.</center>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridBoundColumn DataField="pln_typ_code" FilterControlAltText="Filter pln_typ_code column"
                                            HeaderText="Code" SortExpression="pln_typ_code" UniqueName="pln_typ_code">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="150px" />
                                            <ItemStyle HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="desc" FilterControlAltText="Filter desc column"
                                            HeaderText="Description" SortExpression="description" UniqueName="desc">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" />
                                            <ItemStyle HorizontalAlign="Left" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                    <EditFormSettings>
                                        <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                        </EditColumn>
                                    </EditFormSettings>
                                </MasterTableView>
                                <HeaderContextMenu EnableImageSprites="true" CssClass="GridContextMenu GridContextMenu_Default">
                                </HeaderContextMenu>
                            </telerik:RadGrid>
                            <telerik:RadAjaxLoadingPanel ID="ralplifeBeneDet" runat="server">
                            </telerik:RadAjaxLoadingPanel>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwTreaty" runat="server" AutoSize="True" Behaviors="Close, Move"
            Modal="True" Title="Treaties" VisibleStatusbar="false" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblTryFind" runat="server" width="100%" style="white-space: nowrap; table-layout: fixed;">
                    <tr align="center">
                        <td style="width: 35px;">
                        </td>
                        <td style="width: 70px;">
                            <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                        </td>
                        <td style="width: 170px;">
                            <telerik:RadTextBox ID="rtbTryDesc" runat="server" TabIndex="31">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 48px;">
                            <asp:Label ID="lblTryId" runat="server" Text="Try Id"></asp:Label>
                        </td>
                        <td style="width: 103px;">
                            <telerik:RadNumericTextBox ID="rntbTryId" runat="server" TabIndex="32">
                                <NumberFormat DecimalDigits="0" GroupSeparator="" />
                            </telerik:RadNumericTextBox>
                        </td>
                        <td>
                        </td>
                    </tr>
                    <tr align="center">
                        <td colspan="8">
                            <telerik:RadButton ID="rbFindButton" Text="Find Treaty" runat="server" OnClientClicking="rbFindButton_OnClientClicking"
                                TabIndex="33">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="8">
                            <telerik:RadGrid ID="rgTreaty" runat="server" AllowFilteringByColumn="false" AllowPaging="false"
                                AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                Width="570px" AllowMultiRowSelection="false">
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings ClientEvents-OnCommand="rgTreaty_OnCommand" ClientEvents-OnRowSelected="rgTreaty_OnRowSelected"
                                    ClientEvents-OnGridCreated="rgTreaty_OnGridCreated">
                                    <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                                </ClientSettings>
                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                    TableLayout="Auto" ClientDataKeyNames="TrtyId" DataKeyNames="TrtyId" Width="550px">
                                    <NoRecordsTemplate>
                                        <center>
                                            No records to display.</center>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                            HeaderText="Description" SortExpression="Description" UniqueName="Description"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" />
                                            <ItemStyle HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="TrtyId" FilterControlAltText="Filter TrtyId column"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Try Id"
                                            SortExpression="TrtyId" UniqueName="TrtyId">
                                            <HeaderStyle Width="100px" HorizontalAlign="Center" Font-Bold="True" />
                                            <ItemStyle HorizontalAlign="Right" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                    <EditFormSettings>
                                        <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                        </EditColumn>
                                    </EditFormSettings>
                                </MasterTableView>
                                <HeaderContextMenu EnableImageSprites="true" CssClass="GridContextMenu GridContextMenu_Default">
                                </HeaderContextMenu>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
