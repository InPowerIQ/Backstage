<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PremiumBrkDown.aspx.vb"
    Inherits="Account_PremiumBrkDown" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucLocationForGrid.ascx" TagName="ucLocationForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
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
    <form id="fmPremRevLag" runat="server">
        <asp:ScriptManager ID="smPremRevLag" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </asp:ScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPremBrkDown" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbPremRevLag" runat="server">
            <script type="text/javascript" language="javascript">
            var searchButton = "", alertFlag = "YES";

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

            function rcbGroup_SelectedIndexChanged(sender, args) {
                var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                var grpname;
                if (sender.get_text() != "")
                    grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                else
                    grpname = "";
                rtbGroupName.set_value(grpname);
                document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                var hfContextGrpID = document.getElementById("<%= ucLocationForGrid.ClientID %>_hfContextGrpID");
                hfContextGrpID.value = sender.get_value();
                var rcbLocation = $find("<%= ucLocationForGrid.ClientID %>_rcbLocation");
                rcbLocation.clearSelection();
                document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                rcbLocation.get_items().clear();
                rcbLocation.enable();
                $find("<%= rtbLocDesc.ClientID %>").set_value("");
            }

            function rcbGroup_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    var hfContextGrpID = document.getElementById("<%= ucLocationForGrid.ClientID %>_hfContextGrpID");
                    hfContextGrpID.value = "";
                    var rcbLocation = $find("<%= ucLocationForGrid.ClientID %>_rcbLocation");
                    rcbLocation.clearSelection();
                    document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                    rcbLocation.get_items().clear();
                    sender.clearSelection();
                    rcbLocation.disable();
                    $find("rtbLocDesc").set_value("");
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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
            
            function ibSearchGroup_OnClientClick(sender) {
                if (sender.id.toString().indexOf("ibSearchFromGroup") != -1) {
                    searchButton = "FROM";
                    ucSearchFromGroup();
                }
                else if (sender.id.toString().indexOf("ibSearchToGroup") != -1) {
                    searchButton = "TO";
                    ucSearchFromGroup();
                }
                else {
                    searchButton = "GROUP";
                    ucSearchGroup('', 'N');
                }
                return false;
            }

            function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                $find("<%= rtbGroupName.ClientID %>").set_value(grp_name);
                var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup");
                rcbGroup.set_text(grp_num);
                var hfContextGrpID = document.getElementById("<%= ucLocationForGrid.ClientID %>_hfContextGrpID");
                hfContextGrpID.value = grp_id;
                document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                var rcbLocation = $find("<%= ucLocationForGrid.ClientID %>_rcbLocation");
                rcbLocation.clearSelection();
                document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                rcbLocation.get_items().clear();
                rcbLocation.enable();
                $find("<%= rtbLocDesc.ClientID %>").set_value("");
            }

            function rcbDisbType_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function rbGenExcel_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valEarned")) {
                    Page_BlockSubmit = false;
                    return false;
                }

                var rcbFromGroup = $find("<%= rcbFromGroup.ClientID %>").get_text();
                var rcbToGroup = $find("<%= rcbFromGroup.ClientID %>").get_text();
                if (rcbFromGroup != "" && rcbToGroup != "" && rcbFromGroup > rcbToGroup) {
                    alert("Please check the Group Number Range");
                    return false;
                }

                $find("<%= ralpPremBrkDown.ClientID %>").show("<%= rmPremBrkDown.ClientID %>");
                var month = $find("<%= rntbBillMonth.ClientID %>").get_value();
                var year = $find("<%= rntbBillYear.ClientID %>").get_value();
                var report_format;
                if (sender.get_id().toString().indexOf("rbGenExcel") != -1)
                    report_format = "EXCEL";
                else
                    report_format = "PDF";
                 
                 if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.InsertTempTable(year, month, rcbFromGroup, rcbToGroup, report_format,"TRDX", GetReportFileNameSuccess, GetReportFileNameFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            PageMethods.InsertTempTable(year, month, rcbFromGroup, rcbToGroup, report_format,"RDF", GetReportFileNameSuccess, GetReportFileNameFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    PageMethods.InsertTempTable(year, month, rcbFromGroup, rcbToGroup, report_format,"RDF", GetReportFileNameSuccess, GetReportFileNameFailure);
                                }
                                else {
                                    PageMethods.InsertTempTable(year, month, rcbFromGroup, rcbToGroup, report_format,"TRDX", GetReportFileNameSuccess, GetReportFileNameFailure);
                                }
                            } 
            }

            function rcbLocation_OnClientSelectedIndexChanged(sender, args) {
                var rtbLocDesc = $find("<%= rtbLocDesc.ClientID %>");
                var desc;
                if (sender.get_text() != "")
                    desc = sender.get_selectedItem().get_attributes().getAttribute("description");
                else
                    desc = "";
                rtbLocDesc.set_value(desc);
                document.getElementById("<%= hfRepLocID.ClientID %>").value = sender.get_value();
            }

            function rcbLocation_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbLocDesc.ClientID %>").set_value("");
                    document.getElementById("<%= hfRepLocID.ClientID %>").value = "";
                }
            }

            function ibSearchLocation_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfGrpID.ClientID %>").value == "")
                    alert("Please select Group");
                else
                    ucLocation();
                return false;
            }

            function ucLocationReturn(rep_loc_id, description) {
                document.getElementById("<%= hfRepLocID.ClientID %>").value = rep_loc_id;
                $find("<%= rtbLocDesc.ClientID %>").set_value(description);
            }

            function rntbBillYear_OnBlur(sender, args) {
                var year = sender.get_value();
                if (parseInt(year) < 1900 || parseInt(year) > 3000) {
                    alert("The year should be in the format 'YYYY'");
                    sender.focus();
                }
            }

            function rntbBillMonth_OnBlur(sender, args) {
                var month = sender.get_value();
                if (parseInt(month) < 1 || parseInt(month) > 12) {
                    alert("The month should be from 1 to 12");
                    sender.focus();
                }
            }

            // Reporting location lov
            function rcbFromGroup_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbFromGroup_OnClientItemsRequested(sender, args) {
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

            function rcbFromGroup_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.get_highlightedItem().select();
                    }
                }
            }

            function rcbFromGroup_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    if (sender.get_id().toString().indexOf("rcbFromGroup") != -1) {
                        $find("<%= rtbFromGroupName.ClientID %>").set_value("");
                    }
                    else {
                        $find("<%= rtbToGroupName.ClientID %>").set_value("");
                    }
                }
            }

            function rcbFromGroup_OnClientSelectedIndexChanged(sender, args) {
                var grpname;
                if (sender.get_text() != "")
                    grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                else
                    grpname = "";
                if (sender.get_id().toString().indexOf("rcbFromGroup") != -1) {
                    $find("<%= rtbFromGroupName.ClientID %>").set_value(grpname);
                }
                else {
                    $find("<%= rtbToGroupName.ClientID %>").set_value(grpname);
                }
            }

            // Search group option
            function rgFindGrp_OnCommand(sender, args) {
                args.set_cancel(true);
                var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
                var txtLocation = $telerik.findElement(filterRow[0], "rep_loc_code");
                var txtGrpNum = $telerik.findElement(filterRow[0], "grp_num");
                var txtDesc = $telerik.findElement(filterRow[0], "description");
                if (txtLocation.value == "" && txtGrpNum.value == "" && txtDesc.value == "")
                    BindEmptyGrpGrid();
                else
                    BindGrpFTGrid();
            }

            function BindEmptyGrpGrid() {
                var rgFindGrp = $find("<%= rgFindGrp.ClientID %>").get_masterTableView();
                rgFindGrp.clearSelectedItems();
                rgFindGrp.set_virtualItemCount(0);
                rgFindGrp.set_dataSource(new Array());
                rgFindGrp.dataBind();
                $find("<%= rgFindGrp.ClientID %>").get_masterTableView().get_filterExpressions().clear();
                $find("<%= rgFindGrp.ClientID %>").get_element().style.height = "100" + "px";
                $find("<%= rgFindGrp.ClientID %>").repaint();
                $find("<%= rwFindGrp.ClientID %>").set_height(document.getElementById("<%= tblFindGroup.ClientID %>").clientHeight + 50 + "px");
            }

            function BindGrpFTGrid() {
                var sortExpressions = $find("<%= rgFindGrp.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpressions = $find("<%= rgFindGrp.ClientID %>").get_masterTableView().get_filterExpressions();

                sortExpressionsAsSQL = sortExpressions.toString();

                for (var i = 0; i < $find("<%=rgFindGrp.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
                    $find("<%=rgFindGrp.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
                }

                $find("<%= ralpFindGrp.ClientID %>").show("<%= rgFindGrp.ClientID %>");
                var masterTableView = $find("<%= rgFindGrp.ClientID %>").get_masterTableView();
                PageMethods.GetGroupList(sortExpressionsAsSQL, filterExpressions.toList(), GetGroupListSuccess, GetGroupListFailure);
                return false;
            }

            function rgFindGrp_GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = dataHeight + "px";
                    }
                }
            }

            function rgFindGrp_OnRowSelected(sender, args) {
                $find("<%= rwFindGrp.ClientID %>").close();
                if (searchButton == "FROM") {
                    $find("<%= rtbFromGroupName.ClientID %>").set_value(args.get_item()._dataItem.Name);
                    var rcbFromGroup = $find("<%= rcbFromGroup.ClientID %>");
                    rcbFromGroup.set_text(args.get_item()._dataItem.grp_num);
                }
                else {
                    $find("<%= rtbToGroupName.ClientID %>").set_value(args.get_item()._dataItem.Name);
                    var rcbToGroup = $find("<%= rcbToGroup.ClientID %>");
                    rcbToGroup.set_text(args.get_item()._dataItem.grp_num);
                }
            }

            function GetGroupListSuccess(grpList) {
                var rgFindGrp = $find("<%= rgFindGrp.ClientID %>").get_masterTableView();
                if (grpList.length > 0) {
                    if (grpList[0].ErrMsg == "SUCCESS") {
                        rgFindGrp.clearSelectedItems();
                        rgFindGrp.set_virtualItemCount(grpList[0].RowCount);
                        rgFindGrp.set_dataSource(grpList)
                        rgFindGrp.dataBind();

                        //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                        var grid = $find("<%= rgFindGrp.ClientID %>");
                        var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                        for (var i = 0; i < altRow.length; i++) {
                            altRow[i].style.background = "#E0E0E0";
                        }

                        if ($find("<%= rgFindGrp.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {

                            var Height = $find("<%= rgFindGrp.ClientID %>").get_masterTableView().get_element().clientHeight + 85;

                            $find("<%= rgFindGrp.ClientID %>").get_element().style.height = Height + "px";
                            $find("<%= rgFindGrp.ClientID %>").repaint();
                        }
                        else if ($find("<%= rgFindGrp.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {

                            $find("<%= rgFindGrp.ClientID %>").get_element().style.height = "400" + "px";
                            $find("<%= rgFindGrp.ClientID %>").repaint();
                        }
                        else if ($find("<%= rgFindGrp.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {

                            $find("<%= rgFindGrp.ClientID %>").get_element().style.height = $find("<%= rgFindGrp.ClientID %>").get_masterTableView().get_element().clientHeight + 70 + "px";
                            $find("<%= rgFindGrp.ClientID %>").repaint();
                        }
                    }
                    else {
                        alert(grpList[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyGrpGrid();
                }

                $find("<%= rwFindGrp.ClientID %>").set_height(document.getElementById("<%= tblFindGroup.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rwFindGrp.ClientID %>").set_width(document.getElementById("<%= rgFindGrp.ClientID %>").clientWidth + 30 + "px");
                $find("<%= ralpFindGrp.ClientID %>").hide("<%= rgFindGrp.ClientID %>")
            }

            function GetGroupListFailure(result) {
                alert(result.get_message());
            }

            function ucSearchFromGroup() {
                //To clear filter expression and filter text box
                var grid = $find("<%= rgFindGrp.ClientID %>");
                var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

                var txtLocation = $telerik.findElement(filterRow[0], "rep_loc_code");
                txtLocation.value = "";
                var txtGrpNum = $telerik.findElement(filterRow[0], "grp_num");
                txtGrpNum.value = "";
                var txtDesc = $telerik.findElement(filterRow[0], "description");
                txtDesc.value = "";

                BindEmptyGrpGrid();
                $find("<%= rwFindGrp.ClientID %>").show();
            }

            function rbCashedGenRep_OnClientClicking(sender, args) {   
                if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                    alert("Please select Group");
                    return false;
                }
                if (!Page_ClientValidate("valCashBrkDown")) {
                    Page_BlockSubmit = false;
                    return false;
                }
                $find('<%= ralpPremBrkDown.ClientID %>').show('<%= rmPremBrkDown.ClientID %>');

                var p_rep_loc_id = document.getElementById("<%= hfRepLocID.ClientID %>").value;
                var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                var p_from_app_date = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                var p_to_app_date = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                var p_for_excel="Y";
                var trdxformat = "xlsx";
                var filename = "PremiumPaidBreakup";
                if (sender.get_id().toString().indexOf("rbCashedGenRep") != -1) {
                    trdxformat = "PDF";
                    p_for_excel = "N";
                }               
                var rdfparam = "+p_grp_id=" + p_grp_id + "+p_rep_loc_id=" + p_rep_loc_id + "+p_from_date=" + p_from_app_date + "+p_end_date=" + p_to_app_date;
                var trdxparam = "+P_GRP_ID=" + p_grp_id + "+P_REP_LOC_ID=" + p_rep_loc_id + "+P_FROM_DATE=" + p_from_app_date + "+P_END_DATE=" + p_to_app_date + "+P_FOR_EXCEL=" + p_for_excel;
               // wsBackStage.GetReportFileName("premium_paid_breakup", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                    // Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;                    
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunPremiumBrkDownReport(trdxparam, trdxformat,filename, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {                               
                               wsBackStage.GetReportFileName("premium_paid_breakup", "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                        }

                    }
                }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("premium_paid_breakup", "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunPremiumBrkDownReport(trdxparam, trdxformat, filename,GetReportFileNameSuccess, GetReportFileNameFailure);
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
                    alert(retVal.split("|")[1]);
                }
                $find('<%= ralpPremBrkDown.ClientID %>').hide('<%= rmPremBrkDown.ClientID %>');
            }

            function GetReportFileNameFailure(result) {
                $find('<%= ralpPremBrkDown.ClientID %>').hide('<%= rmPremBrkDown.ClientID %>');
                alert(result.get_message());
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
            <table id="tblPremBrkDown" runat="server">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsPremBrkDown" runat="server" MultiPageID="rmPremBrkDown">
                            <Tabs>
                                <telerik:RadTab Text="On Earned" Value="OnEarned" PageViewID="rpvOnEarned">
                                </telerik:RadTab>
                                <telerik:RadTab Text="On Cashed" Value="OnCashed" PageViewID="rpvOnCashed">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmPremBrkDown" runat="server" Width="100%" SelectedIndex="0"
                            RenderSelectedPageOnly="false">
                            <telerik:RadPageView ID="rpvOnEarned" runat="server" Width="100%">
                                <table>
                                    <tr>
                                        <td height="30px"></td>
                                        <td>
                                            <asp:Label ID="lblBillYear" runat="server" Text="Bill Year"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbBillYear" runat="server" Width="100px" TabIndex="1">
                                                <NumberFormat DecimalDigits="0" GroupSeparator="" />
                                                <ClientEvents OnBlur="rntbBillYear_OnBlur" OnKeyPress="RestrictEnterKey" />
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblMandYear" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblBillMonth" runat="server" Text="Bill Month"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbBillMonth" runat="server" Width="100px" TabIndex="2">
                                                <NumberFormat DecimalDigits="0" GroupSeparator="" />
                                                <ClientEvents OnBlur="rntbBillMonth_OnBlur" OnKeyPress="RestrictEnterKey" />
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblMandMonth" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2"></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvBillYear" runat="server" ControlToValidate="rntbBillYear"
                                                ValidationGroup="valEarned" InitialValue="" ErrorMessage="Please enter Bill Year"
                                                ForeColor="Red" Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvBillMonth" runat="server" ControlToValidate="rntbBillMonth"
                                                ValidationGroup="valEarned" InitialValue="" ErrorMessage="Please enter Bill Month"
                                                ForeColor="Red" Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="ibSearchFromGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                                        </td>
                                        <td height="30px">
                                            <asp:Label ID="lblGrpNum" runat="server" Text="From Group"></asp:Label>
                                        </td>
                                        <td width="170px" align="left">
                                            <telerik:RadComboBox ID="rcbFromGroup" runat="server" AppendDataBoundItems="true"
                                                OnClientSelectedIndexChanged="rcbFromGroup_OnClientSelectedIndexChanged" EmptyMessage=""
                                                Width="150px" DropDownWidth="420px" EnableLoadOnDemand="true" OnClientBlur="rcbFromGroup_OnClientBlur"
                                                MarkFirstMatch="true" DataTextField="grp_num" OnClientItemsRequesting="rcbFromGroup_OnClientItemsRequesting"
                                                TabIndex="3" OnClientKeyPressing="rcbFromGroup_OnClientKeyPressing" Filter="StartsWith"
                                                OnClientItemsRequested="rcbFromGroup_OnClientItemsRequested" ChangeTextOnKeyBoardNavigation="true"
                                                AutoPostBack="false">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 120px;">
                                                                <asp:Label ID="lblLocation" runat="server" Text="Location">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                <table>
                                                      <tr>
                                                            <td align="left" style="width: 100px;">
                                                                #= Text #
                                                              </td>
                                                              <td align="left" style="width:120px;">
                                                                    #= Attributes.rep_loc_code #     
                                                               </td>
                                                               <td align="left" >
                                                                    #= Attributes.desc #     
                                                               </td>                                               
                                                       </tr>
                                                 </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="PremiumBrkDown.aspx" Method="GetRepLoc">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblFromGrpName" runat="server" Text="Group Name"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbFromGroupName" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="ibSearchToGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                                        </td>
                                        <td height="30px">
                                            <asp:Label ID="lblToGroup" runat="server" Text="To Group"></asp:Label>
                                        </td>
                                        <td width="160px" align="left">
                                            <telerik:RadComboBox ID="rcbToGroup" runat="server" AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbFromGroup_OnClientSelectedIndexChanged"
                                                EmptyMessage="" Width="150px" DropDownWidth="420px" EnableLoadOnDemand="true"
                                                OnClientBlur="rcbFromGroup_OnClientBlur" MarkFirstMatch="true" DataTextField="grp_num"
                                                OnClientItemsRequesting="rcbFromGroup_OnClientItemsRequesting" TabIndex="4" OnClientKeyPressing="rcbFromGroup_OnClientKeyPressing"
                                                Filter="StartsWith" OnClientItemsRequested="rcbFromGroup_OnClientItemsRequested"
                                                ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 120px;">
                                                                <asp:Label ID="lblLocation" runat="server" Text="Location">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                <table>
                                                      <tr>
                                                            <td align="left" style="width: 100px;">
                                                                #= Text #
                                                              </td>
                                                              <td align="left" style="width:120px;">
                                                                    #= Attributes.rep_loc_code #     
                                                               </td>
                                                               <td align="left" >
                                                                    #= Attributes.desc #     
                                                               </td>                                               
                                                       </tr>
                                                 </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="PremiumBrkDown.aspx" Method="GetRepLoc">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblToGrpName" runat="server" Text="Group Name"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbToGroupName" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td width="173px"></td>
                                        <td>
                                            <telerik:RadButton ID="rbGenExcel" Text="Excel" runat="server" TabIndex="5"
                                                OnClientClicking="rbGenExcel_OnClientClicking" ValidationGroup="valEarned" AutoPostBack="false">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbGenReport" Text="PDF" runat="server" TabIndex="6"
                                                OnClientClicking="rbGenExcel_OnClientClicking" ValidationGroup="valEarned" AutoPostBack="false">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                            </telerik:RadButton>
                                            <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvOnCashed" runat="server" Width="100%">
                                <table>
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                                            <uc:ucsearchgroup id="ucSearchGroup" runat="server" />
                                        </td>
                                        <td height="30px">
                                            <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                        </td>
                                        <td width="160px" align="left">
                                            <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                        </td>
                                        <td>
                                            <asp:Label ID="lblGroupName" runat="server" Text="Group Name"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="ibSearchLocation" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Location" Width="18px" Height="18px" OnClientClick="return ibSearchLocation_OnClientClick(this);" />
                                        </td>
                                        <td height="30px">
                                            <asp:Label ID="lblLocation" runat="server" Text="Bill Location"></asp:Label>
                                        </td>
                                        <td>
                                            <uc:ucLocationForGrid ID="ucLocationForGrid" runat="server" />
                                        </td>
                                        <td>
                                            <asp:Label ID="lblLocDesc" runat="server" Text="Description"></asp:Label>
                                        </td>
                                        <td style="width: 313px">
                                            <telerik:RadTextBox ID="rtbLocDesc" runat="server" Width="250px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td></td>
                                        <td height="30px">
                                            <asp:Label ID="lblDateFrom" runat="server" Text="Applied Date - From"></asp:Label>
                                        </td>
                                        <td width="170px" align="left">
                                            <telerik:RadDatePicker ID="rdpDateFrom" runat="server" CssClass="rsAdvDatePicker"
                                                MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                                Width="100px">
                                                <DateInput ID="diDateFrom" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    TabIndex="13">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblFromMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblBillToDate" runat="server" Text="To"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                                                DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                                                <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    TabIndex="14">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblToMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2"></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvDateFrom" runat="server" ControlToValidate="rdpDateFrom"
                                                ValidationGroup="valCashBrkDown" InitialValue="" ErrorMessage="Please Select From Date"
                                                ForeColor="Red" Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td></td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                                ValidationGroup="valCashBrkDown" InitialValue="" ErrorMessage="Please Select To Date"
                                                ForeColor="Red" Display="Dynamic">
                                            </asp:RequiredFieldValidator>
                                            <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                                Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="valCashBrkDown"
                                                ControlToCompare="rdpDateFrom" ErrorMessage="Please check the Date Range"></asp:CompareValidator>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="width: 245px;"></td>
                                        <td>
                                            <telerik:RadButton ID="rbCashedGenRep" Text="Generate Report" runat="server" TabIndex="15"
                                                ValidationGroup="valCashBrkDown" OnClientClicking="rbCashedGenRep_OnClientClicking" AutoPostBack="false">
                                            </telerik:RadButton>
                                            <asp:HiddenField ID="hfRepLocID" runat="server" Value="" />
                                            <asp:HiddenField ID="hfGrpID" runat="server" Value="" />
                                            <telerik:RadButton ID="rbExcel" Text="Generate Excel" runat="server" TabIndex="16"
                                                ValidationGroup="valCashBrkDown" OnClientClicking="rbCashedGenRep_OnClientClicking" AutoPostBack="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwFindGrp" runat="server" AutoSize="True" Behaviors="Move,Close"
                DestroyOnClose="true" Modal="True" Title="Group" KeepInScreenBounds="true" VisibleStatusbar="false">
                <ContentTemplate>
                    <table id="tblFindGroup" runat="server">
                        <tr>
                            <td align="center">
                                <telerik:RadGrid ID="rgFindGrp" runat="server" AllowFilteringByColumn="true" AllowPaging="false"
                                    AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                    Width="670px" AllowMultiRowSelection="false">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings ClientEvents-OnCommand="rgFindGrp_OnCommand" ClientEvents-OnRowSelected="rgFindGrp_OnRowSelected"
                                        ClientEvents-OnGridCreated="rgFindGrp_GridCreated">
                                        <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                        TableLayout="Auto" ClientDataKeyNames="rep_loc_id" Width="650px">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group" UniqueName="grp_num"
                                                SortExpression="grp_num" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                FilterControlWidth="70px" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                HeaderStyle-Width="100px" ItemStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                                AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-HorizontalAlign="Left">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Location" DataField="rep_loc_code" UniqueName="rep_loc_code"
                                                SortExpression="rep_loc_code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" FilterControlWidth="110px" CurrentFilterFunction="StartsWith"
                                                AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Description" DataField="description" UniqueName="description"
                                                ItemStyle-HorizontalAlign="Left" SortExpression="description" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" HeaderStyle-Width="250px" ItemStyle-Wrap="false"
                                                HeaderStyle-HorizontalAlign="Center" FilterControlWidth="210px" CurrentFilterFunction="StartsWith"
                                                AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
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
                        <tr>
                            <td>
                                <telerik:RadAjaxLoadingPanel ID="ralpFindGrp" runat="server">
                                </telerik:RadAjaxLoadingPanel>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </form>
</body>
</html>
