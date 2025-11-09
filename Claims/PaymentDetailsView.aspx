<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PaymentDetailsView.aspx.vb"
    Inherits="Claims_PaymentDetailsView" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Network Payment Details</title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPaymentDetailsView" runat="server">
        <telerik:RadScriptManager ID="rsmPaymentDetailsView" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPaymentDetailsView" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbPaymentDetailsView" runat="server">
            <script type="text/javascript">
                var filterExpressionsAsSQL = "";
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                  EmptyrgPaymentDetailsView();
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

               
                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_Value(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function gridKeyDown(evt) {
                    if (evt.keyCode == 119) {
                        evt.preventDefault();
                        document.activeElement.blur();
                        setTimeout(function () { rbRefresh.click(); }, 50);
                        return false;
                    }
                }
                function rgPaymentDetailsView_OnGridCreated(sender, args) {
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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (browserWinHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (browserWinHeight - 190) + "px";
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgPaymentDetailsView_OnGridCreated($find("<%= rgPaymentDetailsView.ClientID %>"), '');
              }
                function rgPaymentDetailsView_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page")
                        BindrgPaymentDetailsView();
                    return false;
                  }
                  //Added by Freeda.S.N(05-Oct-2016)
                function rbView_OnClientClicking(sender, args) {
                      var trdxparam;
                      $find("<%= ralpPaymentDetailsView.ClientID %>").show("<%= tblPaymentDetailsView.ClientID %>");
                      var param = "+P_Headcount_hdr_id=" + $find("<%=rgPaymentDetailsView.clientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("headcount_hdr_id");
                      trdxparam = "+P_HEADCOUNT_HDR_ID=" + $find("<%=rgPaymentDetailsView.clientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("headcount_hdr_id")+"+P_MASK_SSN=N";

                      if ($find("<%=rgPaymentDetailsView.clientID %>").get_selectedItems()[0].getDataKeyValue("grp_id") != "") {
                          param += "+P_GRP_ID=" + $find("<%=rgPaymentDetailsView.clientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                          trdxparam += "+P_GRP_ID=" + $find("<%=rgPaymentDetailsView.clientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                }

                      if ($find("<%=rgPaymentDetailsView.clientID %>").get_selectedItems()[0].getDataKeyValue("network_pty_id") != "") {
                          param += "+P_NET_PTY_ID=" + $find("<%=rgPaymentDetailsView.clientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("network_pty_id");
                          trdxparam += "+P_NET_PTY_ID=" + $find("<%=rgPaymentDetailsView.clientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("network_pty_id");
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
                                    PageMethods.RunPaymentDetailsViewReport(trdxparam, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                     wsBackStage.GetReportFileName("net_pym_claim_detail", "PDF", param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }

                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                             wsBackStage.GetReportFileName("net_pym_claim_detail", "PDF", param, RunReportSuccess, RunReportFailure);
                        }
                        else {
                           PageMethods.RunPaymentDetailsViewReport(trdxparam, RunReportSuccess, RunReportFailure);
                        }
                       }
            }

            function RunReportSuccess(returnMsg) {
                if (returnMsg.split("|")[0] == "SUCCESS") {
                    $find("<%= ralpPaymentDetailsView.ClientID %>").hide("<%= tblPaymentDetailsView.ClientID %>");
                    document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                    $find("<%= rbFile.ClientID  %>").click();
                }
                else {
                    alert(returnMsg.split("|")[0]);
                    $find('<%= ralpPaymentDetailsView.ClientID %>').hide('<%= tblPaymentDetailsView.ClientID %>');
                    return false;
                }
            }

            function RunReportFailure(returnMsg) {
                $find('<%= ralpPaymentDetailsView.ClientID %>').hide('<%= tblPaymentDetailsView.ClientID %>');
                alert(returnMsg.get_message());
            }

            function BindrgPaymentDetailsView() {
                $find("<%=ralpPaymentDetailsView.ClientID %>").show("<%=tblPaymentDetailsView.ClientID %>");
                var rgPaymentDetailsView = $find("<%=rgPaymentDetailsView.ClientID %>").get_masterTableView();
                filterExpressionsAsSQL = getFilterExpression();
                PageMethods.GetPaymentDetailsView(rgPaymentDetailsView.get_currentPageIndex(), rgPaymentDetailsView.get_pageSize(), rgPaymentDetailsView.get_sortExpressions().toString(), filterExpressionsAsSQL, getPaymentDetailsViewSuccess, getPaymentDetailsViewFailure);
                return false;
            }

            function getFilterExpression() {
                var FilterExpressionQuery = "";
                var l_filterExpression = "";
                var rgPaymentDetailsView = $find("<%= rgPaymentDetailsView.ClientID %>");
                var filterRow = $telerik.$(rgPaymentDetailsView.get_element()).find(".rgFilterRow");

                var headcount_period_from = $telerik.findElement(filterRow[0], "headcount_period_from");
                var headcount_period_to = $telerik.findElement(filterRow[0], "headcount_period_to");
                var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                var pln_fnd_typ_code = $telerik.findElement(filterRow[0], "pln_fnd_typ_code");
                var net_pty_num = $telerik.findElement(filterRow[0], "net_pty_num");
                var rcbIpaFlag = $telerik.findControl(filterRow[0], "rcbIpaFlag");
                var claim_ref = $telerik.findElement(filterRow[0], "claim_ref");
                var total_headcount = $telerik.findElement(filterRow[0], "total_headcount");
                var payment_amount = $telerik.findElement(filterRow[0], "payment_amount");
                var pro_fid_ssn = $telerik.findElement(filterRow[0], "pro_fid_ssn");
                var ins_fid_ssn = $telerik.findElement(filterRow[0], "ins_fid_ssn");
                var rcbIncDep = $telerik.findControl(filterRow[0], "rcbIncDep");
                var net_sta_code = $telerik.findElement(filterRow[0], "net_sta_code");
                var email_pdf = $telerik.findElement(filterRow[0], "email_pdf");
                var email_pdf_sent_on = $telerik.findElement(filterRow[0], "email_pdf_sent_on");
                var email_xls = $telerik.findElement(filterRow[0], "email_xls");
                var email_xls_sent_on = $telerik.findElement(filterRow[0], "email_xls_sent_on");
                var grp_name = $telerik.findElement(filterRow[0], "grp_name");
                var pro_pty_name = $telerik.findElement(filterRow[0], "pro_pty_name");
                var ins_pty_name = $telerik.findElement(filterRow[0], "ins_pty_name");
                var net_pty_name = $telerik.findElement(filterRow[0], "net_pty_name");
                var member_id = $telerik.findElement(filterRow[0], "member_id");
                if (rcbIpaFlag.get_value() != "All") {
                    var IpaFlag = "";
                    if (rcbIpaFlag.get_value() == "Y") {
                        IpaFlag = "Y";
                    }
                    else {
                        IpaFlag = "N";
                    }
                    l_filterExpression = l_filterExpression + " AND ipa_flag = '" + IpaFlag + "'";
                }

                if (rcbIncDep.get_value() != "All") {
                    var IncDep = "";
                    if (rcbIncDep.get_value() == "Y") {
                        IncDep = "Y";
                    }
                    else {
                        IncDep = "N";
                    }
                    l_filterExpression = l_filterExpression + " AND headcount_include_dependent = '" + IncDep + "'";
                }

                if (headcount_period_from.value != "") {
                    FilterExpressionQuery = getFilterQuery("headcount_period_from", new Date(headcount_period_from.value.trim()).format("dd-MMM-yyyy"), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("headcount_period_from").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }

                if (headcount_period_to.value != "") {
                    FilterExpressionQuery = getFilterQuery("headcount_period_to", new Date(headcount_period_to.value.trim()).format("dd-MMM-yyyy"), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("headcount_period_to").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (grp_num.value != "") {
                    FilterExpressionQuery = getFilterQuery("grp_num", grp_num.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("grp_num").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (pln_fnd_typ_code.value != "") {
                    FilterExpressionQuery = getFilterQuery("pln_fnd_typ_code", pln_fnd_typ_code.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("pln_fnd_typ_code").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                
                if (net_pty_num.value != "") {
                    FilterExpressionQuery = getFilterQuery("net_pty_num", net_pty_num.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("net_pty_num").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (claim_ref.value != "") {
                    FilterExpressionQuery = getFilterQuery("claim_ref", claim_ref.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("claim_ref").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (total_headcount.value != "") {
                    FilterExpressionQuery = getFilterQuery("total_headcount", total_headcount.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("total_headcount").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (payment_amount.value != "") {
                    FilterExpressionQuery = getFilterQuery("payment_amount", payment_amount.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("payment_amount").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (pro_fid_ssn.value != "") {
                    FilterExpressionQuery = getFilterQuery("pro_fid_ssn", pro_fid_ssn.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("pro_fid_ssn").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (ins_fid_ssn.value != "") {
                    FilterExpressionQuery = getFilterQuery("ins_fid_ssn", ins_fid_ssn.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("ins_fid_ssn").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
               
                if (net_sta_code.value != "") {
                    FilterExpressionQuery = getFilterQuery("net_sta_code", net_sta_code.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("net_sta_code").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (email_pdf.value != "") {
                    FilterExpressionQuery = getFilterQuery("email_pdf", email_pdf.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("email_pdf").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (email_pdf_sent_on.value != "") {
                    FilterExpressionQuery = getFilterQuery("email_pdf_sent_on", email_pdf_sent_on.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("email_pdf_sent_on").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (email_xls.value != "") {
                    FilterExpressionQuery = getFilterQuery("email_xls", email_xls.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("email_xls").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (email_xls_sent_on.value != "") {
                    FilterExpressionQuery = getFilterQuery("email_xls_sent_on", email_xls_sent_on.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("email_xls_sent_on").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (grp_name.value != "") {
                    FilterExpressionQuery = getFilterQuery("grp_name", grp_name.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("grp_name").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (pro_pty_name.value != "") {
                    FilterExpressionQuery = getFilterQuery("pro_pty_name", pro_pty_name.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("pro_pty_name").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (ins_pty_name.value != "") {
                    FilterExpressionQuery = getFilterQuery("ins_pty_name", ins_pty_name.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("ins_pty_name").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (net_pty_name.value != "") {
                    FilterExpressionQuery = getFilterQuery("net_pty_name", net_pty_name.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("net_pty_name").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
                if (member_id.value != "") {
                    FilterExpressionQuery = getFilterQuery("member_id", member_id.value.trim(), rgPaymentDetailsView.get_masterTableView().getColumnByUniqueName("member_id").get_filterFunction());
                    if (FilterExpressionQuery != "") {
                        l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                }
            return l_filterExpression;
           }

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

        //success event
            function getPaymentDetailsViewSuccess(result) {
                var rgPaymentDetailsView = $find("<%= rgPaymentDetailsView.ClientID%>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgPaymentDetailsView.set_dataSource(result);
                        rgPaymentDetailsView.set_virtualItemCount(result[0].RowCount);
                        rgPaymentDetailsView.clearSelectedItems();
                        rgPaymentDetailsView.dataBind();
                        rgPaymentDetailsView_OnGridCreated($find("<%= rgPaymentDetailsView.ClientID%>"), '');
                        $find("<%=ralpPaymentDetailsView.ClientID %>").hide("<%=tblPaymentDetailsView.ClientID %>");
                        if (rgPaymentDetailsView.get_selectedItems().length == 0) {
                            rgPaymentDetailsView.selectItem(rgPaymentDetailsView.get_dataItems()[0].get_element());
                        }
                        return false;
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                }
                else {
                    EmptyrgPaymentDetailsView();

                }
                $find("<%=ralpPaymentDetailsView.ClientID %>").hide("<%=tblPaymentDetailsView.ClientID %>");
             return false;
            }

            //failure event
            function getPaymentDetailsViewFailure(result){
                $find('<%= ralpPaymentDetailsView.ClientID %>').hide('<%= tblPaymentDetailsView.ClientID %>');
                alert(result.get_message());
            }


            //empty Grid
            function EmptyrgPaymentDetailsView() {
                var rgPaymentDetailsView = $find("<%= rgPaymentDetailsView.ClientID %>").get_masterTableView();
                rgPaymentDetailsView.clearSelectedItems();
                rgPaymentDetailsView.set_virtualItemCount(0);
                rgPaymentDetailsView.set_dataSource(new Array());
                rgPaymentDetailsView.dataBind();
                rgPaymentDetailsView_OnGridCreated($find("<%= rgPaymentDetailsView.ClientID %>"), '');
                return false;
            }

            function rbRefresh_OnClientClicked(sender, args) {
                var rgPaymentDetailsView = $find("<%=rgPaymentDetailsView.ClientID %>");
                var filterRow = $telerik.$(rgPaymentDetailsView.get_element()).find(".rgFilterRow");

                var headcount_period_from = $telerik.findElement(filterRow[0], "headcount_period_from");
                var headcount_period_to = $telerik.findElement(filterRow[0], "headcount_period_to");
                var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                var pln_fnd_typ_code = $telerik.findElement(filterRow[0], "pln_fnd_typ_code");
                var net_pty_num = $telerik.findElement(filterRow[0], "net_pty_num");
                var rcbIpaFlag = $telerik.findControl(filterRow[0], "rcbIpaFlag");
                var claim_ref = $telerik.findElement(filterRow[0], "claim_ref");
                var total_headcount = $telerik.findElement(filterRow[0], "total_headcount");
                var payment_amount = $telerik.findElement(filterRow[0], "payment_amount");
                var pro_fid_ssn = $telerik.findElement(filterRow[0], "pro_fid_ssn");
                var ins_fid_ssn = $telerik.findElement(filterRow[0], "ins_fid_ssn");
                var rcbIncDep = $telerik.findControl(filterRow[0], "rcbIncDep");
                var net_sta_code = $telerik.findElement(filterRow[0], "net_sta_code");
                var email_pdf = $telerik.findElement(filterRow[0], "email_pdf");
                var email_pdf_sent_on = $telerik.findElement(filterRow[0], "email_pdf_sent_on");
                var email_xls = $telerik.findElement(filterRow[0], "email_xls");
                var email_xls_sent_on = $telerik.findElement(filterRow[0], "email_xls_sent_on");
                var grp_name = $telerik.findElement(filterRow[0], "grp_name");
                var pro_pty_name = $telerik.findElement(filterRow[0], "pro_pty_name");
                var ins_pty_name = $telerik.findElement(filterRow[0], "ins_pty_name");
                var net_pty_name = $telerik.findElement(filterRow[0], "net_pty_name");
                var member_id = $telerik.findElement(filterRow[0], "member_id");

                //-- Ensure that some criteria was entered
                if (headcount_period_from.value == "" && headcount_period_to.value == "" && grp_num.value == "" && pln_fnd_typ_code.value == "" && net_pty_num.value == "" && rcbIpaFlag.get_value() == "All" && claim_ref.value == "" && total_headcount.value == "" && payment_amount.value == "" && pro_fid_ssn.value == "" && ins_fid_ssn.value == "" && rcbIncDep.get_value() == "All" && net_sta_code.value == "" && email_pdf.value == "" && email_pdf_sent_on.value == "" && email_xls.value == "" && email_xls_sent_on.value == "" && grp_name.value == "" && pro_pty_name.value == "" && ins_pty_name.value == "" && net_pty_name.value == "" && member_id.value == "") {
                    alert("Please enter some criteria");
                }
                else {
                    BindrgPaymentDetailsView();
                }
                return false;
            }

            function rgPaymentDetailsView_OnRowDataBound(sender, args) {

                var cbIpaFlag = args.get_item().findElement("cbIpaFlag");
                var cbIncldep = args.get_item().findElement("cbIncldep");
                if (cbIpaFlag != null) {
                    if (args.get_dataItem()["ipa_flag"] == "Y")
                        cbIpaFlag.checked = true;
                    else
                        cbIpaFlag.checked = false;
                }

                if (cbIncldep != null) {
                    if (args.get_dataItem()["headcount_include_dependent"] == "Y")
                        cbIncldep.checked = true;
                    else
                        cbIncldep.checked = false;
                }
                return false;
            }

            function rbClear_OnClientClicking(sender, args) {
                args.set_cancel(true);
                var rgPaymentDetailsView = $find("<%=rgPaymentDetailsView.ClientID %>");
                var filterRow = $telerik.$(rgPaymentDetailsView.get_element()).find(".rgFilterRow");
                var rcbIpaFlag = $telerik.findControl(filterRow[0], "rcbIpaFlag");
                var rcbIncDep = $telerik.findControl(filterRow[0], "rcbIncDep");

                rgPaymentDetailsView.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "headcount_period_from").value = "";
                $telerik.findElement(filterRow[0], "headcount_period_to").value = "";
                $telerik.findElement(filterRow[0], "grp_num").value = "";
                $telerik.findElement(filterRow[0], "pln_fnd_typ_code").value = "";
                $telerik.findElement(filterRow[0], "net_pty_num").value = "";
                $telerik.findElement(filterRow[0], "claim_ref").value = "";
                $telerik.findElement(filterRow[0], "total_headcount").value = "";
                $telerik.findElement(filterRow[0], "payment_amount").value = "";
                $telerik.findElement(filterRow[0], "pro_fid_ssn").value = "";
                $telerik.findElement(filterRow[0], "ins_fid_ssn").value = "";
                $telerik.findElement(filterRow[0], "net_sta_code").value = "";
                $telerik.findElement(filterRow[0], "email_pdf").value = "";
                $telerik.findElement(filterRow[0], "email_pdf_sent_on").value = "";
                $telerik.findElement(filterRow[0], "email_xls").value = "";
                $telerik.findElement(filterRow[0], "email_xls_sent_on").value = "";
                $telerik.findElement(filterRow[0], "grp_name").value = "";
                $telerik.findElement(filterRow[0], "pro_pty_name").value = "";
                $telerik.findElement(filterRow[0], "ins_pty_name").value = "";
                $telerik.findElement(filterRow[0], "net_pty_name").value = "";
                $telerik.findElement(filterRow[0], "member_id").value = "";
                EmptyrgPaymentDetailsView();
                if (rcbIpaFlag.get_value != "All")
                    rcbIpaFlag.findItemByText("All").select();
                if (rcbIncDep.get_value != "All")
                    rcbIncDep.findItemByText("All").select();
                                
            }

           function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }
            //
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPaymentDetailsView" runat="server" style="table-layout: fixed; overflow: hidden; width: 100%">
            <table>
            <tr>
            <td align="left" width="5%" valign="top" style="padding-bottom: 2px">
                        <telerik:RadButton ID="rbRefresh" runat="server" AutoPostBack="false" OnClientClicked="rbRefresh_OnClientClicked"
                            Width="90px" Text="Get Claims - F8"  UseSubmitBehavior="false">
                        </telerik:RadButton>
                    </td>
                    <td valign="top" width="60%" align="left" style="padding-bottom: 2px">
                        <telerik:RadButton ID="rbClear" runat="server" AutoPostBack="false" OnClientClicking="rbClear_OnClientClicking" UseSubmitBehavior="false" Width="90px" Text="Clear">
                        </telerik:RadButton>
                    </td>
            </tr>
            <tr>
                    <td colspan="2"> 
                        <telerik:RadGrid ID="rgPaymentDetailsView" runat="server" AllowFilteringByColumn="true"
                            AllowPaging="true" Width="100%" TableLayout="Fixed" AllowSorting="True" AutoGenerateColumns="false"
                            PagerStyle-AlwaysVisible="true" PageSize="50" OnkeyDown="gridKeyDown(event);">
                            <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" EnablePostBackOnRowClick="false">
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgPaymentDetailsView_OnGridCreated" OnCommand="rgPaymentDetailsView_OnCommand" OnRowDataBound="rgPaymentDetailsView_OnRowDataBound"/>
                                <Scrolling FrozenColumnsCount="4" />
                            </ClientSettings>
                            <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" AllowPaging="true" PagerStyle-AlwaysVisible="true"  ClientDataKeyNames="headcount_hdr_id,network_pty_id,grp_id,headcount_period_from,headcount_period_to,grp_num,pln_fnd_typ_code,net_pty_num,ipa_flag,claim_ref,total_headcount,payment_amount,pro_fid_ssn,ins_fid_ssn,headcount_include_dependent,net_sta_code,email_pdf,email_pdf_sent_on,email_xls,email_xls_sent_on,grp_name,pro_pty_name,ins_pty_name,net_pty_name,member_id">
                               <NoRecordsTemplate>
                                No records to display
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridDateTimeColumn FilterControlWidth="70%" DataField="headcount_period_from"
                                        AutoPostBackOnFilter="false" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}" PickerType="None"
                                        FilterControlAltText="Filter headcount_period_from column" HeaderText="Payment From" FilterDateFormat="MM-dd-yyyy"
                                        SortExpression="headcount_period_from" UniqueName="headcount_period_from" CurrentFilterFunction="EqualTo">
                                        <HeaderStyle Width="120px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="120px" HorizontalAlign="Center" Wrap="False" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridDateTimeColumn FilterControlWidth="70%" DataField="headcount_period_to"
                                        AutoPostBackOnFilter="false" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}" PickerType="None"
                                        FilterControlAltText="Filter headcount_period_to column" HeaderText="Payment To" FilterDateFormat="MM-dd-yyyy"
                                        SortExpression="headcount_period_to" UniqueName="headcount_period_to" CurrentFilterFunction="EqualTo">
                                        <HeaderStyle Width="120px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="120px" HorizontalAlign="Center" Wrap="False" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="grp_num" DataType="System.String"
                                        AutoPostBackOnFilter="false" FilterControlAltText="Filter grp_num column" HeaderText="Group No."
                                        SortExpression="grp_num" UniqueName="grp_num" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="pln_fnd_typ_code" DataType="System.String"
                                        FilterControlAltText="Filter pln_fnd_typ_code column" AutoPostBackOnFilter="false"
                                        HeaderText="Funding Type" SortExpression="pln_fnd_typ_code" UniqueName="pln_fnd_typ_code" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="net_pty_num" DataType="System.String"
                                        AutoPostBackOnFilter="false" FilterControlAltText="Filter net_pty_num column"
                                        HeaderText=" PPO Network" SortExpression="net_pty_num" UniqueName="net_pty_num" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="ipa_flag" FilterControlAltText="Filter ipa_flag column"
                                        AutoPostBackOnFilter="false" HeaderText="IPA?" SortExpression="ipa_flag" UniqueName="ipa_flag"
                                        FilterControlWidth="60%" DataType="System.String">
                                        <ItemTemplate> 
                                            <asp:CheckBox ID="cbIpaFlag" runat="server"
                                                Enabled="False" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbIpaFlag" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ipa_flag").CurrentFilterValue %>'
                                                 OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbIpaFlag" runat="server">
                                                <script type="text/javascript">
                                                    function rcbIpaFlag_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("ipa_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("ipa_flag", args.get_item().get_value(), "EqualTo");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <HeaderStyle Wrap="False" Font-Bold="True" HorizontalAlign="Center" Width="80px" />
                                        <ItemStyle Wrap="False" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="claim_ref" DataType="System.String"
                                        FilterControlAltText="Filter claim_ref column" AutoPostBackOnFilter="false" HeaderText="Claim Number"
                                        SortExpression="claim_ref" UniqueName="claim_ref" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="total_headcount" FilterControlAltText="Filter total_headcount column"
                                        AutoPostBackOnFilter="false" HeaderText="Head Count" SortExpression="total_headcount"
                                        UniqueName="total_headcount" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Right" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                      <telerik:GridBoundColumn FilterControlWidth="70%" DataField="payment_amount" FilterControlAltText="Filter payment_amount column"
                                        AutoPostBackOnFilter="false" HeaderText="Payment amount" SortExpression="payment_amount"
                                        UniqueName="payment_amount" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="110px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="110px" HorizontalAlign="Right" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                 <telerik:GridBoundColumn FilterControlWidth="70%" DataField="pro_fid_ssn" DataType="System.String"
                                        AutoPostBackOnFilter="false" FilterControlAltText="Filter  pro_fid_ssn column"
                                        HeaderText=" Provider TIN" SortExpression=" pro_fid_ssn" UniqueName="pro_fid_ssn" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="ins_fid_ssn" DataType="System.String"
                                        AutoPostBackOnFilter="false" FilterControlAltText="Filter ins_fid_ssn column"
                                        HeaderText=" Insured SSN" SortExpression="ins_fid_ssn" UniqueName="ins_fid_ssn" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="member_id" DataType="System.String"
                                     AutoPostBackOnFilter="false" FilterControlAltText="Filter member_id column" HeaderText="Member ID"
                                      SortExpression="member_id" UniqueName="member_id" CurrentFilterFunction="StartsWith">
                                      <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="false" Font-Bold="true" />
                                      <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="false" />
                                      </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="headcount_include_dependent" FilterControlAltText="Filter headcount_include_dependent column"
                                        AutoPostBackOnFilter="false" HeaderText="Incl Dep?" SortExpression="headcount_include_dependent"
                                        UniqueName="headcount_include_dependent" FilterControlWidth="70%" DataType="System.String">
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbIncldep" runat="server"
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbIncDep" runat="server" Width="60px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("headcount_include_dependent").CurrentFilterValue %>'
                                                 OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbIncDep" runat="server">
                                                <script type="text/javascript">
                                                    function rcbIncDep_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("headcount_include_dependent", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("headcount_include_dependent", args.get_item().get_value(), "EqualTo");

                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <HeaderStyle Width="80px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="80px" HorizontalAlign="Center" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="net_sta_code" AutoPostBackOnFilter="false"
                                        FilterControlAltText="Filter net_sta_code column" HeaderText="Status" SortExpression="net_sta_code"
                                        UniqueName="net_sta_code" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="email_pdf" FilterControlAltText="Filter email_pdf column"
                                        AutoPostBackOnFilter="false" HeaderText="Email PDF" SortExpression="email_pdf"
                                        UniqueName="email_pdf" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="email_pdf_sent_on" FilterControlAltText="Filter email_pdf_sent_on column"
                                        AutoPostBackOnFilter="false" HeaderText="PDF Sent On" SortExpression="email_pdf_sent_on"
                                        UniqueName="email_pdf_sent_on" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="email_xls" FilterControlAltText="Filter email_xls column"
                                        AutoPostBackOnFilter="false" HeaderText="Email XLS" SortExpression="email_xls"
                                        UniqueName="email_xls" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="email_xls_sent_on" FilterControlAltText="Filter email_xls_sent_on column"
                                        AutoPostBackOnFilter="false" HeaderText="XIS Sent On" DataFormatString="{0:MM-dd-yyyy}"
                                        SortExpression="email_xls_sent_on" UniqueName="email_xls_sent_on" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="grp_name" DataType="System.String"
                                        AutoPostBackOnFilter="false" FilterControlAltText="Filter grp_name column" HeaderText="Group Name"
                                        SortExpression="grp_name" UniqueName="grp_name" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="250px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="250px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="pro_pty_name" DataType="System.String"
                                        AutoPostBackOnFilter="false" FilterControlAltText="Filter pro_pty_name column"
                                        HeaderText="Provider Name" SortExpression="pro_pty_name" UniqueName="pro_pty_name" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="250px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="250px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="ins_pty_name" DataType="System.String"
                                        AutoPostBackOnFilter="false" FilterControlAltText="Filter ins_pty_name column"
                                        HeaderText="Insured Name" SortExpression="ins_pty_name" UniqueName="ins_pty_name" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="250px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="250px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn FilterControlWidth="70%" DataField="net_pty_name" DataType="System.String"
                                        AutoPostBackOnFilter="false" FilterControlAltText="Filter net_pty_name column"
                                        HeaderText="Network Name" SortExpression="net_pty_name" UniqueName="net_pty_name" CurrentFilterFunction= "StartsWith">
                                        <HeaderStyle Width="250px" HorizontalAlign="Center" Wrap="False" Font-Bold="True" />
                                        <ItemStyle Width="250px" HorizontalAlign="Left" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
            <table>
                <tr align="left">
                    <td>
                        <telerik:RadButton ID="rbtnView" runat="server" Text="View Detail" AutoPostBack="true"
                            OnClientClicking="rbView_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </table>
         <asp:HiddenField ID="hfParam" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </form>
</body>
</html>
