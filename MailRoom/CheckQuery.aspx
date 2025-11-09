<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CheckQuery.aspx.vb" Inherits="MailRoom_CheckQuery" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCheckQuery" runat="server">
    <telerik:RadScriptManager ID="rsmCheckQuery" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCheckQuery" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbCheckQuery" runat="server">
        <script language="javascript" type="text/javascript">

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function RadGrid_GridCreated(sender) {
                var browserWinHeight;

                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }
                browserWinHeight = (browserWinHeight - 400);

                var scrollArea = sender.GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.65;

                if (provdecidedHt < 50)
                    provdecidedHt = 50;

                if (scrollArea != null) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                    }
                }
            }

            // ---- Filter Function Start---- //
            function getFilterQuery(fieldName, FieldValue, filterFunction) {
                var FilterExpressionVal = "";
                var strExpression;
                switch (filterFunction) {
                    case "NoFilter":
                        FilterExpressionVal = "1 = 1";
                        break;
                    case "Contains":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} LIKE '%{1}%' ", fieldName, FieldValue);
                            break;
                        }
                    case "DoesNotContain":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} NOT LIKE '%{1}%' ", fieldName, FieldValue);
                            break;
                        }
                    case "StartsWith":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} LIKE '{1}%' ", fieldName, FieldValue);
                            break;
                        }
                    case "EndsWith":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} LIKE '%{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "EqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "NotEqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "GreaterThan":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} > '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "LessThan":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} < '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "GreaterThanOrEqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} >= '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "LessThanOrEqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} <= '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "Between":
                        if (FieldValue != "") {
                            strExpression = FieldValue.split(" ")
                            FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression[0], strExpression[1]);
                            break;
                        }
                    case "NotBetween":
                        if (FieldValue != "") {
                            strExpression = FieldValue.split(" ")
                            FilterExpressionVal = String.format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression[0], strExpression[1]);
                            break;
                        }
                    case "IsEmpty":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "NotIsEmpty":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "IsNull":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                            break;
                        }
                    case "NotIsNull":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                            break;
                        }
                }
                return FilterExpressionVal;
            }

            //Changed by Saranya. A on 30-Dec-2019 for Member ID changes
            function getFilterExpression(sender) {
                var FilterExpressionQuery = "";
                var l_filterExpression = "";

                var CheckRegGrid = $find("<%= rgCheckRegister.ClientID%>");
                var filterRow = $telerik.$(CheckRegGrid.get_element()).find(".rgFilterRow");
                var BankCode = $telerik.findElement(filterRow[0], "BankCode");
                var Chk_Number = $telerik.findElement(filterRow[0], "Chk_Number");
                var CheckDate = $telerik.findElement(filterRow[0], "CheckDate");
                var amount_chk = $telerik.findElement(filterRow[0], "amount_chk");
                var chk_status = $telerik.findElement(filterRow[0], "chk_status");
                var chk_void_date = $telerik.findElement(filterRow[0], "chk_void_date");
                var chk_bat_id = $telerik.findElement(filterRow[0], "chk_bat_id");
                var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                var member_id = $telerik.findElement(filterRow[0], "member_id");
                var chk_reg_type = $telerik.findElement(filterRow[0], "chk_reg_type");
                var memo = $telerik.findElement(filterRow[0], "memo");

                if (BankCode.value != "") {
                    FilterExpressionQuery = getFilterQuery("BankCode", BankCode.value, sender.get_masterTableView().getColumnByUniqueName("BankCode").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (Chk_Number.value != "") {
                    FilterExpressionQuery = getFilterQuery("Chk_Number", Chk_Number.value, sender.get_masterTableView().getColumnByUniqueName("Chk_Number").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (CheckDate.value != "") {
                    if (CheckDate.value.indexOf("%") >= 0) {
                        FilterExpressionQuery = " TO_CHAR(CheckDate,'MM-DD-YYYY') LIKE '" + CheckDate.value + "'";
                    }
                    else {
                        FilterExpressionQuery = getFilterQuery("CheckDate", new Date(CheckDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("CheckDate").get_filterFunction());
                    }
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (amount_chk.value != "") {
                    FilterExpressionQuery = getFilterQuery("amount_chk", amount_chk.value, sender.get_masterTableView().getColumnByUniqueName("amount_chk").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (chk_status.value != "") {
                    FilterExpressionQuery = getFilterQuery("chk_status", chk_status.value, sender.get_masterTableView().getColumnByUniqueName("chk_status").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (chk_void_date.value != "") {
                    if (chk_void_date.value.indexOf("%") >= 0) {
                        FilterExpressionQuery = " TO_CHAR(chk_void_date,'MM-DD-YYYY') LIKE '" + chk_void_date.value + "'";
                    }
                    else {
                        FilterExpressionQuery = getFilterQuery("chk_void_date", new Date(chk_void_date.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("chk_void_date").get_filterFunction());
                    }
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (chk_bat_id.value != "") {
                    FilterExpressionQuery = getFilterQuery("chk_bat_id", chk_bat_id.value, sender.get_masterTableView().getColumnByUniqueName("chk_bat_id").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (fid_ssn.value != "") {
                    FilterExpressionQuery = getFilterQuery("fid_ssn", fid_ssn.value, sender.get_masterTableView().getColumnByUniqueName("fid_ssn").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (member_id.value != "") {
                        FilterExpressionQuery = getFilterQuery("member_id", member_id.value, sender.get_masterTableView().getColumnByUniqueName("member_id").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                }
                if (chk_reg_type.value != "") {
                    FilterExpressionQuery = getFilterQuery("chk_reg_type", chk_reg_type.value, sender.get_masterTableView().getColumnByUniqueName("chk_reg_type").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (memo.value != "") {
                    FilterExpressionQuery = getFilterQuery("memo", memo.value, sender.get_masterTableView().getColumnByUniqueName("memo").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                return l_filterExpression;
            }
            // ---- Filter Function End---- //

            function rgCheckRegister_OnGridCreated(sender, args) {
                if (sender.get_id() == "rgCheckRegister") {
                    EmptyCheckregGrid();
                }

                if (sender.get_id() == "rgClaimsPaid") {
                    EmptyClaimPaidGrid()
                }
            }

            // ---- Check Register Grid Part Begin ----
            //Changed by Saranya. A on 30-Dec-2019 for Member ID changes
            function rbGetChecks_OnClientClicking(sender, args) {
                var CheckRegGrid = $find("<%= rgCheckRegister.ClientID%>");
                var filterRow = $telerik.$(CheckRegGrid.get_element()).find(".rgFilterRow");
                var BankCode = $telerik.findElement(filterRow[0], "BankCode");
                var Chk_Number = $telerik.findElement(filterRow[0], "Chk_Number");
                var CheckDate = $telerik.findElement(filterRow[0], "CheckDate");
                var amount_chk = $telerik.findElement(filterRow[0], "amount_chk");
                var chk_status = $telerik.findElement(filterRow[0], "chk_status");
                var chk_void_date = $telerik.findElement(filterRow[0], "chk_void_date");
                var chk_bat_id = $telerik.findElement(filterRow[0], "chk_bat_id");
                var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                var member_id = $telerik.findElement(filterRow[0], "member_id");
                var chk_reg_type = $telerik.findElement(filterRow[0], "chk_reg_type");
                var memo = $telerik.findElement(filterRow[0], "memo");

                if (BankCode.value == "" && Chk_Number.value == "" && CheckDate.value == "" && amount_chk.value == "" && chk_status.value == "" && chk_void_date.value == "" &&
                 chk_bat_id.value == "" && fid_ssn.value == "" && member_id.value == "" && chk_reg_type.value == "" && memo.value == "") {
                    alert("Please enter any one filter criteria.");
                    args.set_cancel(true);
                }
                else {
                    if (CheckDate.value.indexOf("%") < 0 && CheckDate.value.indexOf("-") < 0) {
                        if (CheckDate.value.length >= 6) {
                            CheckDate.value = CheckDate.value.substring(0, 2) + "-" + CheckDate.value.substring(2, 4) + "-" + CheckDate.value.substring(4);
                        }
                    }
                    if (chk_void_date.value.indexOf("%") < 0 && chk_void_date.value.indexOf("-") < 0) {
                        if (chk_void_date.value.length >= 6) {
                            chk_void_date.value = chk_void_date.value.substring(0, 2) + "-" + chk_void_date.value.substring(2, 4) + "-" + chk_void_date.value.substring(4);
                        }
                    }
                    BindCheckRegister();
                }
            }

            //Changed by Saranya. A on 30-Dec-2019 for Member ID changes
            function rbClearFilter_OnClientClicking(sender, args) {
                var CheckRegGrid = $find("<%= rgCheckRegister.ClientID%>");
                var filterChkRegRow = $telerik.$(CheckRegGrid.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterChkRegRow[0], "BankCode").value = "";
                $telerik.findElement(filterChkRegRow[0], "Chk_Number").value = "";
                $telerik.findElement(filterChkRegRow[0], "CheckDate").value = "";
                $telerik.findElement(filterChkRegRow[0], "amount_chk").value = "";
                $telerik.findElement(filterChkRegRow[0], "chk_status").value = "";
                $telerik.findElement(filterChkRegRow[0], "chk_void_date").value = "";
                $telerik.findElement(filterChkRegRow[0], "chk_bat_id").value = "";
                $telerik.findElement(filterChkRegRow[0], "fid_ssn").value = "";
                $telerik.findElement(filterChkRegRow[0], "member_id").value = "";
                $telerik.findElement(filterChkRegRow[0], "chk_reg_type").value = "";
                $telerik.findElement(filterChkRegRow[0], "memo").value = "";
                EmptyCheckregGrid();

                var ClaimsPaidGrid = $find("<%= rgClaimsPaid.ClientID%>");
                var filterClaimsPaidRow = $telerik.$(ClaimsPaidGrid.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterClaimsPaidRow[0], "claim_ref").value = "";
                $telerik.findElement(filterClaimsPaidRow[0], "claim_date").value = "";
                $telerik.findElement(filterClaimsPaidRow[0], "frm_typ_code").value = "";
                $telerik.findElement(filterClaimsPaidRow[0], "clm_sta_code").value = "";
                $telerik.findElement(filterClaimsPaidRow[0], "PatientSSN").value = "";
                $telerik.findElement(filterClaimsPaidRow[0], "PatientMemberID").value = "";
                $telerik.findElement(filterClaimsPaidRow[0], "PatientName").value = "";
                $telerik.findElement(filterClaimsPaidRow[0], "PatientFirstName").value = "";
                $telerik.findElement(filterClaimsPaidRow[0], "ProviderSSN").value = "";
                $telerik.findElement(filterClaimsPaidRow[0], "ProviderName").value = "";
                $telerik.findElement(filterClaimsPaidRow[0], "ProvierFirstName").value = "";
                $telerik.findElement(filterClaimsPaidRow[0], "paidamount").value = "";
                $find("<%= rntbTotal.ClientID%>").set_value("");
                EmptyClaimPaidGrid();
            }

            function rgCheckRegister_gridKeyDown(evt) {
                var CheckRegGrid = $find("<%= rgCheckRegister.ClientID%>");
                var filterRow = $telerik.$(CheckRegGrid.get_element()).find(".rgFilterRow");
                var CheckDate = $telerik.findElement(filterRow[0], "CheckDate");
                var chk_void_date = $telerik.findElement(filterRow[0], "chk_void_date");

                if (document.activeElement.id == CheckDate.id) {
                    if (CheckDate.value.indexOf("%") < 0 && CheckDate.value.indexOf("-") < 0) {
                        if (CheckDate.value.length >= 6) {
                            CheckDate.value = CheckDate.value.substring(0, 2) + "-" + CheckDate.value.substring(2, 4) + "-" + CheckDate.value.substring(4);
                        }
                    }
                }
                else if (document.activeElement.id == chk_void_date.id) {
                    if (chk_void_date.value.indexOf("%") < 0 && chk_void_date.value.indexOf("-") < 0) {
                        if (chk_void_date.value.length >= 6) {
                            chk_void_date.value = chk_void_date.value.substring(0, 2) + "-" + chk_void_date.value.substring(2, 4) + "-" + chk_void_date.value.substring(4);
                        }
                    }
                }

                if (evt.keyCode == 119) {
                    rbGetChecks.click();
                }
            }

            //Changed by Saranya. A on 30-Dec-2019 for Member ID changes
            function rgCheckRegister_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    var CheckRegGrid = $find("<%= rgCheckRegister.ClientID%>");
                    var filterRow = $telerik.$(CheckRegGrid.get_element()).find(".rgFilterRow");
                    var BankCode = $telerik.findElement(filterRow[0], "BankCode");
                    var Chk_Number = $telerik.findElement(filterRow[0], "Chk_Number");
                    var CheckDate = $telerik.findElement(filterRow[0], "CheckDate");
                    var amount_chk = $telerik.findElement(filterRow[0], "amount_chk");
                    var chk_status = $telerik.findElement(filterRow[0], "chk_status");
                    var chk_void_date = $telerik.findElement(filterRow[0], "chk_void_date");
                    var chk_bat_id = $telerik.findElement(filterRow[0], "chk_bat_id");
                    var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                    var member_id = $telerik.findElement(filterRow[0], "member_id");
                    var chk_reg_type = $telerik.findElement(filterRow[0], "chk_reg_type");
                    var memo = $telerik.findElement(filterRow[0], "memo");

                    if (BankCode.value == "" && Chk_Number.value == "" && CheckDate.value == "" && amount_chk.value == "" && chk_status.value == "" && chk_void_date.value == "" &&
                     chk_bat_id.value == "" && fid_ssn.value == "" && member_id.value == "" && chk_reg_type.value == "" && memo.value == "") {
                        args.set_cancel(true);
                    }
                    else {
                        if (CheckDate.value.indexOf("%") < 0 && CheckDate.value.indexOf("-") < 0) {
                            if (CheckDate.value.length >= 6) {
                                CheckDate.value = CheckDate.value.substring(0, 2) + "-" + CheckDate.value.substring(2, 4) + "-" + CheckDate.value.substring(4);
                            }
                        }
                        if (chk_void_date.value.indexOf("%") < 0 && chk_void_date.value.indexOf("-") < 0) {
                            if (chk_void_date.value.length >= 6) {
                                chk_void_date.value = chk_void_date.value.substring(0, 2) + "-" + chk_void_date.value.substring(2, 4) + "-" + chk_void_date.value.substring(4);
                            }
                        }
                        BindCheckRegister();
                    }
                }
            }

            function BindCheckRegister() {
                var masterTableView = $find("<%= rgCheckRegister.ClientID %>").get_masterTableView();
                masterTableView.clearSelectedItems();
                var filterExpressionsAsSQL = getFilterExpression($find("<%= rgCheckRegister.ClientID %>"));

                $find("<%= ralpCheckQuery.ClientID %>").show("<%= tblCheckQuery.ClientID %>");
                wsMailRoom.GetCheckreg(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), filterExpressionsAsSQL, GetCheckregSuccess, GetCheckregFailure);
            }

            function GetCheckregSuccess(CheckRegList) {
                var masterTableView = $find("<%= rgCheckRegister.ClientID %>").get_masterTableView();

                if (CheckRegList.length > 0) {
                    if (CheckRegList[0].ErrMsg == "SUCCESS") {
                        masterTableView.set_virtualItemCount(CheckRegList[0].RowCount);
                        masterTableView.set_dataSource(CheckRegList);
                        masterTableView.dataBind();
                        RadGrid_GridCreated($find("<%= rgCheckRegister.ClientID %>"));
                        masterTableView.get_dataItems()[0].set_selected(true);
                    }
                    else {
                        alert(CheckRegList[0].ErrMsg);
                    }
                }
                else {
                    EmptyCheckregGrid();
                }
                $find("<%= ralpCheckQuery.ClientID %>").hide("<%= tblCheckQuery.ClientID %>");
            }

            function GetCheckregFailure(CheckRegList) {
                $find("<%= ralpCheckQuery.ClientID %>").hide("<%= tblCheckQuery.ClientID %>");
                alert(result.get_message());
            }

            function EmptyCheckregGrid() {
                var rgCheckRegister = $find("<%= rgCheckRegister.ClientID %>");
                rgCheckRegister.get_masterTableView().clearSelectedItems();
                rgCheckRegister.get_masterTableView().set_virtualItemCount(0);
                rgCheckRegister.get_masterTableView().set_dataSource(new Array());
                rgCheckRegister.get_masterTableView().dataBind();
                RadGrid_GridCreated(rgCheckRegister);
            }

            // ---- Check Register Grid Part End ----

            // ---- Claims Paid Grid Part Begin ----
            function rbGetClaims_OnClientClicking(sender, args) {
                if ($find("<%= rgCheckRegister.ClientID %>").get_selectedItems().length == 0) {
                    alert("Please select Check");
                    args.set_cancel(true);
                }
                else {
                    BindClaimPaidDetails();
                }
            }

            function BindClaimPaidDetails() {
                var filterExpressionsAsSQL = "";
                var filterExpressions = "";
                var ClaimsPaidGrid = $find("<%= rgClaimsPaid.ClientID%>");
                ClaimsPaidGrid.get_masterTableView().clearSelectedItems();
                filterExpressions = ClaimsPaidGrid.get_masterTableView().get_filterExpressions();
                filterExpressionsAsSQL = filterExpressions.toString();

                $find("<%= ralpCheckQuery.ClientID %>").show("<%= tblCheckQuery.ClientID %>");
                wsMailRoom.GetClaimPaid($find("<%= rgCheckRegister.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ChkRegID"), ClaimsPaidGrid.get_masterTableView().get_sortExpressions().toString(), filterExpressionsAsSQL, filterExpressions.toList(), GetClaimPaidSuccess, GetClaimPaidFailure);
            }

            function GetClaimPaidSuccess(ClaimPaidList) {
                var ClaimsPaidMasterTable = $find("<%= rgClaimsPaid.ClientID %>").get_masterTableView();

                if (ClaimPaidList.length > 0) {
                    if (ClaimPaidList[0].ErrMsg == "SUCCESS") {
                        ClaimsPaidMasterTable.set_virtualItemCount(ClaimPaidList[0].RowCount);
                        ClaimsPaidMasterTable.set_dataSource(ClaimPaidList);
                        ClaimsPaidMasterTable.dataBind();
                        $find("<%= rntbTotal.ClientID%>").set_value(ClaimPaidList[0].TolalAmount);
                        RadGrid_GridCreated($find("<%= rgClaimsPaid.ClientID %>"));
                        ClaimsPaidMasterTable.get_dataItems()[0].set_selected(true);
                    }
                    else {
                        alert(ClaimPaidList[0].ErrMsg);
                        $find("<%= rntbTotal.ClientID%>").set_value("");
                    }
                }
                else {
                    EmptyClaimPaidGrid();
                    $find("<%= rntbTotal.ClientID%>").set_value("");
                }
                $find("<%= ralpCheckQuery.ClientID %>").hide("<%= tblCheckQuery.ClientID %>");
            }

            function GetClaimPaidFailure(CheckRegList) {
                $find("<%= ralpCheckQuery.ClientID %>").hide("<%= tblCheckQuery.ClientID %>");
                alert(result.get_message());
            }

            function EmptyClaimPaidGrid() {
                var rgClaimsPaid = $find("<%= rgClaimsPaid.ClientID %>");
                rgClaimsPaid.get_masterTableView().clearSelectedItems();
                rgClaimsPaid.get_masterTableView().set_virtualItemCount(0);
                rgClaimsPaid.get_masterTableView().set_dataSource(new Array());
                rgClaimsPaid.get_masterTableView().dataBind();
                RadGrid_GridCreated(rgClaimsPaid);
            }

            function rgClaimsPaid_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                    if ($find("<%= rgCheckRegister.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        BindClaimPaidDetails();
                        args.set_cancel(true);
                    }
                }
            }

            //Changed by Saranya. A on 30-Dec-2019 for Member ID changes
            function lnkClearFilter_OnClientClick(sender) {
                if ($find("<%= rgCheckRegister.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                    var ClaimsPaidGrid = $find("<%= rgClaimsPaid.ClientID%>");
                    var filterClaimsPaidRow = $telerik.$(ClaimsPaidGrid.get_element()).find(".rgFilterRow");
                    ClaimsPaidGrid.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterClaimsPaidRow[0], "claim_ref").value = "";
                    $telerik.findElement(filterClaimsPaidRow[0], "claim_date").value = "";
                    $telerik.findElement(filterClaimsPaidRow[0], "frm_typ_code").value = "";
                    $telerik.findElement(filterClaimsPaidRow[0], "clm_sta_code").value = "";
                    $telerik.findElement(filterClaimsPaidRow[0], "PatientSSN").value = "";
                    $telerik.findElement(filterClaimsPaidRow[0], "PatientMemberID").value = "";
                    $telerik.findElement(filterClaimsPaidRow[0], "PatientName").value = "";
                    $telerik.findElement(filterClaimsPaidRow[0], "PatientFirstName").value = "";
                    $telerik.findElement(filterClaimsPaidRow[0], "ProviderSSN").value = "";
                    $telerik.findElement(filterClaimsPaidRow[0], "ProviderName").value = "";
                    $telerik.findElement(filterClaimsPaidRow[0], "ProvierFirstName").value = "";
                    $telerik.findElement(filterClaimsPaidRow[0], "paidamount").value = "";
                    $find("<%= rntbTotal.ClientID%>").set_value("");
                    BindClaimPaidDetails();
                }
                return false;
            }
            // ---- Claims Paid Grid Part End ----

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

            function EnterKeyRestriction(sender, args) {
                if ((args.get_keyCode() == 13) || (args.get_keyCode() == 10)) {
                    args.set_cancel(true);
                }
            }

            // Added by Vignesh Babu.S.S on 10-13-2016 To Generate the Report File
            // Changed By Ramsekar.K on 03-15-2016 - RDF To Telerik Report
            function rbPrint_OnClientClicking(sender, args) {
                if ($find("rgCheckRegister").get_masterTableView().get_dataItems().length == 0) {
                    alert("Please Get Checks to Print the Report");
                    args.set_cancel(true);
                }
                else {
                    var l_where = getFilterExpression($find("<%= rgCheckRegister.ClientID %>"));
                    if (l_where != "") {
                        $find('<%= ralpCheckQuery.ClientID %>').show('<%= tblCheckQuery.ClientID %>');
                        PageMethods.GetFileName(l_where, GetFileNameSuccess, GetFileNameFailure);
                    }
                }
            }

            function GetFileNameSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfFileName.ClientID %>").value = result.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(result.split("|")[1]);
                }
                $find('<%= ralpCheckQuery.ClientID %>').hide('<%= tblCheckQuery.ClientID %>');
            }

            function GetFileNameFailure(result) {
                $find('<%= ralpCheckQuery.ClientID %>').hide('<%= tblCheckQuery.ClientID %>');
                alert(result.get_message());
            }
         
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblCheckQuery" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <telerik:RadButton ID="rbGetChecks" runat="server" Text="Get Checks (F8)" AutoPostBack="false"
                                    OnClientClicking="rbGetChecks_OnClientClicking" TabIndex="1" Width="120px">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbClearFilter" runat="server" Text="Clear Filter" OnClientClicking="rbClearFilter_OnClientClicking"
                                    AutoPostBack="false" Width="120px" TabIndex="2">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <telerik:RadGrid ID="rgCheckRegister" runat="server" AllowFilteringByColumn="true"
                        AllowSorting="true" onkeydown="rgCheckRegister_gridKeyDown(event);" Width="100%"
                        AllowPaging="true" PageSize="100" PagerStyle-AlwaysVisible="true">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgCheckRegister_OnGridCreated" OnCommand="rgCheckRegister_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="ChkRegID" ClientDataKeyNames="ChkRegID,Chk_Number,chk_bat_id"
                            AllowMultiColumnSorting="true">
                            <Columns>
                                <telerik:GridBoundColumn DataField="ChkRegID" FilterControlAltText="Filter ChkRegID column"
                                    Visible="false" HeaderText="chk_reg_id" ReadOnly="True" SortExpression="ChkRegID"
                                    UniqueName="chk_reg_id">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="BankCode" FilterControlAltText="Filter BankCode column"
                                    HeaderText="Bank Code" SortExpression="BankCode" UniqueName="BankCode" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Chk_Number" FilterControlAltText="Filter Chk_Number column"
                                    HeaderText="Check Number" SortExpression="Chk_Number" UniqueName="Chk_Number"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="160px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CheckDate" HeaderText="Check Date" CurrentFilterFunction="EqualTo"
                                    DataType="System.DateTime" SortExpression="CheckDate" UniqueName="CheckDate"
                                    FilterControlWidth="80%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="amount_chk" DataType="System.Decimal" FilterControlAltText="Filter amount_chk column"
                                    DataFormatString="{0:n2}" HeaderText="Check Amount" SortExpression="amount_chk"
                                    UniqueName="amount_chk" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="amount_dep" DataType="System.Decimal" FilterControlAltText="Filter amount_dep column"
                                    DataFormatString="{0:n2}" HeaderText="Deposit Amount" SortExpression="amount_dep"
                                    UniqueName="amount_dep" AllowFiltering="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="chk_status" FilterControlAltText="Filter chk_status column"
                                    HeaderText="Status" SortExpression="chk_status" UniqueName="chk_status" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="chk_void_date" HeaderText="Void Date" CurrentFilterFunction="EqualTo"
                                    DataType="System.DateTime" SortExpression="chk_void_date" UniqueName="chk_void_date"
                                    FilterControlWidth="80%">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ReconStatus" DataType="System.String" FilterControlAltText="Filter ReconStatus column"
                                    HeaderText="Reconciliation Status" SortExpression="ReconStatus" UniqueName="ReconStatus"
                                    AllowFiltering="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="230px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="230px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="chk_bat_id" FilterControlAltText="Filter chk_bat_id column"
                                    HeaderText="Batch Id" SortExpression="chk_bat_id" UniqueName="chk_bat_id" FilterControlWidth="70%"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="AccNum" FilterControlAltText="Filter AccNum column"
                                    HeaderText="Account Number" SortExpression="AccNum" UniqueName="AccNum" AllowFiltering="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                    HeaderText="Bank Name" SortExpression="Description" UniqueName="Description"
                                    AllowFiltering="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="260px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="260px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="fid_ssn" DataType="System.string" FilterControlAltText="Filter fid_ssn column"
                                    HeaderText="SSN/TIN" SortExpression="fid_ssn" UniqueName="fid_ssn" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="member_id" DataType="System.string" FilterControlAltText="Filter member_id column"
                                        HeaderText="Member ID" SortExpression="member_id" UniqueName="member_id" FilterControlWidth="70%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="RecipientName" FilterControlAltText="Filter RecipientName column"
                                    HeaderText="Recipient Name" SortExpression="RecipientName" UniqueName="RecipientName"
                                    AllowFiltering="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="260px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="260px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="chk_reg_type" FilterControlAltText="Filter chk_reg_type column"
                                    HeaderText="Register Type" SortExpression="chk_reg_type" UniqueName="chk_reg_type"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="memo" FilterControlAltText="Filter memo column"
                                    HeaderText="Memo" SortExpression="memo" UniqueName="memo" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td align="right">
                    <telerik:RadButton ID="rbGetClaims" runat="server" Text="Get Claims" AutoPostBack="false"
                        TabIndex="4" OnClientClicking="rbGetClaims_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgClaimsPaid" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowFilteringByColumn="true" Width="100%" AllowSorting="true">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgCheckRegister_OnGridCreated" OnCommand="rgClaimsPaid_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="clm_hdr_id,paidamount"
                            ClientDataKeyNames="clm_hdr_id" AllowMultiColumnSorting="true">
                            <CommandItemTemplate>
                                <table id="tblCmdItem" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td align="left">
                                            <asp:Label ID="lblHdrClaimPaid" runat="server" Text="Claims Paid"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="clm_hdr_id" FilterControlAltText="Filter clm_hdr_id column"
                                    Visible="false" HeaderText="clm_hdr_id" ReadOnly="True" SortExpression="clm_hdr_id"
                                    UniqueName="clm_hdr_id">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="claim_ref" FilterControlAltText="Filter claim_ref column"
                                    HeaderText="Claim Ref" SortExpression="claim_ref" UniqueName="claim_ref" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="paidamount" FilterControlAltText="Filter paidamount column"
                                    DataType="System.Decimal" DataFormatString="{0:n2}" HeaderText="Paid Amount"
                                    SortExpression="paidamount" UniqueName="paidamount" FilterControlWidth="70%"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="claim_date" HeaderText="Claim Date" ReadOnly="true"
                                    FilterControlWidth="80%" DataType="System.DateTime" PickerType="None" SortExpression="claim_date"
                                    FilterDateFormat="MM-dd-yyyy" UniqueName="claim_date" CurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="PatientSSN" FilterControlAltText="Filter PatientSSN column"
                                    HeaderText="Patient SSN" SortExpression="PatientSSN" UniqueName="PatientSSN"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PatientMemberID" FilterControlAltText="Filter PatientMemberID column"
                                        HeaderText="Patient Member ID" SortExpression="PatientMemberID" UniqueName="PatientMemberID"
                                        FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PatientName" FilterControlAltText="Filter PatientName column"
                                    HeaderText="Patient Name" SortExpression="PatientName" UniqueName="PatientName"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="230px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="230px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PatientFirstName" FilterControlAltText="Filter PatientFirstName column"
                                    HeaderText="First Name" SortExpression="PatientFirstName" UniqueName="PatientFirstName"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ProviderSSN" FilterControlAltText="Filter ProviderSSN column"
                                    HeaderText="SSN" SortExpression="ProviderSSN" UniqueName="ProviderSSN" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ProviderName" FilterControlAltText="Filter ProviderName column"
                                    HeaderText="Name" SortExpression="ProviderName" UniqueName="ProviderName" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="270px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="270px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ProvierFirstName" DataType="System.String" FilterControlAltText="Filter ProvierFirstName column"
                                    HeaderText="First Name" SortExpression="ProvierFirstName" UniqueName="ProvierFirstName"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="frm_typ_code" FilterControlAltText="Filter frm_typ_code column"
                                    HeaderText="Form Type" SortExpression="frm_typ_code" UniqueName="frm_typ_code"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="clm_sta_code" FilterControlAltText="Filter clm_sta_code column"
                                    HeaderText="Status" SortExpression="clm_sta_code" UniqueName="clm_sta_code" FilterControlWidth="70%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="100%">
                        <tr>
                            <td align="right" style="width: 10%">
                                <asp:Label ID="lblhdrTotal" runat="server" Text="Total"></asp:Label>
                            </td>
                            <td align="left" style="width: 90%;">
                                <telerik:RadNumericTextBox ID="rntbTotal" runat="server" Type="Number" NumberFormat-DecimalDigits="2"
                                    Width="120px" EnabledStyle-HorizontalAlign="Right" ReadOnly="true" ClientEvents-OnKeyPress="EnterKeyRestriction"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadNumericTextBox>
                            </td>
                            <td align="right" style="width: 95%">
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print Report" AutoPostBack="false"
                                    TabIndex="5" OnClientClicking="rbPrint_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfFileName" runat="server" />
    </div>
    </form>
</body>
</html>
