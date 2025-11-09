<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CashDistReport.aspx.vb"
    Inherits="Account_CashDistReport" %>
<%@ Register Src="~/Tools/ucTreaties.ascx" TagName="ucTreaties" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style runat="server" type="text/css">
        .rbDecorated {
            width: 105px;
        }
    </style>
</head>
<body>
    <form id="fmCashDistRep" runat="server">
        <asp:ScriptManager ID="smCashDistRep" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </asp:ScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCashDistRep" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCashDistRep" runat="server">
            <script type="text/javascript" language="javascript">
                var searchButton = "", alertFlag = "YES";
                var ExcelName;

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
                    var rtbFromGroupName = $find("<%= rtbFromGroupName.ClientID %>");
                    var rtbToGroupName = $find("<%= rtbToGroupName.ClientID %>");
                    var grpname;
                    if (sender.get_text() != "")
                        grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                    else
                        grpname = "";
                    if (sender.get_id().toString().indexOf("ucFromGroupForGrid") == -1) {
                        rtbToGroupName.set_value(grpname);
                    }
                    else {
                        rtbFromGroupName.set_value(grpname);
                    }
                }

                function rcbGroup_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        if (sender.get_id().toString().indexOf("ucFromGroupForGrid") == -1) {
                            $find("<%= rtbToGroupName.ClientID %>").set_value("");
                        }
                        else {
                            $find("<%= rtbFromGroupName.ClientID %>").set_value("");
                        }
                        sender.clearSelection();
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
                    }
                    else
                        searchButton = "TO";
                    ucSearchGroup('', 'N');
                    return false;
                }

                function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                    if (searchButton == "FROM") {
                        $find("<%= rtbFromGroupName.ClientID %>").set_value(grp_name);
                        var rcbGroup = $find("<%= ucFromGroupForGrid.ClientID %>_rcbGroup");
                        rcbGroup.set_text(grp_num);
                    }
                    else {
                        $find("<%= rtbToGroupName.ClientID %>").set_value(grp_name);
                        var rcbGroup = $find("<%= ucToGroupForGrid.ClientID %>_rcbGroup");
                        rcbGroup.set_text(grp_num);
                    }
                }
                
                function rcbDisbType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function ucTreatyReturn(try_id) {
                    document.getElementById("<%= hfTryID.ClientID %>").value = try_id;
                }

                function rbGenExcel_OnClientClicking(sender, args) {
                    var rcbFromGroup = $find("<%= ucFromGroupForGrid.ClientID %>_rcbGroup").get_text();
                    var rcbToGroup = $find("<%= ucToGroupForGrid.ClientID %>_rcbGroup").get_text();
                    var rcbFeeCode = $find("<%= rcbFeeTypes.ClientID %>").get_text();
                    var p_ernd_from_date = $find("<%= rdpErndFromDate.ClientID %>").get_selectedDate();
                    var p_ernd_to_date = $find("<%= rdpErndToDate.ClientID %>").get_selectedDate();
                    var p_rec_from_date = $find("<%= rdpRecFromDate.ClientID %>").get_selectedDate();
                    var p_rec_to_date = $find("<%= rdpRecToDate.ClientID %>").get_selectedDate();
                    var p_treaty = document.getElementById("<%= hfTryID.ClientID %>").value;
                    if (rcbFromGroup != "" && rcbToGroup != "" && rcbFromGroup > rcbToGroup) {
                        alert("Please check the Group Number Range");
                        return false;
                    }

                    if (!Page_ClientValidate("valCashDistRep")) {
                        return false;
                    }

                    if (p_ernd_from_date == null)
                        p_ernd_from_date = "";
                    else
                        p_ernd_from_date = p_ernd_from_date.format("dd-MMM-yyyy");

                    if (p_ernd_to_date == null)
                        p_ernd_to_date = "";
                    else
                        p_ernd_to_date = p_ernd_to_date.format("dd-MMM-yyyy");

                    if (p_rec_from_date == null)
                        p_rec_from_date = "";
                    else
                        p_rec_from_date = p_rec_from_date.format("dd-MMM-yyyy");

                    if (p_rec_to_date == null)
                        p_rec_to_date = "";
                    else
                        p_rec_to_date = p_rec_to_date.format("dd-MMM-yyyy");

                    var format = "", p_for_excel = "", rep_name;
                    if (sender.get_id().toString().indexOf("rbGenExcel") == -1) {
                        format = "PDF";
                        p_for_excel = "N";
                    }
                    else {
                        format = "DELIMITEDDATA+DELIMITED_HDR=NO";
                        p_for_excel = "Y";
                    }

                    if (document.getElementById("<%= cbWithTreaty.ClientID %>").checked)
                        rep_name = "rpt_cash_dist";
                    else
                        rep_name = "cash_distribution";

                    if (rep_name == "cash_distribution") {
                        $find('<%= ralpCashDistRep.ClientID %>').show('<%= divControl.ClientID %>');
                        var ReportName = "CashDistributionReport";
                        var des_type;
                        var paramList = "+P_FEE_CODE=" + rcbFeeCode +
                            "+P_GRP_NUM_FROM=" + rcbFromGroup +
                            "+P_GRP_NUM_TO=" + rcbToGroup +
                            "+P_RECEIPT_DATE_FROM=" + p_rec_from_date +
                            "+P_RECEIPT_DATE_TO=" + p_rec_to_date +
                            "+P_EARNED_DATE_FROM=" + p_ernd_from_date +
                            "+P_EARNED_DATE_TO=" + p_ernd_to_date;
                        if (p_for_excel == "Y") {
                            des_type = "xlsx";
                            paramList = paramList + "+P_FOR_EXCEL=Y";
                        }
                        else if (p_for_excel == "N") {
                            des_type = "PDF";
                            paramList = paramList + "+P_FOR_EXCEL=N";
                        }
                        PageMethods.RunCashDistReport(ReportName, paramList, des_type, RunCashDistReportSuccess, RunCashDistReporFailure);
                        return false;
                    }
                    if (rep_name == "rpt_cash_dist") {
                        $find('<%= ralpCashDistRep.ClientID %>').show('<%= divControl.ClientID %>');
                        var ReportName = "RptCashDistReport";
                        var des_type;
                        var paramList = "+P_FEE_CODE=" + rcbFeeCode +
                            "+P_GRP_NUM_FROM=" + rcbFromGroup +
                            "+P_GRP_NUM_TO=" + rcbToGroup +
                            "+P_RECEIPT_DATE_FROM=" + p_rec_from_date +
                            "+P_RECEIPT_DATE_TO=" + p_rec_to_date +
                            "+P_EARNED_DATE_FROM=" + p_ernd_from_date +
                            "+P_EARNED_DATE_TO=" + p_ernd_to_date +
                            "+P_TRY_ID=" + p_treaty;
                        if (p_for_excel == "Y") {
                            PageMethods.CallTRDXStoredProcedure(rcbFeeCode, rcbFromGroup, rcbToGroup, p_rec_from_date, p_rec_to_date, p_ernd_from_date, p_ernd_to_date, p_treaty, RunCashDistReportSuccess, RunCashDistReporFailure);
                        }
                        else if (p_for_excel == "N") {
                            des_type = "PDF";
                            paramList = paramList +
                                "+P_FOR_EXCEL=N";
                            PageMethods.RunCashDistReport(ReportName, paramList, des_type, RunCashDistReportSuccess, RunCashDistReporFailure);
                        }
                       return false;
                    }
                }

                function RunCashDistReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        $find('<%= ralpCashDistRep.ClientID %>').hide('<%= divControl.ClientID %>');
                        document.getElementById("<%= hfReportName.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);
                        $find('<%= ralpCashDistRep.ClientID %>').hide('<%= divControl.ClientID %>');
                    }
                }

                function RunCashDistReporFailure(returnMsg) {
                    $find('<%= ralpCashDistRep.ClientID %>').hide('<%= divControl.ClientID %>');
                    alert(returnMsg.get_message());
                }

                function rcbFeeTypes_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rcbFeeTypes_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbFeeTypes_OnClientItemsRequested(sender, args) {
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

                //Fee Type search option
                function ibSearchFeeCodes_OnClientClick(sender, args) {
                    var grid = $find("<%= rgFeeCodes.ClientID %>");
                    $find("<%= rtbCode.ClientID %>").set_value("");
                    $find("<%= rtbDesc.ClientID %>").set_value("");
                    BindEmptyFeeTypeGrid();
                    $find("<%= rwFeeCodes.ClientID %>").show();
                    return false;
                }

                function BindEmptyFeeTypeGrid() {
                    var rgFeeCodes = $find("<%= rgFeeCodes.ClientID %>").get_masterTableView();
                    rgFeeCodes.clearSelectedItems();
                    rgFeeCodes.set_dataSource(new Array());
                    rgFeeCodes.dataBind();
                    rgFeeCodes_OnGridCreated($find("<%= rgFeeCodes.ClientID %>"), '');
                }

                function rbFndButton_OnClientClicking(sender, args) {
                    var rtbCode = $find("<%= rtbCode.ClientID %>").get_value();
                    var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
                    if (rtbCode == "" && rtbDesc == "") {
                        alert("Please enter Search Condition");
                    }
                    else
                        BindFeeTypesGrid();
                    args.set_cancel(true);
                }

                function BindFeeTypesGrid() {
                    var rtbCode = $find("<%= rtbCode.ClientID %>").get_value();
                    var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
                    var sortExpressions = $find("<%= rgFeeCodes.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterExpression = "";
                    if (rtbCode != "")
                        filterExpression = "f.fee_code like '" + rtbCode + "%'";
                    if (rtbDesc != "") {
                        if (filterExpression == "")
                            filterExpression = "f.description like '" + rtbDesc + "%'";
                        else
                            filterExpression = filterExpression + "AND f.description like '" + rtbDesc + "%'";
                    }
                    sortExpressionsAsSQL = sortExpressions.toString();
                    $find("<%= ralpCashDistRep.ClientID %>").show("<%= tblFind.ClientID %>");
                    PageMethods.GetFeeTypesList(sortExpressionsAsSQL, filterExpression, GetFeeTypesListSuccess, GetFeeTypesListFailure);
                    return false;
                }

                function GetFeeTypesListSuccess(FeeTypesList) {
                    var rgFeeCodes = $find("<%= rgFeeCodes.ClientID %>").get_masterTableView();
                    if (FeeTypesList.length > 0) {
                        if (FeeTypesList[0].ErrMsg == "SUCCESS") {
                            rgFeeCodes.clearSelectedItems();
                            rgFeeCodes.set_virtualItemCount(FeeTypesList[0].RowCount);
                            rgFeeCodes.set_dataSource(FeeTypesList)
                            rgFeeCodes.dataBind();

                            //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                            var grid = $find("<%= rgFeeCodes.ClientID %>");
                        var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                        for (var i = 0; i < altRow.length; i++) {
                            altRow[i].style.background = "#E0E0E0";
                        }
                        rgFeeCodes_OnGridCreated($find('<%= rgFeeCodes.ClientID %>'), '');
                        }
                        else {
                            alert(FeeTypesList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyFeeTypeGrid();
                    }

                    $find("<%= rwFeeCodes.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");
                    $find("<%= rwFeeCodes.ClientID %>").set_width(document.getElementById("<%= rgFeeCodes.ClientID %>").clientWidth + 30 + "px");
                    $find("<%= ralpCashDistRep.ClientID %>").hide("<%= tblFind.ClientID %>");
                }

                function GetFeeTypesListFailure(result) {
                    alert(result.get_message());
                }

                function rgFeeCodes_OnGridCreated(sender, args) {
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

                function rgFeeCodes_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rtbCode = $find("<%= rtbCode.ClientID %>").get_value();
                    var rtbDesc = $find("<%= rtbDesc.ClientID %>").get_value();
                    if (rtbCode == "" && rtbDesc == "") {
                        BindEmptyFeeTypeGrid();
                    }
                    else
                        BindFeeTypesGrid();
                }

                function rgFeeCodes_OnRowSelected(sender, args) {
                    var rcbFeeTypes = $find("<%= rcbFeeTypes.ClientID %>");
                    rcbFeeTypes.set_text(args.get_item()._dataItem.fee_code);
                    $find("<%= rwFeeCodes.ClientID %>").close();
                }

                function cbWithTreaty_OnClientClick(sender, args) {
                    if (sender.checked == false) {
                        $find("<%= ucTreaties.ClientID %>" + "_rcbTreaties").set_text("");
                        $find("<%= ucTreaties.ClientID %>" + "_rcbTreaties").set_value("");
                        $find("<%= ucTreaties.ClientID %>" + "_rcbTreaties").clearSelection();
                        $find("<%= ucTreaties.ClientID %>" + "_rcbTreaties").clearItems();
                        $find("<%= ucTreaties.ClientID %>" + "_rcbTreaties").disable();
                        document.getElementById("<%= ibSearchTreaty.ClientID %>").disabled = true;
                    }
                    else {
                        $find("<%= ucTreaties.ClientID %>" + "_rcbTreaties").enable();
                        document.getElementById("<%= ibSearchTreaty.ClientID %>").disabled = false;
                    }
                }

                function ibSearchTreaty_OnClientClick(sender, args) {
                    ucTreaty();
                    return false;
                }

                function rcbTreaty_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfTryID.ClientID %>").value = sender.get_value();
                }

                function rcbTreaty_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        document.getElementById("<%= hfTryID.ClientID %>").value = "";
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <div id="divControl" runat="server" style="width: 730px;">
            <table style="white-space: nowrap;">
                <tr>
                    <td>
                        <asp:ImageButton ID="ibSearchFeeCodes" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Fee Types" Width="18px" Height="18px" OnClientClick="return ibSearchFeeCodes_OnClientClick(this);" />
                    </td>
                    <td>
                        <asp:Label ID="lblFeeCode" runat="server" Text="Fee Code"></asp:Label>
                    </td>
                    <td colspan="5">
                        <telerik:RadComboBox ID="rcbFeeTypes" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" AppendDataBoundItems="true"
                            Width="150px" DropDownWidth="400px" EnableLoadOnDemand="true" AutoPostBack="false"
                            TabIndex="1" OnClientKeyPressing="rcbFeeTypes_OnClientKeyPressing" EmptyMessage=""
                            OnClientItemsRequesting="rcbFeeTypes_OnClientItemsRequesting" OnClientItemsRequested="rcbFeeTypes_OnClientItemsRequested">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 130px">
                                            <asp:Label ID="lblCode" runat="server" Text="Code"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 200px">
                                            <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width:130px">
                                        #= Text #
                                    </td>                    
                                    <td align="left" style="width:250px">
                                        #= Attributes.desc #
                                    </td>
                                </tr>
                            </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="~/wsAccount.asmx" Method="GetFeeTypes">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:ImageButton ID="ibSearchFromGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                        <uc:ucsearchgroup id="ucSearchFromGroup" runat="server" />
                    </td>
                    <td height="30px">
                        <asp:Label ID="lblGrpNum" runat="server" Text="From Group"></asp:Label>
                    </td>
                    <td width="160px" align="left">
                        <uc:ucGroupForGrid ID="ucFromGroupForGrid" runat="server" />
                    </td>
                    <td>
                        <asp:Label ID="lblFromGrpName" runat="server" Text="Group Name"></asp:Label>
                    </td>
                    <td colspan="3">
                        <telerik:RadTextBox ID="rtbFromGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:ImageButton ID="ibToSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                        <uc:ucsearchgroup id="ucToSearchGroup" runat="server" />
                    </td>
                    <td height="30px">
                        <asp:Label ID="lblToGroup" runat="server" Text="To Group"></asp:Label>
                    </td>
                    <td width="160px" align="left">
                        <uc:ucGroupForGrid ID="ucToGroupForGrid" runat="server" />
                    </td>
                    <td>
                        <asp:Label ID="lblToGrpName" runat="server" Text="Group Name"></asp:Label>
                    </td>
                    <td colspan="3">
                        <telerik:RadTextBox ID="rtbToGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td height="30px"></td>
                    <td>
                        <asp:Label ID="lblErndFromDate" runat="server" Text="Earned Date - From"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpErndFromDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diErndFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="4">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                    <td>
                        <asp:Label ID="lblErndToDate" runat="server" Text="Earned Date - To"></asp:Label>
                    </td>
                    <td colspan="3">
                        <telerik:RadDatePicker ID="rdpErndToDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diErndToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="5">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                </tr>
                <tr>
                    <td colspan="4"></td>
                    <td>
                        <asp:CompareValidator ID="cvErndDate" runat="server" Type="Date" ControlToValidate="rdpErndToDate"
                            ControlToCompare="rdpErndFromDate" ValidationGroup="valCashDistRep" Operator="GreaterThanEqual"
                            ErrorMessage="Please check the Earned<br/> Date Range" Font-Names="Segoe UI"
                            Display="Dynamic" Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                        </asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td height="30px"></td>
                    <td>
                        <asp:Label ID="lblRecFromDate" runat="server" Text="Received Date - From"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpRecFromDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diRecFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="6">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                    <td>
                        <asp:Label ID="lblRecToDate" runat="server" Text="Received Date - To"></asp:Label>
                    </td>
                    <td style="width: 125px;">
                        <telerik:RadDatePicker ID="rdpRecToDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diRecToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="7">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                </tr>
                <tr>
                    <td colspan="4"></td>
                    <td>
                        <asp:CompareValidator ID="cvRecDate" runat="server" Type="Date" ControlToValidate="rdpRecToDate"
                            ControlToCompare="rdpRecFromDate" ValidationGroup="valCashDistRep" Operator="GreaterThanEqual"
                            ErrorMessage="Please check the Received<br/> Date Range" Font-Names="Segoe UI"
                            Display="Dynamic" Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                        </asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td colspan="4">
                        <fieldset style="width: 480px;">
                            <table id="tblCashDistReport">
                                <tr>
                                    <td style="width: 10px;">
                                        <asp:CheckBox ID="cbWithTreaty" runat="server" Checked="true" TabIndex="8" OnClick="return cbWithTreaty_OnClientClick(this);" />
                                    </td>
                                    <td width="980px">
                                        <asp:Label ID="lblWithTreaty" runat="server" Text="With Treaty"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:ImageButton ID="ibSearchTreaty" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Treaty" Width="18px" Height="18px" OnClientClick="return ibSearchTreaty_OnClientClick(this);" />
                                    </td>
                                    <td style="height: 30px">
                                        <asp:Label ID="lblTreaty" runat="server" Text="For Treaty"></asp:Label>
                                    </td>
                                    <td width="360px">
                                        <uc:ucTreaties ID="ucTreaties" runat="server" TabInedex="9" />
                                    </td>
                                </tr>
                            </table>
                        </fieldset>
                    </td>
                </tr>
            </table>
            <table style="white-space: nowrap;">
                <tr>
                    <td style="width: 190px;"></td>
                    <td>
                        <telerik:RadButton ID="rbGenReport" Text="Generate Report" runat="server" TabIndex="10"
                            OnClientClicking="rbGenExcel_OnClientClicking" ValidationGroup="valCashDistRep"
                            AutoPostBack="false">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbGenExcel" Text="Generate Excel" runat="server" TabIndex="11"
                            OnClientClicking="rbGenExcel_OnClientClicking" ValidationGroup="valCashDistRep"
                            AutoPostBack="false">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfTryID" runat="server" Value="" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwFeeCodes" runat="server" AutoSize="True" Behaviors="Close, Move"
                Modal="True" Title="Fee Types" VisibleStatusbar="false" KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblFind" runat="server" width="100%" style="white-space: nowrap; table-layout: fixed;">
                        <tr>
                            <td style="width: 40px;"></td>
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
                            <td></td>
                        </tr>
                        <tr align="center">
                            <td colspan="6">
                                <telerik:RadButton ID="rbFndButton" Text="Find Fee Types" runat="server" OnClientClicking="rbFndButton_OnClientClicking"
                                    TabIndex="33">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="6">
                                <telerik:RadGrid ID="rgFeeCodes" runat="server" AllowFilteringByColumn="false" AllowPaging="false"
                                    AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                    Width="500px" AllowMultiRowSelection="false">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings ClientEvents-OnCommand="rgFeeCodes_OnCommand" ClientEvents-OnRowSelected="rgFeeCodes_OnRowSelected"
                                        ClientEvents-OnGridCreated="rgFeeCodes_OnGridCreated">
                                        <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                        TableLayout="Fixed" ClientDataKeyNames="fee_typ_id" Width="480px">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="fee_code" FilterControlAltText="Filter fee_code column"
                                                HeaderText="Code" SortExpression="fee_code" UniqueName="fee_code">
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
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>
