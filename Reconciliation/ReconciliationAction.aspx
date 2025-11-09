<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReconciliationAction.aspx.vb"
    Inherits="Reconciliation_ReconciliationAction" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        div.RadGrid .rgRow > td, div.RadGrid .rgAltRow > td, div.RadGrid .rgEditRow > td, div.RadGrid .rgFooter > td {
            padding-top: 0px;
            padding-bottom: 0px;
        }
    </style>
</head>
<body>
    <form id="fmReconcileAction" runat="server">
        <telerik:RadScriptManager ID="rsmReconcileAction" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpReconcileAction" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramReconcileAction" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpReconcileAction" />
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbReconcileAction" runat="server">
                <script language="javascript" type="text/javascript">
                    var StatusChangedFlag = "N";
                    var alertFlag = "YES";
                    var ReconActionXML = "";
                    var whereResolStatusCond = "";

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        var filterRow = $telerik.$(rgReconcile.get_element()).find(".rgFilterRow");
                        var GrpNum = $telerik.findElement(filterRow[0], "rcbGroup");
                        var Carrier = $telerik.findElement(filterRow[0], "rcbCarrier");
                        var EcsBillDate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                        var LastName = $telerik.findElement(filterRow[0], "last_name");
                        var FirstName = $telerik.findElement(filterRow[0], "first_name");
                        var EcsBillAmt = $telerik.findElement(filterRow[0], "ecs_bill_amt");
                        var EcsReceivedAmt = $telerik.findElement(filterRow[0], "ecs_received_amt");
                        var CarrierPayAmt = $telerik.findElement(filterRow[0], "carrier_payable_amt");
                        var ActionResolComment = $telerik.findElement(filterRow[0], "action_resolver_comment");
                        var UserActionStatus = $telerik.findElement(filterRow[0], "user_action_status");
                        var ResolverName = $telerik.findElement(filterRow[0], "resolver_name");
                        var ResolverDate = $telerik.findElement(filterRow[0], "resolved_date");
                        var BillRecChgCode = $telerik.findElement(filterRow[0], "bil_rec_chg_code");
                        var ReconComment = $telerik.findElement(filterRow[0], "recon_comment");
                        var SSN = $telerik.findElement(filterRow[0], "ssn");
                        var EcsPlanType = $telerik.findElement(filterRow[0], "ecs_plan_type");
                        var EcsCoverage = $telerik.findElement(filterRow[0], "ecs_coverage");
                        var rcbCobraFlag = $telerik.findElement(filterRow[0], "rcbCobraFlag");
                        var EcsBillType = $telerik.findElement(filterRow[0], "ecs_bill_type");
                        var EcsBillPeriodFrom = $telerik.findElement(filterRow[0], "ecs_bill_period_from");
                        var EcsBillPeriodUpto = $telerik.findElement(filterRow[0], "ecs_bill_period_upto");
                        var UserRecordAction = $telerik.findElement(filterRow[0], "user_record_action");
                        var GrpName = $telerik.findElement(filterRow[0], "grp_name");
                        var EcsPaidDate = $telerik.findElement(filterRow[0], "ecs_paid_date");
                        var reconStatus = $telerik.findElement(filterRow[0], "reconStatus");
                        var CarrierPolicyNum = $telerik.findElement(filterRow[0], "carrier_policy_num");
                        var CarrierBillNum = $telerik.findElement(filterRow[0], "carrier_bill_num");
                        var CarrierBillDate = $telerik.findElement(filterRow[0], "carrier_bill_date");

                        if (GrpNum.value == "" && Carrier.value == "" && EcsBillDate.value == "" && LastName.value == "" && FirstName.value == "" && EcsBillAmt.value == "" && EcsReceivedAmt.value == "" && CarrierPayAmt.value == "" &&
                            ActionResolComment.value == "" && UserActionStatus.value == "" && ResolverName.value == "" && ResolverDate.value == "" && BillRecChgCode.value == "" && ReconComment.value == "" &&
                            SSN.value == "" && EcsPlanType.value == "" && EcsCoverage.value == "" && rcbCobraFlag.value == "All" && EcsBillType.value == "" && EcsBillPeriodFrom.value == "" && EcsBillPeriodUpto.value == "" &&
                            UserRecordAction.value == "" && GrpName.value == "" && EcsPaidDate.value == "" && reconStatus.value == "" && CarrierPolicyNum.value == "" && CarrierBillNum.value == "" && CarrierBillDate.value == "") {
                            ReconcileActionEmptyGrid();
                        }
                    }

                    document.oncontextmenu = function () {
                        return false;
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
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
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

                    function rgReconcile_OnGridCreated(sender, args) {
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
                        var otherCtrlHt = 290;
                        var decideHt = browserWinHeight - otherCtrlHt;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }

                        if (sender != undefined) {

                            var frozenScroll = $get(sender.get_id() + "_Frozen");
                            var allColumns = sender.get_masterTableView().get_columns();
                            var scrollLeftOffset = 0;
                            var allColumnsWidth = new Array;

                            for (var i = 0; i < allColumns.length; i++) {
                                allColumnsWidth[i] = allColumns[i].get_element().offsetWidth;
                            }

                            $get(sender.get_id() + "_GridData").onscroll = function (e) {
                                for (var i = 0; i < allColumns.length; i++) {
                                    if (!allColumns[i].get_visible()) {
                                        scrollLeftOffset += allColumnsWidth[i];
                                    }
                                }
                                var thisScrollLeft = this.scrollLeft;
                                this.scrollLeft = 0;
                                if (thisScrollLeft > 0) {
                                    if ($find("<%= rgReconcile.ClientID %>").GridDataDiv.clientWidth > 1000) {
                                        frozenScroll.scrollLeft = scrollLeftOffset + 450;
                                    }
                                    else {
                                        frozenScroll.scrollLeft = scrollLeftOffset + 500;
                                    }
                                }
                                scrollLeftOffset = 0;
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

                    function getFilterExpression(sender) {
                        var FilterExpressionQuery = "";
                        var l_filterExpression = "";

                        var filterRow = $telerik.$($find("<%=rgReconcile.ClientID %>").get_element()).find(".rgFilterRow");
                        var GrpNum = $telerik.findElement(filterRow[0], "rcbGroup");
                        var Carrier = $telerik.findElement(filterRow[0], "rcbCarrier");
                        var EcsBillDate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                        var LastName = $telerik.findElement(filterRow[0], "last_name");
                        var FirstName = $telerik.findElement(filterRow[0], "first_name");
                        var EcsBillAmt = $telerik.findElement(filterRow[0], "ecs_bill_amt");
                        var EcsReceivedAmt = $telerik.findElement(filterRow[0], "ecs_received_amt");
                        var CarrierPayAmt = $telerik.findElement(filterRow[0], "carrier_payable_amt");
                        var ActionResolComment = $telerik.findElement(filterRow[0], "action_resolver_comment");
                        var UserActionStatus = $telerik.findElement(filterRow[0], "user_action_status");
                        var ResolverName = $telerik.findElement(filterRow[0], "resolver_name");
                        var ResolverDate = $telerik.findElement(filterRow[0], "resolved_date");
                        var BillRecChgCode = $telerik.findElement(filterRow[0], "bil_rec_chg_code");
                        var ReconComment = $telerik.findElement(filterRow[0], "recon_comment");
                        var SSN = $telerik.findElement(filterRow[0], "ssn");
                        var EcsPlanType = $telerik.findElement(filterRow[0], "ecs_plan_type");
                        var EcsCoverage = $telerik.findElement(filterRow[0], "ecs_coverage");
                        var rcbCobraFlag = $telerik.findElement(filterRow[0], "rcbCobraFlag");
                        var EcsBillType = $telerik.findElement(filterRow[0], "ecs_bill_type");
                        var EcsBillPeriodFrom = $telerik.findElement(filterRow[0], "ecs_bill_period_from");
                        var EcsBillPeriodUpto = $telerik.findElement(filterRow[0], "ecs_bill_period_upto");
                        var UserRecordAction = $telerik.findElement(filterRow[0], "user_record_action");
                        var GrpName = $telerik.findElement(filterRow[0], "grp_name");
                        var EcsPaidDate = $telerik.findElement(filterRow[0], "ecs_paid_date");
                        var reconStatus = $telerik.findElement(filterRow[0], "reconStatus");
                        var CarrierPolicyNum = $telerik.findElement(filterRow[0], "carrier_policy_num");
                        var CarrierBillNum = $telerik.findElement(filterRow[0], "carrier_bill_num");
                        var CarrierBillDate = $telerik.findElement(filterRow[0], "carrier_bill_date");

                        if (GrpNum.value != "") {
                            l_filterExpression = l_filterExpression + " AND grp_num LIKE '" + GrpNum.value + "%'";
                        }

                        if (Carrier.value != "") {
                            l_filterExpression = l_filterExpression + " AND pty_num LIKE '" + Carrier.value + "%'";
                        }

                        if (rcbCobraFlag.value != "All") {
                            var cobraflag = "";
                            if (rcbCobraFlag.value == "Yes") {
                                cobraflag = "Y";
                            }
                            else {
                                cobraflag = "N";
                            }
                            l_filterExpression = l_filterExpression + " AND ecs_cobra_flag = '" + cobraflag + "'";
                        }

                        if (EcsBillDate.value != "") {
                            FilterExpressionQuery = getFilterQuery("ecs_bill_date", new Date(EcsBillDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("ecs_bill_date").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (LastName.value != "") {
                            FilterExpressionQuery = getFilterQuery("last_name", LastName.value, sender.get_masterTableView().getColumnByUniqueName("last_name").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (FirstName.value != "") {
                            FilterExpressionQuery = getFilterQuery("first_name", FirstName.value, sender.get_masterTableView().getColumnByUniqueName("first_name").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (EcsBillAmt.value != "") {
                            FilterExpressionQuery = getFilterQuery("ecs_bill_amt", EcsBillAmt.value, sender.get_masterTableView().getColumnByUniqueName("ecs_bill_amt").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (EcsReceivedAmt.value != "") {
                            FilterExpressionQuery = getFilterQuery("ecs_received_amt", EcsReceivedAmt.value, sender.get_masterTableView().getColumnByUniqueName("ecs_received_amt").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (CarrierPayAmt.value != "") {
                            FilterExpressionQuery = getFilterQuery("carrier_payable_amt", CarrierPayAmt.value, sender.get_masterTableView().getColumnByUniqueName("carrier_payable_amt").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (ActionResolComment.value != "") {
                            FilterExpressionQuery = getFilterQuery("action_resolver_comment", ActionResolComment.value, sender.get_masterTableView().getColumnByUniqueName("action_resolver_comment").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (UserActionStatus.value != "") {
                            FilterExpressionQuery = getFilterQuery("user_action_status", UserActionStatus.value, sender.get_masterTableView().getColumnByUniqueName("user_action_status").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (ResolverName.value != "") {
                            FilterExpressionQuery = getFilterQuery("resolver_name", ResolverName.value, sender.get_masterTableView().getColumnByUniqueName("resolver_name").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (ResolverDate.value != "") {
                            FilterExpressionQuery = getFilterQuery("resolved_date", new Date(ResolverDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("resolved_date").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (BillRecChgCode.value != "") {
                            FilterExpressionQuery = getFilterQuery("bil_rec_chg_code", BillRecChgCode.value, sender.get_masterTableView().getColumnByUniqueName("bil_rec_chg_code").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (ReconComment.value != "") {
                            FilterExpressionQuery = getFilterQuery("recon_comment", ReconComment.value, sender.get_masterTableView().getColumnByUniqueName("recon_comment").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (SSN.value != "") {
                            FilterExpressionQuery = getFilterQuery("ssn", SSN.value, sender.get_masterTableView().getColumnByUniqueName("ssn").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (EcsPlanType.value != "") {
                            FilterExpressionQuery = getFilterQuery("ecs_plan_type", EcsPlanType.value, sender.get_masterTableView().getColumnByUniqueName("ecs_plan_type").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (EcsCoverage.value != "") {
                            FilterExpressionQuery = getFilterQuery("ecs_coverage", EcsCoverage.value, sender.get_masterTableView().getColumnByUniqueName("ecs_coverage").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (EcsBillType.value != "") {
                            FilterExpressionQuery = getFilterQuery("ecs_bill_type", EcsBillType.value, sender.get_masterTableView().getColumnByUniqueName("ecs_bill_type").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (EcsBillPeriodFrom.value != "") {
                            FilterExpressionQuery = getFilterQuery("ecs_bill_period_from", new Date(EcsBillPeriodFrom.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("ecs_bill_period_from").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (EcsBillPeriodUpto.value != "") {
                            FilterExpressionQuery = getFilterQuery("ecs_bill_period_upto", new Date(EcsBillPeriodUpto.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("ecs_bill_period_upto").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (UserRecordAction.value != "") {
                            FilterExpressionQuery = getFilterQuery("user_record_action", UserRecordAction.value, sender.get_masterTableView().getColumnByUniqueName("user_record_action").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (GrpName.value != "") {
                            FilterExpressionQuery = getFilterQuery("grp_name", GrpName.value, sender.get_masterTableView().getColumnByUniqueName("grp_name").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (EcsPaidDate.value != "") {
                            FilterExpressionQuery = getFilterQuery("ecs_paid_date", new Date(EcsPaidDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("ecs_paid_date").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (reconStatus.value != "") {
                            FilterExpressionQuery = getFilterQuery("reconStatus", reconStatus.value, sender.get_masterTableView().getColumnByUniqueName("reconStatus").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (CarrierPolicyNum.value != "") {
                            FilterExpressionQuery = getFilterQuery("carrier_policy_num", CarrierPolicyNum.value, sender.get_masterTableView().getColumnByUniqueName("carrier_policy_num").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (CarrierBillNum.value != "") {
                            FilterExpressionQuery = getFilterQuery("carrier_bill_num", CarrierBillNum.value, sender.get_masterTableView().getColumnByUniqueName("carrier_bill_num").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (CarrierBillDate.value != "") {
                            FilterExpressionQuery = getFilterQuery("carrier_bill_date", new Date(CarrierBillDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("carrier_bill_date").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        return l_filterExpression;
                    }
                    // ---- Filter Function End---- //

                    function rcbStatus_OnClientSelectedIndexChanging(sender, args) {
                        if (StatusChangedFlag == "Y") {
                            if (args.get_item().get_text() == "NONE") {
                                alert("You can not change the status to NONE");
                                args.set_cancel(true);
                            }                           
                        }                       
                    }

                    function rcbStatus_OnClientDropDownOpening(sender, args) {
                        StatusChangedFlag = "Y";
                    }

                    function rcbStatus_OnClientDropDownClosing(sender, args) {
                        StatusChangedFlag = "N";
                    }

                    // ---- Attachment Start ---- //
                    function imgEmpAttach_OnClientClick(sender) {
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPlnId").value = "";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfGrpId").value = "";
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            rgReconcile.clearSelectedItems();
                            rgReconcile.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                            var SSN = rgReconcile.get_masterTableView().get_selectedItems()[0].getDataKeyValue("ssn");
                            PageMethods.GetEmpPtyID(SSN, GetSuccess, GetFailure);
                            return false;

                            function GetSuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    if (result.split("|")[1] != "") {
                                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PTY_ID";
                                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPtyId").value = result.split("|")[1];
                                        document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                                        GetBindAttachments();
                                        return false;
                                    } else {
                                        alert("Could not find employee record");
                                    }
                                }
                                else {
                                    alert(result.split("|")[0]);
                                }
                            }

                            function GetFailure(result) {
                                alert(result.get_message());
                            }
                        }
                    }

                    function imgGrpAttach_OnClientClick(sender) {
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPlnId").value = "";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPtyId").value = "";
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            $find("<%= rgReconcile.ClientID %>").clearSelectedItems();
                            $find("<%= rgReconcile.ClientID%>").get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                            var BillRecHdrID = $find("<%= rgReconcile.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_hdr_id");
                            PageMethods.GetGrpID(BillRecHdrID, GetGrpSuccess, GetGrpFailure);
                            return false;

                            function GetGrpSuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    if (result.split("|")[1] != "") {
                                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "GRP_ID";
                                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfGrpId").value = result.split("|")[1];
                                        document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                                        GetBindAttachments();
                                        return false;
                                    }
                                    else {
                                        alert("Please select a Reconciliation action record");
                                    }
                                }
                                else {
                                    alert(result.split("|")[0]);
                                }
                            }

                            function GetGrpFailure(result) {
                                alert(result.get_message());
                            }
                        }
                    }

                    function rbCarrierBills_OnClientClicking(sender, args) {
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPtyId").value = "";
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfGrpId").value = "";
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }

                        else {
                            if ($find("<%= rgReconcile.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                var BillRecHdrID = $find("<%= rgReconcile.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_hdr_id");
                                var BillDate = $find("<%= rgReconcile.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ecs_bill_date");
                                var EcsBillDate = new Date(BillDate).format("dd-MMM-yyyy");
                                PageMethods.GetPlnID(BillRecHdrID, EcsBillDate, GetPlnSuccess, GetPlnFailure);
                                args.set_cancel(true);
                            }
                            else {
                                alert("Please select a reconciliation action record");
                                args.set_cancel(true);
                            }
                        }

                        function GetPlnSuccess(result) {
                            if (result.split("|")[0] == "SUCCESS") {
                                if (result.split("|")[1] != "") {
                                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PLN_ID";
                                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPlnId").value = result.split("|")[1];
                                    document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                                    GetBindAttachments();
                                    return false;
                                }
                                else {
                                    alert("Please select a Reconciliation action record");
                                }
                            }
                            else {
                                alert(result.split("|")[0]);
                            }
                        }

                        function GetPlnFailure(result) {
                            alert(result.get_message());
                        }
                    }
                    // ---- Attachment End ---- //                

                    // ---- View Bill - Print Report Start---- //
                    function rbViewBill_OnClientClicking(sender, args) {
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }

                        else {
                            if ($find("<%= rgReconcile.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                $find('<%= ralpReconcileAction.ClientID %>').show('<%= tblReconAction.ClientID %>');
                                var BillRecHdrID = $find("<%= rgReconcile.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("bil_rec_hdr_id");
                                var BillDate = $find("<%= rgReconcile.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ecs_bill_date");
                                var ECSBillDate = new Date(BillDate).format("dd-MMM-yyyy");
                                PageMethods.ViewBill(BillRecHdrID, ECSBillDate, GetBillSuccess, GetBillFailure);
                                args.set_cancel(true);
                            }
                            else {
                                alert("Please select a reconciliation action record");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function GetBillSuccess(retMsg) {                        
                        if (retMsg.split("|")[0] == "") {
                            if (retMsg.split("|")[1] > 0) {
                                document.getElementById("<%= hfReportName.ClientID %>").value = retMsg.split("|")[4];
                                $find("<%= rbFile.ClientID %>").click();
                                $find('<%= ralpReconcileAction.ClientID %>').hide('<%= tblReconAction.ClientID %>');
                            }
                            else {
                                var paramlist = "";
                                var buttonType = "";
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                buttonType = "TRDX";
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                buttonType = "RDF";
                                            }
                                            break;
                                        }
                                    }
                                }
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "Y") {
                                        buttonType = "TRDX";
                                    }
                                    else if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        buttonType = "RDF";
                                    }
                                }

                                if (buttonType == "TRDX") {
                                    PageMethods.GetBillDetRepLocId(retMsg.split("|")[3], GetBillDetRepLocSuccess, RunReportFailure);
                                }
                                else if (buttonType == "RDF") {
                                    if (retMsg.split("|")[2] == "PORTRAIT") {
                                        paramlist = "+P_BIL_HDR_ID=" + retMsg.split("|")[3] + "+P_SHOW_RATE_BREAKUP=N+P_CENSUS_BREAKUP=Y+P_SHOW_REP_LOC_DUE_BREAKUP=N";
                                        wsBackStage.GetReportFileName("employee_census", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        paramlist = "+P_BIL_HDR_ID=" + retMsg.split("|")[3] + "+P_SHOW_RATE_BREAKUP=N+P_CENSUS_BREAKUP=Y+P_SHOW_REP_LOC_DUE_BREAKUP=N";
                                        wsBackStage.GetReportFileName("employee_census_landscape", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                        }
                        else {
                            $find('<%= ralpReconcileAction.ClientID %>').hide('<%= tblReconAction.ClientID %>');
                            alert(retMsg.split("|")[0]);
                        }
                    }

                    function GetBillFailure(result) {
                        $find('<%= ralpReconcileAction.ClientID %>').hide('<%= tblReconAction.ClientID %>');
                        alert(result.get_message());
                    }

                    function GetBillDetRepLocSuccess(result) {
                        var paramlist = "";
                        var reportName = "";
                        var rep_add_id = result.split("^")[0];
                        for (var i = 0; i < rep_add_id.split("|").length; i++) {
                            if (result.split("^")[1] == "") {
                                reportName = "BillingStatementSummary";
                                if (paramlist == "") {
                                    paramlist = "+P_BIL_HDR_ID=" + result.split("^")[2] + "+P_SHOW_RATE_BREAKUP=N" +
                                        "+P_SHOW_REP_LOC_DUE_BREAKUP=N" + "+P_ADD_ID=" + rep_add_id.split("|")[i];
                                }
                                else {
                                    paramlist = paramlist + "^" + "+P_BIL_HDR_ID=" + result.split("^")[2] + "+P_SHOW_RATE_BREAKUP=N" +
                                        "+P_SHOW_REP_LOC_DUE_BREAKUP=N" + "+P_ADD_ID=" + rep_add_id.split("|")[i];
                                }
                            }
                            else {
                                reportName = "BillingStatementSummary|BillingStatementDetails";
                                if (paramlist == "") {
                                    paramlist = "+P_BIL_HDR_ID=" + result.split("^")[2] + "+P_SHOW_RATE_BREAKUP=N" +
                                        "+P_SHOW_REP_LOC_DUE_BREAKUP=N" + "+P_ADD_ID=" + rep_add_id.split("|")[i] + "|" + result.split("^")[1];
                                }
                                else {
                                    paramlist = paramlist + "^" + "+P_BIL_HDR_ID=" + result.split("^")[2] + "+P_SHOW_RATE_BREAKUP=N" +
                                        "+P_SHOW_REP_LOC_DUE_BREAKUP=N" + "+P_ADD_ID=" + rep_add_id.split("|")[i] + "|" + result.split("^")[1];
                                }
                            }
                        }
                        PageMethods.RunBillReports(reportName, paramlist, "PDF", RunReportSuccess, RunReportFailure);
                    }

                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                            $find('<%= ralpReconcileAction.ClientID %>').hide('<%= tblReconAction.ClientID %>');
                        }
                        else {
                            $find('<%= ralpReconcileAction.ClientID %>').hide('<%= tblReconAction.ClientID %>');
                            alert(retval.split("|")[0]);
                            return false;
                        }
                    }

                    function RunReportFailure(result) {
                        $find('<%= ralpReconcileAction.ClientID %>').hide('<%= tblReconAction.ClientID %>');
                        alert(result.get_message());
                    }
                    // ---- View Bill - Print Report Start---- //                

                    // ---- Call Enrollment Screen Start ---- //
                    function rbEligibility_OnClientClicking(sender, args) {
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                            alert("Please save the pending transactions");
                            args.set_cancel(true);
                        }
                        else {
                            if ($find("<%= rgReconcile.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                                var SSN = $find("<%= rgReconcile.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ssn");
                                PageMethods.OpenEnrollmentScreen(SSN, GetOpenEnrollSuccess, GetOpenEnrollFailure);
                                args.set_cancel(true);
                            }
                            else {
                                alert("Please select a reconciliation action record");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function GetOpenEnrollSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[1] == "") {
                                alert("Could not find employee record");
                                return false;
                            }
                            else {
                                document.getElementById("<%= hfPtyId.ClientID %>").value = result.split("|")[1];
                                OpenWindow();
                            }
                        }
                        else {
                            alert(result.split("|")[1]);
                            return false;
                        }
                    }

                    function GetOpenEnrollFailure(result) {
                        alert(result.get_message());
                    }

                    function GetRadWindow() {
                        var oWindow = null;
                        if (window.radWindow) oWindow = window.radWindow; //Will work in Moz in all cases, including clasic dialog
                        else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow; //IE (and Moz az well) 
                        return oWindow;
                    }

                    // Using this function to Redirect the Enrollment.aspx page and pass the value of Employee Pty ID in HiddenField (hfPtyId)

                    function OpenWindow() {     // Modified by Karthik on 12-27-2016 
                        GetRadWindow().BrowserWindow.pageLoad();
                        var retVal = GetRadWindow().BrowserWindow.CheckWindowOpen("Enroll/Enrollment.aspx?Context=View&FormValue=" + "" + document.getElementById("<%= hfPtyId.ClientID %>").value);
                        if (retVal == "already_exist")
                            return false;
                        GetRadWindow().BrowserWindow.openNewWindow("Enroll/Enrollment.aspx?Context=View&FormValue=RECONINITIAL|" + "" + document.getElementById("<%= hfPtyId.ClientID %>").value, "View Enrollment", null);
                    }
                    // ---- Call Enrollment Screen End ---- //

                    function lnkbViewComment_OnClientClick(sender) {
                        document.getElementById("rwReconComment_C_lblReComment").innerHTML = sender.innerHTML.toUpperCase();
                        $find("<%= rwReconComment.ClientID %>").show();
                        $find("<%= rwReconComment.ClientID %>").set_height(document.getElementById("<%= tblReconComment.ClientID %>").clientHeight + 50);
                        $find("<%= rwReconComment.ClientID %>").set_width(document.getElementById("<%= tblReconComment.ClientID %>").clientWidth + 20);
                        return false;
                    }

                    function lnkbViewReconComment_OnClientClick(sender) {
                        var GridRowIndex = sender.parentElement.parentElement.rowIndex - 1;
                        $find("<%= rgReconcile.ClientID %>").clearSelectedItems();
                        $find("<%= rgReconcile.ClientID %>").get_masterTableView().get_dataItems()[GridRowIndex].set_selected(true);
                        document.getElementById("rwReconComment_C_lblReComment").innerHTML = $find("<%= rgReconcile.ClientID %>").get_masterTableView().get_dataItems()[GridRowIndex].getDataKeyValue("recon_comment");
                        $find("<%= rwReconComment.ClientID %>").show();
                        $find("<%= rwReconComment.ClientID %>").set_height(document.getElementById("<%= tblReconComment.ClientID %>").clientHeight + 50);
                        $find("<%= rwReconComment.ClientID %>").set_width(document.getElementById("<%= tblReconComment.ClientID %>").clientWidth + 20);
                        return false;
                    }

                    function rbGetRecord_OnClientClicking(sender, args) {
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else {
                            var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                            var filterRow = $telerik.$(rgReconcile.get_element()).find(".rgFilterRow");
                            var GrpNum = $telerik.findElement(filterRow[0], "rcbGroup");
                            var Carrier = $telerik.findElement(filterRow[0], "rcbCarrier");
                            var EcsBillDate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                            var LastName = $telerik.findElement(filterRow[0], "last_name");
                            var FirstName = $telerik.findElement(filterRow[0], "first_name");
                            var EcsBillAmt = $telerik.findElement(filterRow[0], "ecs_bill_amt");
                            var EcsReceivedAmt = $telerik.findElement(filterRow[0], "ecs_received_amt");
                            var CarrierPayAmt = $telerik.findElement(filterRow[0], "carrier_payable_amt");
                            var ActionResolComment = $telerik.findElement(filterRow[0], "action_resolver_comment");
                            var UserActionStatus = $telerik.findElement(filterRow[0], "user_action_status");
                            var ResolverName = $telerik.findElement(filterRow[0], "resolver_name");
                            var ResolverDate = $telerik.findElement(filterRow[0], "resolved_date");
                            var BillRecChgCode = $telerik.findElement(filterRow[0], "bil_rec_chg_code");
                            var ReconComment = $telerik.findElement(filterRow[0], "recon_comment");
                            var SSN = $telerik.findElement(filterRow[0], "ssn");
                            var EcsPlanType = $telerik.findElement(filterRow[0], "ecs_plan_type");
                            var EcsCoverage = $telerik.findElement(filterRow[0], "ecs_coverage");
                            var rcbCobraFlag = $telerik.findElement(filterRow[0], "rcbCobraFlag");
                            var EcsBillType = $telerik.findElement(filterRow[0], "ecs_bill_type");
                            var EcsBillPeriodFrom = $telerik.findElement(filterRow[0], "ecs_bill_period_from");
                            var EcsBillPeriodUpto = $telerik.findElement(filterRow[0], "ecs_bill_period_upto");
                            var UserRecordAction = $telerik.findElement(filterRow[0], "user_record_action");
                            var GrpName = $telerik.findElement(filterRow[0], "grp_name");
                            var EcsPaidDate = $telerik.findElement(filterRow[0], "ecs_paid_date");
                            var reconStatus = $telerik.findElement(filterRow[0], "reconStatus");
                            var CarrierPolicyNum = $telerik.findElement(filterRow[0], "carrier_policy_num");
                            var CarrierBillNum = $telerik.findElement(filterRow[0], "carrier_bill_num");
                            var CarrierBillDate = $telerik.findElement(filterRow[0], "carrier_bill_date");

                            if (GrpNum.value == "" && Carrier.value == "" && EcsBillDate.value == "" && LastName.value == "" && FirstName.value == "" && EcsBillAmt.value == "" && EcsReceivedAmt.value == "" && CarrierPayAmt.value == "" &&
                                ActionResolComment.value == "" && UserActionStatus.value == "" && ResolverName.value == "" && ResolverDate.value == "" && BillRecChgCode.value == "" && ReconComment.value == "" &&
                                SSN.value == "" && EcsPlanType.value == "" && EcsCoverage.value == "" && rcbCobraFlag.value == "All" && EcsBillType.value == "" && EcsBillPeriodFrom.value == "" && EcsBillPeriodUpto.value == "" &&
                                UserRecordAction.value == "" && GrpName.value == "" && EcsPaidDate.value == "" && reconStatus.value == "" && CarrierPolicyNum.value == "" && CarrierBillNum.value == "" && CarrierBillDate.value == "") {
                                alert("Please enter any one filter criteria.")
                                args.set_cancel(true);
                            }
                            else {
                                whereResolStatusCond = "";
                                BindReconcileActionGrid();
                            }
                        }
                    }

                    function rbClearFilter_OnClientClicking(sender, args) {
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else {
                            var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                            var filterRow = $telerik.$(rgReconcile.get_element()).find(".rgFilterRow");
                            $telerik.findElement(filterRow[0], "rcbGroup").value = "";
                            $telerik.findControl(document, "rcbGroup").clearSelection();
                            $telerik.findControl(document, "rcbGroup").get_items().clear();
                            document.getElementById("<%= hfGroupID.ClientID %>").value = "";
                            document.getElementById("<%= hfGroupNum.ClientID %>").value = "";
                            $telerik.findElement(filterRow[0], "rcbCarrier").value = "";
                            $telerik.findControl(document, "rcbCarrier").clearSelection();
                            $telerik.findControl(document, "rcbCarrier").get_items().clear();
                            $telerik.findElement(filterRow[0], "ecs_bill_date").value = "";
                            $telerik.findElement(filterRow[0], "last_name").value = "";
                            $telerik.findElement(filterRow[0], "first_name").value = "";
                            $telerik.findElement(filterRow[0], "ecs_bill_amt").value = "";
                            $telerik.findElement(filterRow[0], "ecs_received_amt").value = "";
                            $telerik.findElement(filterRow[0], "carrier_payable_amt").value = "";
                            $telerik.findElement(filterRow[0], "action_resolver_comment").value = "";
                            $telerik.findElement(filterRow[0], "user_action_status").value = "";
                            $telerik.findElement(filterRow[0], "resolver_name").value = "";
                            $telerik.findElement(filterRow[0], "resolved_date").value = "";
                            $telerik.findElement(filterRow[0], "bil_rec_chg_code").value = "";
                            $telerik.findElement(filterRow[0], "recon_comment").value = "";
                            $telerik.findElement(filterRow[0], "ssn").value = "";
                            $telerik.findElement(filterRow[0], "ecs_plan_type").value = "";
                            $telerik.findElement(filterRow[0], "ecs_coverage").value = "";
                            $telerik.findElement(filterRow[0], "rcbCobraFlag").value = "";
                            $telerik.findControl(document, "rcbCobraFlag").set_text("All");
                            $telerik.findElement(filterRow[0], "ecs_bill_type").value = "";
                            $telerik.findElement(filterRow[0], "ecs_bill_period_from").value = "";
                            $telerik.findElement(filterRow[0], "ecs_bill_period_upto").value = "";
                            $telerik.findElement(filterRow[0], "user_record_action").value = "";
                            $telerik.findElement(filterRow[0], "grp_name").value = "";
                            $telerik.findElement(filterRow[0], "ecs_paid_date").value = "";
                            $telerik.findElement(filterRow[0], "reconStatus").value = "";
                            $telerik.findElement(filterRow[0], "carrier_policy_num").value = "";
                            $telerik.findElement(filterRow[0], "carrier_bill_num").value = "";
                            $telerik.findElement(filterRow[0], "carrier_bill_date").value = "";
                            $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterEcsReceivedAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterCarrierPayAmt").innerHTML = "";
                            $telerik.findElement($find("<%= rgReconcile.ClientID %>").get_element(), "lblRowNum").innerHTML = "0";
                            whereResolStatusCond = "";
                            ReconcileActionEmptyGrid();
                        }
                    }

                    function ReconActionSaveChanges_OnClientClick() {
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        if (!rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                            alert("No Changes to save.");
                        }
                        else {
                            var result;
                            if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                                result = FormReconcileActionXML();
                                if (result == false) {
                                    return false;
                                }
                                $find("<%= ralpReconcileAction.ClientID %>").show("<%= tblReconAction.ClientID %>");
                                PageMethods.ReconActionUpdate("<BILL_RECON_DTLS>" + ReconActionXML + "</BILL_RECON_DTLS>", ReconActionUpdateSuccess, ReconActionUpdateFailure);
                            }
                        }
                        return false;
                    }

                    function ReconActionUpdateSuccess(result) {
                        if (result == "SUCCESS") {
                            ClearBatchEditingChanges($find("<%= rgReconcile.ClientID %>"));
                            BindReconcileActionGrid();
                        }
                        else {
                            alert(result);
                        }
                        $find("<%= ralpReconcileAction.ClientID %>").hide("<%= tblReconAction.ClientID %>");
                    }

                    function ReconActionUpdateFailure(result) {
                        $find("<%= ralpReconcileAction.ClientID %>").hide("<%= tblReconAction.ClientID %>");
                        alert(result.get_message());
                    }

                    function FormReconcileActionXML() {
                        ReconActionXML = "";
                        var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                        var rlbReconcileAction = $find("<%= rlbReconcileAction.ClientID %>");
                        var listBoxItemCount = rlbReconcileAction.get_items().get_count();
                        for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbReconcileAction.getItem(listItemIndex);
                            if (item.get_text().split("|")[0] == "" || item.get_text().split("|")[1] == "") {
                                return false;
                            }
                            if (item.get_text().split("|")[1] == "RESOLVED") {
                                if (whereResolStatusCond == "") {
                                    whereResolStatusCond = item.get_value();
                                }
                                else {
                                    whereResolStatusCond = whereResolStatusCond + "," + item.get_value();
                                }
                            }
                            var FormatReconComment = item.get_text().split("|")[0].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                            AppendReconcileActionXML(FormatReconComment, item.get_text().split("|")[1], item.get_value());
                        }
                    }

                    function AppendReconcileActionXML(ActionResolverComment, UserActStatus, BilRecDtlID) {
                        ReconActionXML = ReconActionXML + "<BILL_DTLS><ACT_RES_CMT>" + ActionResolverComment + "</ACT_RES_CMT>";
                        ReconActionXML = ReconActionXML + "<USR_ACT_STAT>" + UserActStatus + "</USR_ACT_STAT>";
                        ReconActionXML = ReconActionXML + "<REC_DTL_ID>" + BilRecDtlID + "</REC_DTL_ID></BILL_DTLS>";
                    }

                    function ReconActionCancelChanges_OnClientClick() {
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        if (rgReconcile.get_masterTableView().get_dataItems().length == 0) {
                            return false;
                        }
                        if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                            if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                                return false;
                            }
                        }
                        var rfvResolverCmt = $telerik.findElement(document, "rfvResolverCmt").id;
                        ValidatorEnable(document.getElementById(rfvResolverCmt), false);
                        ClearBatchEditingChanges(rgReconcile);
                        BindReconcileActionGrid();
                        return false;
                    }

                    function ClearBatchEditingChanges(sender) {
                        $find("<%= rlbReconcileAction.ClientID %>").get_items().clear();
                        ReconActionXML = "";
                        sender.get_batchEditingManager()._changes = {};
                        $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                        sender.repaint();
                        return false;
                    }

                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["billReconcile"] = "N";
                        args.get_context()["Reconcile_action"] = "Y";
                    }

                    function radComboBox_OnClientItemsRequested(sender, args) {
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
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("err_msg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            document.getElementById("<%= hfGroupID.ClientID %>").value = sender.get_value();
                            document.getElementById("<%= hfGroupNum.ClientID %>").value = sender.get_text();
                            $telerik.findControl(document, "rcbCarrier").clearSelection();
                            $telerik.findControl(document, "rcbCarrier").get_items().clear();
                            $telerik.findControl(document, "rcbCarrier").commitChanges();
                        }
                    }

                    function rcbGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            document.getElementById("<%= hfGroupID.ClientID %>").value = "";
                            document.getElementById("<%= hfGroupNum.ClientID %>").value = "";
                            $telerik.findControl(document, "rcbCarrier").clearSelection();
                            $telerik.findControl(document, "rcbCarrier").get_items().clear();
                            $telerik.findControl(document, "rcbCarrier").commitChanges();
                        }
                    }

                    function rcbCarrier_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGroupID.ClientID %>").value;
                        args.get_context()["grp_num"] = document.getElementById("<%= hfGroupNum.ClientID %>").value;
                    }

                    function rgReconcile_gridKeyDown(evt) {
                        if (evt.keyCode == 119) {
                            rbGetRecord.click();
                        }
                    }

                    // F3 Option - Start
                    function rtbResolverCmt_onkeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgReconcile").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevLnkValue = $find("rgReconcile").get_masterTableView().get_dataItems()[rowIndex - 2]._element.getElementsByTagName("a")[0];
                                $find(sender.id).set_value(prevLnkValue.innerHTML);
                                if (prevLnkValue.innerHTML == "") {
                                    ValidatorEnable(document.getElementById(sender.id.replace("rtbResolverCmt", "rfvResolverCmt")), true);
                                }
                            }
                            else {
                                alert("No previous record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                        else if (eve.keyCode == "9") {
                            rgReconcile_OnGridCreated($find("<%= rgReconcile.ClientID %>"), '');
                        }
                        else {
                            ValidatorEnable(document.getElementById(sender.id.replace("rtbResolverCmt", "rfvResolverCmt")), true);
                        }
                        PreventBackSpaceTemp(sender, eve);
                    }

                    function rcbStatus_onkeyDown(sender, eve) {
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                            if ($find("rgReconcile").get_masterTableView().get_selectedItems()[0].get_itemIndex() > 0) {
                                var rowIndex = Telerik.Web.UI.Grid.GetFirstParentByTagName(sender.parentNode, "tr").rowIndex;
                                var prevLabelValue = $find("rgReconcile").get_masterTableView().get_dataItems()[rowIndex - 2].findElement("lblActionStatus");
                                $find(sender.id).set_value(prevLabelValue.innerHTML);
                                $find(sender.id).set_text(prevLabelValue.innerHTML);
                            }
                            else {
                                alert("No previous record to copy value from.");
                            }
                            eve.preventDefault();
                        }
                        PreventBackSpaceTemp(sender, eve);
                    }
                    // F3 Option - End

                    function rgReconcile_OnRowSelected(sender, args) {
                        var selectedRow = $find("<%= rgReconcile.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().rowIndex;
                        $telerik.findElement($find("<%= rgReconcile.ClientID %>").get_element(), "lblRowNum").innerHTML = selectedRow;
                    }

                    function rgReconcile_OnBatchEditClosing(sender, args) {
                        if (args.get_columnUniqueName() == "action_resolver_comment") {
                            ValidatorEnable($telerik.findElement(args.get_cell(), "rfvResolverCmt"), false);
                        }
                    }

                    function rgReconcile_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                            if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                            else {
                                var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                                var filterRow = $telerik.$(rgReconcile.get_element()).find(".rgFilterRow");
                                var GrpNum = $telerik.findElement(filterRow[0], "rcbGroup");
                                var Carrier = $telerik.findElement(filterRow[0], "rcbCarrier");
                                var EcsBillDate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                                var LastName = $telerik.findElement(filterRow[0], "last_name");
                                var FirstName = $telerik.findElement(filterRow[0], "first_name");
                                var EcsBillAmt = $telerik.findElement(filterRow[0], "ecs_bill_amt");
                                var EcsReceivedAmt = $telerik.findElement(filterRow[0], "ecs_received_amt");
                                var CarrierPayAmt = $telerik.findElement(filterRow[0], "carrier_payable_amt");
                                var ActionResolComment = $telerik.findElement(filterRow[0], "action_resolver_comment");
                                var UserActionStatus = $telerik.findElement(filterRow[0], "user_action_status");
                                var ResolverName = $telerik.findElement(filterRow[0], "resolver_name");
                                var ResolverDate = $telerik.findElement(filterRow[0], "resolved_date");
                                var BillRecChgCode = $telerik.findElement(filterRow[0], "bil_rec_chg_code");
                                var ReconComment = $telerik.findElement(filterRow[0], "recon_comment");
                                var SSN = $telerik.findElement(filterRow[0], "ssn");
                                var EcsPlanType = $telerik.findElement(filterRow[0], "ecs_plan_type");
                                var EcsCoverage = $telerik.findElement(filterRow[0], "ecs_coverage");
                                var rcbCobraFlag = $telerik.findElement(filterRow[0], "rcbCobraFlag");
                                var EcsBillType = $telerik.findElement(filterRow[0], "ecs_bill_type");
                                var EcsBillPeriodFrom = $telerik.findElement(filterRow[0], "ecs_bill_period_from");
                                var EcsBillPeriodUpto = $telerik.findElement(filterRow[0], "ecs_bill_period_upto");
                                var UserRecordAction = $telerik.findElement(filterRow[0], "user_record_action");
                                var GrpName = $telerik.findElement(filterRow[0], "grp_name");
                                var EcsPaidDate = $telerik.findElement(filterRow[0], "ecs_paid_date");
                                var reconStatus = $telerik.findElement(filterRow[0], "reconStatus");
                                var CarrierPolicyNum = $telerik.findElement(filterRow[0], "carrier_policy_num");
                                var CarrierBillNum = $telerik.findElement(filterRow[0], "carrier_bill_num");
                                var CarrierBillDate = $telerik.findElement(filterRow[0], "carrier_bill_date");

                                if (GrpNum.value == "" && Carrier.value == "" && EcsBillDate.value == "" && LastName.value == "" && FirstName.value == "" && EcsBillAmt.value == "" && EcsReceivedAmt.value == "" && CarrierPayAmt.value == "" &&
                                    ActionResolComment.value == "" && UserActionStatus.value == "" && ResolverName.value == "" && ResolverDate.value == "" && BillRecChgCode.value == "" && ReconComment.value == "" &&
                                    SSN.value == "" && EcsPlanType.value == "" && EcsCoverage.value == "" && rcbCobraFlag.value == "All" && EcsBillType.value == "" && EcsBillPeriodFrom.value == "" && EcsBillPeriodUpto.value == "" &&
                                    UserRecordAction.value == "" && GrpName.value == "" && EcsPaidDate.value == "" && reconStatus.value == "" && CarrierPolicyNum.value == "" && CarrierBillNum.value == "" && CarrierBillDate.value == "") {
                                    args.set_cancel(true);
                                }
                                else {
                                    BindReconcileActionGrid();
                                }
                            }
                        }
                    }

                    function rgReconcile_OnBatchEditOpened(sender, args) {
                        var dataItem = sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1];
                        var OldUserActionStatus = dataItem.getDataKeyValue("user_action_status");
                        var NewUserActionStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "user_action_status"));
                        var rcbStatus = $telerik.findControl(args.get_cell(), "rcbStatus");
                       
                        if (args.get_columnUniqueName() == "carrier_bill_date") {
                            rgReconcile_OnGridCreated($find("<%= rgReconcile.ClientID %>"), '');
                        }

                        if (rcbStatus != null) {
                            rcbStatus.findItemByValue("NEW").enable();
                            if (OldUserActionStatus == "PENDING") {
                                rcbStatus.findItemByValue("NEW").disable();
                            }
                            else if (OldUserActionStatus == "NEW") {
                                rcbStatus.set_text("NEW");
                            }
                            rcbStatus.set_text(NewUserActionStatus);
                        }
                    }

                    function rbMatchCount_OnClientClicking(sender, args) {
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else {
                            var whereCond = "";
                            var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                            var filterRow = $telerik.$(rgReconcile.get_element()).find(".rgFilterRow");
                            var GrpNum = $telerik.findElement(filterRow[0], "rcbGroup");
                            var Carrier = $telerik.findElement(filterRow[0], "rcbCarrier");
                            var EcsBillDate = $telerik.findElement(filterRow[0], "ecs_bill_date");
                            var LastName = $telerik.findElement(filterRow[0], "last_name");
                            var FirstName = $telerik.findElement(filterRow[0], "first_name");
                            var EcsBillAmt = $telerik.findElement(filterRow[0], "ecs_bill_amt");
                            var EcsReceivedAmt = $telerik.findElement(filterRow[0], "ecs_received_amt");
                            var CarrierPayAmt = $telerik.findElement(filterRow[0], "carrier_payable_amt");
                            var ActionResolComment = $telerik.findElement(filterRow[0], "action_resolver_comment");
                            var UserActionStatus = $telerik.findElement(filterRow[0], "user_action_status");
                            var ResolverName = $telerik.findElement(filterRow[0], "resolver_name");
                            var ResolverDate = $telerik.findElement(filterRow[0], "resolved_date");
                            var BillRecChgCode = $telerik.findElement(filterRow[0], "bil_rec_chg_code");
                            var ReconComment = $telerik.findElement(filterRow[0], "recon_comment");
                            var SSN = $telerik.findElement(filterRow[0], "ssn");
                            var EcsPlanType = $telerik.findElement(filterRow[0], "ecs_plan_type");
                            var EcsCoverage = $telerik.findElement(filterRow[0], "ecs_coverage");
                            var rcbCobraFlag = $telerik.findElement(filterRow[0], "rcbCobraFlag");
                            var EcsBillType = $telerik.findElement(filterRow[0], "ecs_bill_type");
                            var EcsBillPeriodFrom = $telerik.findElement(filterRow[0], "ecs_bill_period_from");
                            var EcsBillPeriodUpto = $telerik.findElement(filterRow[0], "ecs_bill_period_upto");
                            var UserRecordAction = $telerik.findElement(filterRow[0], "user_record_action");
                            var GrpName = $telerik.findElement(filterRow[0], "grp_name");
                            var EcsPaidDate = $telerik.findElement(filterRow[0], "ecs_paid_date");
                            var reconStatus = $telerik.findElement(filterRow[0], "reconStatus");
                            var CarrierPolicyNum = $telerik.findElement(filterRow[0], "carrier_policy_num");
                            var CarrierBillNum = $telerik.findElement(filterRow[0], "carrier_bill_num");
                            var CarrierBillDate = $telerik.findElement(filterRow[0], "carrier_bill_date");

                            if (GrpNum.value == "" && Carrier.value == "" && EcsBillDate.value == "" && LastName.value == "" && FirstName.value == "" && EcsBillAmt.value == "" && EcsReceivedAmt.value == "" && CarrierPayAmt.value == "" &&
                                ActionResolComment.value == "" && UserActionStatus.value == "" && ResolverName.value == "" && ResolverDate.value == "" && BillRecChgCode.value == "" && ReconComment.value == "" &&
                                SSN.value == "" && EcsPlanType.value == "" && EcsCoverage.value == "" && rcbCobraFlag.value == "All" && EcsBillType.value == "" && EcsBillPeriodFrom.value == "" && EcsBillPeriodUpto.value == "" &&
                                UserRecordAction.value == "" && GrpName.value == "" && EcsPaidDate.value == "" && reconStatus.value == "" && CarrierPolicyNum.value == "" && CarrierBillNum.value == "" && CarrierBillDate.value == "") {
                                alert("Please enter any one filter criteria.")
                                args.set_cancel(true);
                            }
                            else {
                                if (ResolverName.value == "" && ResolverDate.value == "") {
                                    whereCond = whereCond + " AND brd.user_action_status IN ('NEW', 'INCOMPLETE') ";
                                }
                                if (GrpNum.value != "") {
                                    whereCond = whereCond + " AND g.grp_num LIKE '" + GrpNum.value + "%'";
                                }
                                if (Carrier.value != "") {
                                    whereCond = whereCond + " AND p.pty_num LIKE '" + Carrier.value + "%'";
                                }
                                if (EcsBillDate.value != "") {
                                    whereCond = whereCond + " AND brh.ecs_bill_date = '" + new Date(EcsBillDate.value).format("dd-MMM-yy") + "'";
                                }
                                if (LastName.value != "") {
                                    whereCond = whereCond + " AND brd.last_name LIKE '" + LastName.value + "%'";
                                }
                                if (FirstName.value != "") {
                                    whereCond = whereCond + " AND brd.first_name LIKE '" + FirstName.value + "%'";
                                }
                                if (EcsBillAmt.value != "") {
                                    whereCond = whereCond + " AND brd.ecs_bill_amt = '" + EcsBillAmt.value + "'";
                                }
                                if (EcsReceivedAmt.value != "") {
                                    whereCond = whereCond + " AND brd.ecs_received_amt = '" + EcsReceivedAmt.value + "'";
                                }
                                if (CarrierPayAmt.value != "") {
                                    whereCond = whereCond + " AND brd.carrier_payable_amt = '" + CarrierPayAmt.value + "'";
                                }
                                if (ActionResolComment.value != "") {
                                    whereCond = whereCond + " AND brd.action_resolver_comment LIKE '" + ActionResolComment.value + "%'";
                                }
                                if (UserActionStatus.value != "") {
                                    whereCond = whereCond + " AND brd.user_action_status LIKE '" + UserActionStatus.value + "%'";
                                }
                                if (ResolverName.value != "") {
                                    whereCond = whereCond + " AND brd.resolver_name LIKE '" + ResolverName.value + "%'";
                                }
                                if (ResolverDate.value != "") {
                                    whereCond = whereCond + " AND brd.resolved_date = '" + new Date(ResolverDate.value).format("dd-MMM-yy") + "'";
                                }
                                if (BillRecChgCode.value != "") {
                                    whereCond = whereCond + " AND brcc.bil_rec_chg_code LIKE '" + BillRecChgCode.value + "%'";
                                }
                                if (ReconComment.value != "") {
                                    whereCond = whereCond + " AND brd.recon_comment LIKE '" + ReconComment.value + "%'";
                                }
                                if (SSN.value != "") {
                                    whereCond = whereCond + " AND brd.ssn LIKE '" + SSN.value + "%'";
                                }
                                if (EcsPlanType.value != "") {
                                    whereCond = whereCond + " AND brd.ecs_plan_type LIKE '" + EcsPlanType.value + "%'";
                                }
                                if (EcsCoverage.value != "") {
                                    whereCond = whereCond + " AND brd.ecs_coverage LIKE '" + EcsCoverage.value + "%'";
                                }
                                if (rcbCobraFlag.value != "All") {
                                    var cobraflag = "";
                                    if (rcbCobraFlag.value == "Yes") {
                                        cobraflag = "Y";
                                    }
                                    else {
                                        cobraflag = "N";
                                    }
                                    whereCond = whereCond + " AND brd.ecs_cobra_flag = '" + cobraflag + "'";
                                }
                                if (EcsBillType.value != "") {
                                    whereCond = whereCond + " AND brd.ecs_bill_type LIKE '" + EcsBillType.value + "%'";
                                }
                                if (EcsBillPeriodFrom.value != "") {
                                    whereCond = whereCond + " AND brd.ecs_bill_period_from = '" + new Date(EcsBillPeriodFrom.value).format("dd-MMM-yy") + "'";
                                }
                                if (EcsBillPeriodUpto.value != "") {
                                    whereCond = whereCond + " AND brd.ecs_bill_period_upto = '" + new Date(EcsBillPeriodUpto.value).format("dd-MMM-yy") + "'";
                                }
                                if (UserRecordAction.value != "") {
                                    whereCond = whereCond + " AND brd.user_record_action LIKE '" + UserRecordAction.value + "%'";
                                }
                                if (GrpName.value != "") {
                                    whereCond = whereCond + " AND g.name LIKE '" + GrpName.value + "%'";
                                }
                                if (EcsPaidDate.value != "") {
                                    whereCond = whereCond + " AND brh.ecs_paid_date = '" + new Date(EcsPaidDate.value).format("dd-MMM-yy") + "'";
                                }
                                if (reconStatus.value != "") {
                                    whereCond = whereCond + " AND brh.status LIKE '" + reconStatus.value + "%'";
                                }
                                if (CarrierPolicyNum.value != "") {
                                    whereCond = whereCond + " AND brh.carrier_policy_num LIKE '" + CarrierPolicyNum.value + "%'";
                                }
                                if (CarrierBillNum.value != "") {
                                    whereCond = whereCond + " AND brh.carrier_bill_num LIKE '" + CarrierBillNum.value + "%'";
                                }
                                if (CarrierBillDate.value != "") {
                                    whereCond = whereCond + " AND brh.carrier_bill_date = '" + new Date(CarrierBillDate.value).format("dd-MMM-yy") + "'";
                                }

                                if (whereResolStatusCond != "") {
                                    whereCond = whereCond + " OR brd.bil_rec_dtl_id IN ( " + whereResolStatusCond + ")";
                                }
                                PageMethods.GetMatchCount(whereCond, GetMatchCountSuccess, GetMatchCountFailure);
                                args.set_cancel(true);
                            }
                        }
                    }

                    function GetMatchCountSuccess(retVal) {
                        if (retVal.split("|")[0] == "SUCCESS") {
                            if (retVal.split("|")[1] != "") {
                                alert("Query will retrieve " + retVal.split("|")[1] + " records.");
                                return false;
                            }
                        }
                        else {
                            alert(retVal.split("|")[1]);
                            return false;
                        }
                    }

                    function GetMatchCountFailure(result) {
                        alert(result.get_message());
                    }

                    function ReconcileActionEmptyGrid() {
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>").get_masterTableView();
                        rgReconcile.clearSelectedItems();
                        rgReconcile.set_virtualItemCount(0);
                        rgReconcile.set_dataSource(new Array());
                        rgReconcile.dataBind();
                        rgReconcile_OnGridCreated($find("<%= rgReconcile.ClientID %>"), '');
                    }

                    function BindReconcileActionGrid() {
                        var FilterWhereCond = "";
                        $find("<%= ralpReconcileAction.ClientID %>").show("<%= tblReconAction.ClientID %>");
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        rgReconcile.get_masterTableView().clearSelectedItems();
                        var filterExpressionsAsSQL = getFilterExpression(rgReconcile);

                        var filterRow = $telerik.$(rgReconcile.get_element()).find(".rgFilterRow");
                        var ResolverName = $telerik.findElement(filterRow[0], "resolver_name");
                        var ResolverDate = $telerik.findElement(filterRow[0], "resolved_date");

                        if (ResolverName.value == "" && ResolverDate.value == "") {
                            FilterWhereCond = " AND brd.user_action_status IN ('NEW', 'INCOMPLETE', 'PENDING') ";
                        }
                        if (whereResolStatusCond != "") {
                            FilterWhereCond = FilterWhereCond + " OR brd.bil_rec_dtl_id IN ( " + whereResolStatusCond + " ) ";
                        }
                        PageMethods.GetReconcileActionRecord(rgReconcile.get_masterTableView().get_currentPageIndex(), rgReconcile.get_masterTableView().get_pageSize(), filterExpressionsAsSQL, rgReconcile.get_masterTableView().get_sortExpressions().toString(), FilterWhereCond, GetReconcileActionSuccess, GetReconcileActionFailure);
                    }

                    function GetReconcileActionSuccess(result) {
                        var rgReconcile = $find("<%= rgReconcile.ClientID %>");
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgReconcile.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                                rgReconcile.get_masterTableView().set_dataSource(result);
                                rgReconcile.get_masterTableView().dataBind();
                                rgReconcile_OnGridCreated(rgReconcile, '');
                                rgReconcile.get_masterTableView().get_dataItems()[0].set_selected(true);
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            $telerik.findElement(document, "lblFooterEcsBillAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterEcsReceivedAmt").innerHTML = "";
                            $telerik.findElement(document, "lblFooterCarrierPayAmt").innerHTML = "";
                            $telerik.findElement($find("<%= rgReconcile.ClientID %>").get_element(), "lblRowNum").innerHTML = "0";
                            ReconcileActionEmptyGrid();
                        }
                        $find("<%= ralpReconcileAction.ClientID %>").hide("<%= tblReconAction.ClientID %>");
                    }

                    function GetReconcileActionFailure(result) {
                        $find("<%= ralpReconcileAction.ClientID %>").hide("<%= tblReconAction.ClientID %>");
                        alert(result.get_message());
                    }

                    function rgReconcile_OnRowDataBound(sender, args) {
                        var CbCobraFlg = args.get_item().findElement("CbCobraFlg");
                        var rtbLastName = args.get_item().findElement("rtbLastName");
                        var rtbFirstName = args.get_item().findElement("rtbFirstName");
                        var lblReconComment = args.get_item().findElement("lblReconComment");
                        var lnkbViewComment = args.get_item().findElement("lnkbViewComment");
                        var lnkbViewReconComment = args.get_item().findElement("lnkbViewReconComment");
                        var lblFooterEcsBillAmt = $telerik.findElement(document, "lblFooterEcsBillAmt");
                        var lblFooterEcsReceivedAmt = $telerik.findElement(document, "lblFooterEcsReceivedAmt");
                        var lblFooterCarrierPayAmt = $telerik.findElement(document, "lblFooterCarrierPayAmt");
                        var lblActionStatus = args.get_item().findElement("lblActionStatus");

                        args.get_item().findElement("imgGrpAttach").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                        args.get_item().findElement("imgEmpAttach").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());

                        rtbLastName.value = args.get_dataItem()["last_name"];
                        rtbFirstName.value = args.get_dataItem()["first_name"];
                        lblActionStatus.innerHTML = args.get_dataItem()["user_action_status"];

                        lblFooterEcsBillAmt.innerHTML = args.get_dataItem()["tot_ecs_bill_amt"];
                        lblFooterEcsReceivedAmt.innerHTML = args.get_dataItem()["tot_ecs_received_amt"];
                        lblFooterCarrierPayAmt.innerHTML = args.get_dataItem()["tot_carrier_payable_amt"];

                        if (args.get_dataItem()["action_resolver_comment"] != null)
                            lnkbViewComment.innerHTML = args.get_dataItem()["action_resolver_comment"];
                        else
                            lnkbViewComment.innerHTML = "";

                        if (args.get_dataItem()["recon_comment"] != null) {
                            if (args.get_dataItem()["recon_comment"].length > 40) {
                                lnkbViewReconComment.innerHTML = args.get_dataItem()["recon_comment"].substring(0, 40) + " ...";
                                lnkbViewReconComment.style.visibility = "visible";
                                lnkbViewReconComment.style.display = "block";
                                lblReconComment.style.visibility = "hidden";
                                lblReconComment.style.display = "none";
                            }
                            else {
                                lblReconComment.innerHTML = args.get_dataItem()["recon_comment"];
                                lblReconComment.style.visibility = "visible";
                                lblReconComment.style.display = "block";
                                lnkbViewReconComment.style.visibility = "hidden";
                                lnkbViewReconComment.style.display = "none";
                            }
                        }
                        else {
                            lnkbViewReconComment.innerHTML = "";
                            lblReconComment.innerHTML = "";
                        }

                        if (args.get_dataItem()["ecs_cobra_flag"] == "N")
                            CbCobraFlg.checked = false;
                        else
                            CbCobraFlg.checked = true;
                    }

                    function rgReconcile_OnBatchEditCellValueChanged(sender, args) {
                        if (args.get_columnUniqueName() == "action_resolver_comment" || args.get_columnUniqueName() == "user_action_status") {
                            var dataItem = sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1];
                            var bil_rec_dtl_id = dataItem.getDataKeyValue("bil_rec_dtl_id");
                            var OldResolverComment = dataItem.getDataKeyValue("action_resolver_comment");
                            var OldUserActionStatus = dataItem.getDataKeyValue("user_action_status");
                            if (args.get_columnUniqueName() == "action_resolver_comment") {
                                var NewResolverComment = args.get_editorValue().toUpperCase();
                                var NewUserActionStatus = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "user_action_status"));
                            }
                            else {
                                var NewResolverComment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "action_resolver_comment")).toUpperCase();
                                var NewUserActionStatus = args.get_editorValue();
                            }

                            var rlbReconcileAction = $find("<%= rlbReconcileAction.ClientID %>");
                            var matchItem = rlbReconcileAction.findItemByValue(bil_rec_dtl_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(NewResolverComment + "|" + NewUserActionStatus);
                                item.set_value(bil_rec_dtl_id);
                                rlbReconcileAction.trackChanges();
                                rlbReconcileAction.get_items().add(item);
                                rlbReconcileAction.commitChanges();
                            }
                            else {
                                if (NewResolverComment != OldResolverComment || NewUserActionStatus != OldUserActionStatus) {
                                    matchItem.set_text(NewResolverComment + "|" + NewUserActionStatus);
                                }
                                else {
                                    rlbReconcileAction.trackChanges();
                                    rlbReconcileAction.get_items().remove(matchItem);
                                    rlbReconcileAction.commitChanges();
                                }
                            }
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
            <table id="tblReconAction" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record (F8)" OnClientClicking="rbGetRecord_OnClientClicking"
                                        AutoPostBack="false" Width="150px">
                                    </telerik:RadButton>
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbClearFilter" runat="server" Text="Clear Filter" OnClientClicking="rbClearFilter_OnClientClicking"
                                        AutoPostBack="false" Width="150px">
                                    </telerik:RadButton>
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbMatchCount" runat="server" Text="Count Matching Records"
                                        AutoPostBack="false" OnClientClicking="rbMatchCount_OnClientClicking" Width="150px">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tblReconcileAction" runat="server" width="100%" style="table-layout: fixed">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgReconcile" runat="server" AllowAutomaticUpdates="True" AllowPaging="True"
                                        PageSize="100" AllowSorting="True" AutoGenerateColumns="False" Width="100%" PagerStyle-AlwaysVisible="true"
                                        AllowFilteringByColumn="true" onkeydown="rgReconcile_gridKeyDown(event);">
                                        <GroupingSettings CaseSensitive="false" />
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" FrozenColumnsCount="6" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="rgReconcile_OnGridCreated" OnRowSelected="rgReconcile_OnRowSelected"
                                                OnBatchEditClosing="rgReconcile_OnBatchEditClosing" OnCommand="rgReconcile_OnCommand"
                                                OnRowDataBound="rgReconcile_OnRowDataBound" OnBatchEditOpened="rgReconcile_OnBatchEditOpened"
                                                OnBatchEditCellValueChanged="rgReconcile_OnBatchEditCellValueChanged" />
                                        </ClientSettings>
                                        <ValidationSettings ValidationGroup="vgReconcile" />
                                        <MasterTableView AllowMultiColumnSorting="True" DataKeyNames="bil_rec_dtl_id" ClientDataKeyNames="bil_rec_dtl_id, ssn, bil_rec_hdr_id, ecs_bill_date,user_action_status,action_resolver_comment,resolver_name,resolved_date,recon_comment"
                                            EditMode="Batch" PageSize="100" ShowFooter="true" CommandItemDisplay="Top">
                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                            <CommandItemTemplate>
                                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 20px; white-space: nowrap;">
                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                ToolTip="Save changes" OnClientClick="return ReconActionSaveChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="width: 75px; white-space: nowrap;">
                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ReconActionSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                        </td>
                                                        <td style="width: 20px; white-space: nowrap;">
                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                ToolTip="Cancel changes" OnClientClick="return ReconActionCancelChanges_OnClientClick(this)" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ReconActionCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="width: 63px; white-space: nowrap;">
                                                            <asp:Label ID="lblSelectedRow" runat="server" Text="Selected Row:" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 25px; white-space: nowrap;">
                                                            <asp:Label ID="lblRowNum" runat="server" SkinID="NoBold" Text="0"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    No records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridTemplateColumn AllowFiltering="false">
                                                    <ItemTemplate>
                                                        <asp:ImageButton ID="imgGrpAttach" runat="server" Height="15px" Width="15px" ToolTip="Grp Attachments"
                                                            ImageUrl="~/Picture/paper_clip.png" OnClientClick="return imgGrpAttach_OnClientClick(this);" />
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn AllowFiltering="false">
                                                    <ItemTemplate>
                                                        <asp:ImageButton ID="imgEmpAttach" runat="server" Height="15px" Width="15px" ToolTip="Emp Attachments"
                                                            ImageUrl="~/Picture/paper_clip.png" OnClientClick="return imgEmpAttach_OnClientClick(this);" />
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                    ReadOnly="true" DataType="System.String" HeaderText="Grp Num" SortExpression="grp_num"
                                                    UniqueName="grp_num" CurrentFilterFunction="StartsWith">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                            Width="95%" DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                            OnClientKeyPressing="OnClientKeyPressing" DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                            OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                                                            Filter="StartsWith" OnClientItemsRequested="radComboBox_OnClientItemsRequested"
                                                            ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px; vertical-align: top">
                                                                            <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="vertical-align: top">
                                                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                                                            </asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px; vertical-align: top">
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" style="vertical-align: top" >
                                                                       #= Attributes.name #     
                                                                    </td>                                               
                                                                </tr>
                                                           </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="~/wsReconciliation.asmx" Method="GetReconsGroups">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </FilterTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                                    ReadOnly="true" DataType="System.String" HeaderText="Carrier" SortExpression="pty_num"
                                                    UniqueName="pty_num" CurrentFilterFunction="StartsWith">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbCarrier" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                            Width="95%" DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                            OnClientKeyPressing="OnClientKeyPressing" DataTextField="pty_num" OnClientItemsRequesting="rcbCarrier_OnClientItemsRequesting"
                                                            Filter="StartsWith" OnClientItemsRequested="radComboBox_OnClientItemsRequested"
                                                            ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px; vertical-align: top">
                                                                            <asp:Label ID="lblPtyNum" runat="server" Text="Carrier">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left" style="vertical-align: top">
                                                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                                                            </asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px; vertical-align: top">
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" style="vertical-align: top" >
                                                                        #= Attributes.name #     
                                                                    </td>                                               
                                                                </tr>
                                                            </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="ReconciliationAction.aspx" Method="GetReconsCarrier">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </FilterTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField="ecs_bill_date" HeaderText="ECS Bill Dt" ReadOnly="true"
                                                    FilterControlWidth="80%" DataType="System.DateTime" PickerType="None" SortExpression="ecs_bill_date"
                                                    FilterDateFormat="MM-dd-yyyy" UniqueName="ecs_bill_date" CurrentFilterFunction="EqualTo">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridTemplateColumn DataField="last_name" FilterControlAltText="Filter last_name column"
                                                    DataType="System.String" HeaderText="Last Name" SortExpression="last_name" UniqueName="last_name"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <ItemTemplate>
                                                        <telerik:RadTextBox ID="rtbLastName" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" Width="120px" Height="20px">
                                                        </telerik:RadTextBox>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="first_name" FilterControlAltText="Filter first_name column"
                                                    HeaderText="First Name" SortExpression="first_name" UniqueName="first_name" DataType="System.String"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <ItemTemplate>
                                                        <telerik:RadTextBox ID="rtbFirstName" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" Width="120px" Height="20px">
                                                        </telerik:RadTextBox>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="140px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ecs_bill_amt" DataType="System.Decimal" FilterControlAltText="Filter ecs_bill_amt column"
                                                    HeaderText="Bill Amt" SortExpression="ecs_bill_amt" UniqueName="ecs_bill_amt"
                                                    ReadOnly="true" FilterControlWidth="75%" CurrentFilterFunction="EqualTo">
                                                    <ClientItemTemplate>
                                                    #=ecs_bill_amt#
                                                    </ClientItemTemplate>
                                                    <FooterTemplate>
                                                        <asp:Label ID="lblFooterEcsBillAmt" runat="server"></asp:Label>
                                                    </FooterTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                    <FooterStyle Font-Bold="true" HorizontalAlign="Right" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ecs_received_amt" DataType="System.Decimal"
                                                    FilterControlAltText="Filter ecs_received_amt column" HeaderText="Recd Amt" SortExpression="ecs_received_amt"
                                                    UniqueName="ecs_received_amt" ReadOnly="true" CurrentFilterFunction="EqualTo"
                                                    FilterControlWidth="75%">
                                                    <ClientItemTemplate>
                                                    #=ecs_received_amt#
                                                    </ClientItemTemplate>
                                                    <FooterTemplate>
                                                        <asp:Label ID="lblFooterEcsReceivedAmt" runat="server"></asp:Label>
                                                    </FooterTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                    <FooterStyle Font-Bold="true" HorizontalAlign="Right" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="carrier_payable_amt" DataType="System.Decimal"
                                                    ReadOnly="true" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter carrier_payable_amt column"
                                                    HeaderText="Payable Amt" SortExpression="carrier_payable_amt" UniqueName="carrier_payable_amt"
                                                    FilterControlWidth="75%">
                                                    <ClientItemTemplate>
                                                    #=carrier_payable_amt#
                                                    </ClientItemTemplate>
                                                    <FooterTemplate>
                                                        <asp:Label ID="lblFooterCarrierPayAmt" runat="server"></asp:Label>
                                                    </FooterTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                    <FooterStyle Font-Bold="true" HorizontalAlign="Right" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="action_resolver_comment" FilterControlAltText="Filter action_resolver_comment column"
                                                    HeaderText="Resolver Comment" SortExpression="action_resolver_comment" UniqueName="action_resolver_comment"
                                                    DataType="System.String" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbResolverCmt" runat="server" MaxLength="4000" TextMode="MultiLine"
                                                            Style="text-transform: uppercase" Width="96%" TabIndex="1" onkeydown="rtbResolverCmt_onkeyDown(this, event);">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblMandResolverCmt" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvResolverCmt" runat="server" Display="Dynamic"
                                                            Enabled="false" ForeColor="Red" ControlToValidate="rtbResolverCmt" ErrorMessage="<br/>Please enter Resolver Comment"
                                                            ValidationGroup="vgReconcile"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:LinkButton ID="lnkbViewComment" runat="server" ForeColor="Blue" Style="text-transform: uppercase;"
                                                            OnClientClick="return lnkbViewComment_OnClientClick(this);"></asp:LinkButton>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="400px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="400px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="user_action_status" FilterControlAltText="Filter user_action_status column"
                                                    HeaderText="Status" SortExpression="user_action_status" UniqueName="user_action_status"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblActionStatus" runat="server" SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbStatus" runat="server" MarkFirstMatch="True" Width="90%"
                                                            onkeydown="rcbStatus_onkeyDown(this, event);" Filter="StartsWith" TabIndex="2"
                                                            OnClientSelectedIndexChanging="rcbStatus_OnClientSelectedIndexChanging" OnClientDropDownClosing="rcbStatus_OnClientDropDownClosing"
                                                            OnClientDropDownOpening="rcbStatus_OnClientDropDownOpening">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="NONE" Value="NONE" Enabled="false" />
                                                                <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                                                <telerik:RadComboBoxItem runat="server" Text="RESOLVED" Value="RESOLVED" />
                                                                <telerik:RadComboBoxItem runat="server" Text="INCOMPLETE" Value="INCOMPLETE" />
                                                                <telerik:RadComboBoxItem runat="server" Text="PENDING" Value="PENDING" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CANCEL" Value="CANCEL" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblMandActionStatus" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvStatus" runat="server" Display="Dynamic" ForeColor="Red"
                                                            ControlToValidate="rcbStatus" ErrorMessage="Please select Status" ValidationGroup="vgReconcile"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="160px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="resolver_name" FilterControlAltText="Filter resolver_name column"
                                                    HeaderText="Resolver Name" SortExpression="resolver_name" UniqueName="resolver_name"
                                                    ReadOnly="true" DataType="System.String" CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="180px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField="resolved_date" HeaderText="Resolution Date"
                                                    ReadOnly="true" FilterControlWidth="75%" DataType="System.DateTime" PickerType="None"
                                                    SortExpression="resolved_date" FilterDateFormat="MM-dd-yyyy" UniqueName="resolved_date"
                                                    CurrentFilterFunction="EqualTo">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn DataField="bil_rec_chg_code" FilterControlAltText="Filter bil_rec_chg_code column"
                                                    HeaderText="Chg Reason" SortExpression="bil_rec_chg_code" UniqueName="bil_rec_chg_code"
                                                    ReadOnly="true" CurrentFilterFunction="StartsWith" DataType="System.String" FilterControlWidth="75%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="recon_comment" FilterControlAltText="Filter recon_comment column"
                                                    HeaderText="Recon Comment" SortExpression="recon_comment" UniqueName="recon_comment"
                                                    CurrentFilterFunction="StartsWith" DataType="System.String" FilterControlWidth="80%">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblReconComment" runat="server" SkinID="NoBold" Style="display: none; visibility: hidden"></asp:Label>
                                                        <asp:LinkButton ID="lnkbViewReconComment" runat="server" ForeColor="Blue" OnClientClick="return lnkbViewReconComment_OnClientClick(this);"></asp:LinkButton>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="ssn" FilterControlAltText="Filter ssn column"
                                                    ReadOnly="true" HeaderText="SSN" SortExpression="ssn" UniqueName="ssn" DataType="System.String"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ecs_plan_type" FilterControlAltText="Filter ecs_plan_type column"
                                                    HeaderText="Plan Type" SortExpression="ecs_plan_type" UniqueName="ecs_plan_type"
                                                    ReadOnly="true" DataType="System.String" CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ecs_coverage" FilterControlAltText="Filter ecs_coverage column"
                                                    HeaderText="Coverage" SortExpression="ecs_coverage" UniqueName="ecs_coverage"
                                                    ReadOnly="true" DataType="System.String" CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="ecs_cobra_flag" FilterControlAltText="Filter ecs_cobra_flag column"
                                                    HeaderText="Cobra?" SortExpression="ecs_cobra_flag" UniqueName="ecs_cobra_flag"
                                                    DataType="System.String">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbCobraFlag" runat="server" Width="85%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ecs_cobra_flag").CurrentFilterValue %>'
                                                            OnClientKeyPressing="OnClientKeyPressing" AutoPostBack="false" Filter="StartsWith"
                                                            MarkFirstMatch="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </FilterTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="CbCobraFlg" runat="server" Enabled="false" />
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="80px"
                                                        Wrap="true" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn DataField="ecs_bill_type" FilterControlAltText="Filter ecs_bill_type column"
                                                    HeaderText="Bill Type" SortExpression="ecs_bill_type" UniqueName="ecs_bill_type"
                                                    ReadOnly="true" DataType="System.String" CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField="ecs_bill_period_from" HeaderText="Bill from"
                                                    ReadOnly="true" FilterControlWidth="75%" DataType="System.DateTime" PickerType="None"
                                                    SortExpression="ecs_bill_period_from" FilterDateFormat="MM-dd-yyyy" UniqueName="ecs_bill_period_from"
                                                    CurrentFilterFunction="EqualTo">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn DataField="ecs_bill_period_upto" HeaderText="Bill upto"
                                                    ReadOnly="true" FilterControlWidth="75%" DataType="System.DateTime" PickerType="None"
                                                    SortExpression="ecs_bill_period_upto" FilterDateFormat="MM-dd-yyyy" UniqueName="ecs_bill_period_upto"
                                                    CurrentFilterFunction="EqualTo">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn DataField="user_record_action" FilterControlAltText="Filter user_record_action column"
                                                    HeaderText="Record Type" SortExpression="user_record_action" UniqueName="user_record_action"
                                                    ReadOnly="true" DataType="System.String" CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="grp_name" FilterControlAltText="Filter grp_name column"
                                                    ReadOnly="true" HeaderText="Group" SortExpression="grp_name" UniqueName="grp_name"
                                                    DataType="System.String" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="270px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="270px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField="ecs_paid_date" HeaderText="Paid Dt" ReadOnly="true"
                                                    FilterControlWidth="75%" DataType="System.DateTime" PickerType="None" SortExpression="ecs_paid_date"
                                                    FilterDateFormat="MM-dd-yyyy" UniqueName="ecs_paid_date" CurrentFilterFunction="EqualTo">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn DataField="reconStatus" FilterControlAltText="Filter reconStatus column"
                                                    ReadOnly="true" HeaderText="Recon Status" SortExpression="reconStatus" UniqueName="reconStatus"
                                                    DataType="System.String" CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="carrier_policy_num" FilterControlAltText="Filter carrier_policy_num column"
                                                    HeaderText="Policy" SortExpression="carrier_policy_num" UniqueName="carrier_policy_num"
                                                    ReadOnly="true" DataType="System.String" CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="carrier_bill_num" FilterControlAltText="Filter carrier_bill_num column"
                                                    HeaderText="Carrier Bill" SortExpression="carrier_bill_num" UniqueName="carrier_bill_num"
                                                    ReadOnly="true" DataType="System.String" CurrentFilterFunction="StartsWith" FilterControlWidth="75%">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField="carrier_bill_date" HeaderText="Carr Bill Dt"
                                                    ReadOnly="true" FilterControlWidth="75%" DataType="System.DateTime" PickerType="None"
                                                    SortExpression="carrier_bill_date" FilterDateFormat="MM-dd-yyyy" UniqueName="carrier_bill_date"
                                                    CurrentFilterFunction="EqualTo">
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                </telerik:GridDateTimeColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <telerik:RadListBox ID="rlbReconcileAction" runat="server" Style="display: none;">
                                    </telerik:RadListBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadButton ID="rbEligibility" runat="server" Text="Eligibility" OnClientClicking="rbEligibility_OnClientClicking"
                            AutoPostBack="false" Width="90px">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbCarrierBills" runat="server" Text="Carrier Bills" OnClientClicking="rbCarrierBills_OnClientClicking"
                            AutoPostBack="false" Width="90px">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbViewBill" runat="server" Text="View Bill" AutoPostBack="false"
                            Width="90px" OnClientClicking="rbViewBill_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfPtyId" runat="server" />
                        <asp:HiddenField ID="hfReportName" runat="server" />
                        <asp:HiddenField ID="hfGroupNum" runat="server" />
                        <asp:HiddenField ID="hfGroupID" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwReconComment" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close" Title="Resolver Comment">
                            <ContentTemplate>
                                <table id="tblReconComment" runat="server" width="650px">
                                    <tr>
                                        <td runat="server" style="padding-left: 10px">
                                            <asp:Label ID="lblReComment" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <div id="divAttah" runat="server">
                <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
            </div>
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none">
            </telerik:RadButton>
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        </div>
    </form>
</body>
</html>
