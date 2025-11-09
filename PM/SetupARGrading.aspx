<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupARGrading.aspx.vb"
    Inherits="PM_SetupARGrading" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmW2Prints" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpSetupARGrading" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramSetupARGrading" runat="server">
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbSetupARGrading" runat="server">
        <script type="text/javascript">
            var ARResponseWeightXML;

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                $find("<%= rgARCategoryGoals.ClientID %>").get_masterTableView().hideFilterItem();
                $telerik.findElement($find("<%= rgARCategoryGoals.ClientID %>").get_element(), "lbARCategoriesClearFilter").style.display = "none";
                $telerik.findElement($find("<%= rgARCategoryGoals.ClientID %>").get_element(), "lbARCategoriesShowHideFilter").innerHTML = "Show Filter";
                BindARCategoryGoals();
            }

            // Redirect to WelcomeScreen
            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            // Assign Grid Height
            var decideHt;
            function rgARCategoryGoals_OnGridCreated(sender, args) {
                var browserWinHeight;
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                }
                else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }
                var scrollarea = $find("<%= rgARCategoryGoals.ClientID %>").GridDataDiv;
                var dataHeight = $find("<%= rgARCategoryGoals.ClientID %>").get_masterTableView().get_element().clientHeight;
                browserWinHeight = browserWinHeight - 150
                var decideHt = browserWinHeight * 0.9;
                if (decideHt < 50)
                    decideHt = 50;

                if (scrollarea != null) {

                    if (decideHt > dataHeight) {

                        scrollarea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgARCategoryGoals.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgARCategoryGoals.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"
                    }
                    else {
                        scrollarea.style.height = decideHt + "px";
                        $find("<%= rgARCategoryGoals.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgARCategoryGoals.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    //                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    //                        scrollarea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    //                    }
                }

            }

            function rtsSetupArGrading_OnClientTabSelecting(sender, args) {
                var GridrgARCategoryGoalsHasChanges = $find("<%=rgARCategoryGoals.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgARCategoryGoals.ClientID %>").get_masterTableView());
                var GridrgARResponseWeightHasChanges = $find("<%=rgARResponseWeight.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgARResponseWeight.ClientID %>").get_masterTableView());
                var GridrgAllocationCodeWeightHasChanges = $find("<%=rgAllocationCodeWeight.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAllocationCodeWeight.ClientID %>").get_masterTableView());
                if ((GridrgARCategoryGoalsHasChanges || GridrgARResponseWeightHasChanges || GridrgAllocationCodeWeightHasChanges) == true) {
                    alert("Please save or Cancel Changes");
                    args.set_cancel(true);
                }
            }

            function rtsSetupArGrading_OnClientTabSelected(sender, args) {
                var SelTab = sender.get_selectedTab().get_value();
                if (SelTab == "ARCategoryGoals") {
                    BindARCategoryGoals();
                }
                else if (SelTab == "ARResponseWeight") {
                    $find("<%= rgARResponseWeight.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgARResponseWeight.ClientID %>").get_element(), "lbARResponseWeightClearFilter").style.display = "none";
                    $telerik.findElement($find("<%= rgARResponseWeight.ClientID %>").get_element(), "lbARResponseWeightShowHideFilter").innerHTML = "Show Filter";
                    BindARResponseWeight();
                }
                else if (SelTab == "AllocationCodeWeight") {
                    $find("<%= rgAllocationCodeWeight.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgAllocationCodeWeight.ClientID %>").get_element(), "lbAllocationCodeWeightClearFilter").style.display = "none";
                    $telerik.findElement($find("<%= rgAllocationCodeWeight.ClientID %>").get_element(), "lbAllocationCodeWeightShowHideFilter").innerHTML = "Show Filter";
                    BindAllocationCodeWeight();
                }

                return false;
            }

            function SetUpARGrading_OnkeyDown(e) {
                if (e.keyCode == 119) {
                    $telerik.findElement($find("<%= rgARCategoryGoals.ClientID %>").get_element(), "lnkGetRecord").click();
                }
                return false;
            }


            // AR Category Goals Grid Starts //

            function rgARCategoryGoals_OnCommand(sender, args) {
                args.set_cancel(true)
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                    BindARCategoryGoals();
                }

            }

            function BindARCategoryGoals() {
                $find('<%= ralpSetupARGrading.ClientID %>').show('<%= tblSetupARGrading.ClientID %>');
                var rgARCategoryGoals = $find("<%= rgARCategoryGoals.ClientID%>").get_masterTableView();
                var FilterExp = getFilterExpressionARCategoryGoals();
                var ARCategoryGoals_HasChanges = $find("<%=rgARCategoryGoals.ClientID%>").get_batchEditingManager().hasChanges($find("<%=rgARCategoryGoals.ClientID%>").get_masterTableView());
                if (ARCategoryGoals_HasChanges == true) {
                    ClearARCategoriesBatchEditChanges($find("<%= rgARCategoryGoals.ClientID%>"));
                    DeleteNegativeIndexItem($find("<%= rgARCategoryGoals.ClientID%>"));
                }
                ClearARCategoriesBatchEditChanges($find("<%= rgARCategoryGoals.ClientID%>"));
                DeleteNegativeIndexItem($find("<%= rgARCategoryGoals.ClientID%>"));
                PageMethods.GetARCategoryGoals(rgARCategoryGoals.get_currentPageIndex(), rgARCategoryGoals.get_pageSize(), rgARCategoryGoals.get_sortExpressions().toString(),
                             FilterExp, GetARCategoryGoalsSuccess, GetARCategoryGoalsFailure);
                return false;
            }

            function GetARCategoryGoalsSuccess(Result) {
                var rgARCategoryGoals = $find("<%= rgARCategoryGoals.ClientID%>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsg == "SUCCESS") {
                        rgARCategoryGoals.set_virtualItemCount(Result[0].RowCount);
                        rgARCategoryGoals.set_dataSource(Result)
                        rgARCategoryGoals.clearSelectedItems();
                        rgARCategoryGoals.dataBind();
                        rgARCategoryGoals_OnGridCreated($find("<%= rgARCategoryGoals.ClientID%>"), '');
                        if (rgARCategoryGoals.get_selectedItems().length == 0)
                            rgARCategoryGoals.selectItem(rgARCategoryGoals.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(Result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyARCategoryGoals();
                }
                ClearARCategoriesBatchEditChanges($find("<%= rgARCategoryGoals.ClientID%>"));
                $find('<%= ralpSetupARGrading.ClientID %>').hide('<%= tblSetupARGrading.ClientID %>');
            }


            function GetARCategoryGoalsFailure(Result) {
                alert(Result.get_message());
                $find('<%= ralpSetupARGrading.ClientID %>').hide('<%= tblSetupARGrading.ClientID %>');
            }

            function BindEmptyARCategoryGoals() {
                var rgARCategoryGoals = $find("<%= rgARCategoryGoals.ClientID %>").get_masterTableView();
                rgARCategoryGoals.clearSelectedItems();
                rgARCategoryGoals.set_virtualItemCount(0);
                rgARCategoryGoals.set_dataSource(new Array());
                rgARCategoryGoals.dataBind();
                rgARCategoryGoals_OnGridCreated($find("<%= rgARCategoryGoals.ClientID %>"), '');
                return false;
            }


            function getFilterExpressionARCategoryGoals() {
                var FilterExpressionQuery = "";
                var l_filterExpression = "";
                var rgARCategoryGoals = $find("<%= rgARCategoryGoals.ClientID%>");
                var FilterRow = $telerik.$(rgARCategoryGoals.get_element()).find(".rgFilterRow");
                if (FilterRow.length >= 1) {
                    var description = $telerik.findElement(FilterRow[0], "description");
                    var ar_rpt_daily_wrk_goal = $telerik.findElement(FilterRow[0], "ar_rpt_daily_wrk_goal");
                    var ar_rpt_goal_age = $telerik.findElement(FilterRow[0], "ar_rpt_goal_age");
                    var category_code = $telerik.findElement(FilterRow[0], "category_code");


                    if (description.value != "") {
                        FilterExpressionQuery = getFilterARSetupGrading("description", description.value, rgARCategoryGoals.get_masterTableView().getColumnByUniqueName("description").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (ar_rpt_daily_wrk_goal.value != "") {
                        FilterExpressionQuery = getFilterARSetupGrading("ar_rpt_daily_wrk_goal", ar_rpt_daily_wrk_goal.value, rgARCategoryGoals.get_masterTableView().getColumnByUniqueName("ar_rpt_daily_wrk_goal").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (ar_rpt_goal_age.value != "") {
                        FilterExpressionQuery = getFilterARSetupGrading("ar_rpt_goal_age", ar_rpt_goal_age.value, rgARCategoryGoals.get_masterTableView().getColumnByUniqueName("ar_rpt_goal_age").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (category_code.value != "") {
                        FilterExpressionQuery = getFilterARSetupGrading("category_code", category_code.value, rgARCategoryGoals.get_masterTableView().getColumnByUniqueName("category_code").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    return l_filterExpression;
                }
                else
                    return l_filterExpression;
            }




            function getFilterARSetupGrading(fieldName, FieldValue, filterFunction) {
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
                            FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, new Date(strExpression[0]).format("dd-MMM-yy"), new Date(strExpression[1]).format("dd-MMM-yy"));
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

            function rbGetARCategoryGoals_OnClientClick(sender) {
                BindARCategoryGoals();
                return false;
            }


            function lnkShowHideFilterARCategories_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgARCategoryGoals.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgARCategoryGoals.ClientID %>").get_element(), "lbARCategoriesClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgARCategoryGoals.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgARCategoryGoals.ClientID %>").get_element(), "lbARCategoriesClearFilter").style.display = "none";
                    clearARCategoriesFilter();
                }
                return false;
            }


            function clearARCategoriesFilter() {
                var rgARCategoryGoals = $find("<%= rgARCategoryGoals.ClientID %>");
                var filterRow = $telerik.$(rgARCategoryGoals.get_element()).find(".rgFilterRow");
                var description = $telerik.findElement(filterRow[0], "description");
                var category_code = $telerik.findElement(filterRow[0], "category_code");
                var ar_rpt_daily_wrk_goal = $telerik.findElement(filterRow[0], "ar_rpt_daily_wrk_goal");
                var ar_rpt_goal_age = $telerik.findElement(filterRow[0], "ar_rpt_goal_age");

                $find("<%= rgARCategoryGoals.ClientID %>").get_masterTableView().get_filterExpressions().clear();

                description.value = "";
                category_code.value = "";
                ar_rpt_daily_wrk_goal.value = "";
                ar_rpt_goal_age.value = "";

                BindARCategoryGoals();
            }

            function lbARCategoriesClearFilter_OnClientClick(sender) {
                clearARCategoriesFilter();
                return false;
            }

            function imgRefreshARCategories_OnClientClick(sender) {
                var GridARCategoriesHasChanges = $find("<%=rgARCategoryGoals.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgARCategoryGoals.ClientID %>").get_masterTableView());
                if (GridARCategoriesHasChanges == false) {
                    BindARCategoryGoals();
                }
                else {
                    alert("Please save or cancel changes")
                }
                return false;
            }

            // Batch Edit Only Update Starts AR Category Goals //

            function rgARCategoryGoals_OnRowDataBound(sender, args) {

            }

            function rgARCategoryGoals_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_columnUniqueName() == "ar_rpt_daily_wrk_goal" || args.get_columnUniqueName() == "ar_rpt_goal_age") {
                    var dataItem = args.get_row().control;
                    var pm_ar_cat_id = dataItem.getDataKeyValue("pm_ar_cat_id");
                    var old_ar_rpt_daily_wrk_goal = dataItem.getDataKeyValue("ar_rpt_daily_wrk_goal");
                    var old_ar_rpt_goal_age = dataItem.getDataKeyValue("ar_rpt_goal_age");
                    if (args.get_columnUniqueName() == "ar_rpt_daily_wrk_goal") {
                        var ar_rpt_daily_wrk_goal = args.get_editorValue();
                        var ar_rpt_goal_age = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ar_rpt_goal_age"));
                    }
                    if (args.get_columnUniqueName() == "ar_rpt_goal_age") {
                        var ar_rpt_daily_wrk_goal = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ar_rpt_daily_wrk_goal"));
                        var ar_rpt_goal_age = args.get_editorValue();
                    }

                    var rlbARCategories = $find("<%= rlbARCategories.ClientID%>");
                    var matchItem = rlbARCategories.findItemByValue(pm_ar_cat_id);
                    if (matchItem == null) {
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        item.set_text(ar_rpt_daily_wrk_goal + "|" + ar_rpt_goal_age);
                        item.set_value(pm_ar_cat_id);
                        rlbARCategories.trackChanges();
                        rlbARCategories.get_items().add(item);
                        rlbARCategories.commitChanges();
                    }
                    else {
                        if (ar_rpt_daily_wrk_goal != old_ar_rpt_daily_wrk_goal || ar_rpt_goal_age != old_ar_rpt_goal_age) {
                            matchItem.set_text(ar_rpt_daily_wrk_goal + "|" + ar_rpt_goal_age);
                        }
                        else {
                            rlbARCategories.trackChanges();
                            rlbARCategories.get_items().remove(matchItem);
                            rlbARCategories.commitChanges();
                        }
                    }
                }
            }


            function rgARCategoryGoals_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "ar_rpt_goal_age") {
                    rgARCategoryGoals_OnGridCreated($find("<%= rgARCategoryGoals.ClientID%>"), '');
                }
            }

            function ARCategoriesUserSaveChanges_OnclientClick(sender, args) {
                ARCategoriesGoalXML = "";
                var rgARCategoryGoalsHasChanges = $find("<%= rgARCategoryGoals.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgARCategoryGoals.ClientID%>").get_masterTableView());
                if (rgARCategoryGoalsHasChanges == true) {
                    var rlbARCategories = $find("<%= rlbARCategories.ClientID%>");
                    var ListBoxItemCount = rlbARCategories.get_items().get_count();
                    if (ListBoxItemCount > 0) {
                        for (var ListItemIndex = 0; ListItemIndex < ListBoxItemCount; ListItemIndex++) {
                            var item = rlbARCategories.getItem(ListItemIndex);
                            ARCategoriesXMLFormat(item.get_value(), item.get_text().split("|")[1], item.get_text().split("|")[0], "UPDATE");
                        }
                    }
                    var rlbARCategories = $find("<%= rlbARCategories.ClientID%>").get_items();
                    PageMethods.ManageARCategories("<ar_category>" + ARCategoriesGoalXML + "</ar_category>", ManageARCategoriesSuccess, ManageARCategoriesFailure);
                }
                else {
                    alert("No changes to save")
                }
                return false;
            }

            function ARCategoriesXMLFormat(pm_ar_cat_id, ar_rpt_goal_age, ar_rpt_daily_wrk_goal) {
                ARCategoriesGoalXML = ARCategoriesGoalXML + "<ar_cat_rec><pm_ar_cat_id>" + pm_ar_cat_id + "</pm_ar_cat_id>"
                ARCategoriesGoalXML = ARCategoriesGoalXML + "<ar_rpt_daily_wrk_goal>" + ar_rpt_daily_wrk_goal + "</ar_rpt_daily_wrk_goal>";
                ARCategoriesGoalXML = ARCategoriesGoalXML + "<ar_rpt_goal_age>" + ar_rpt_goal_age + "</ar_rpt_goal_age></ar_cat_rec>";
            }


            function ManageARCategoriesSuccess(result) {
                if (result.split("|")[0] != "SUCCESS") {
                    alert(result.split("|")[1]);
                }
                else {
                    ClearARCategoriesBatchEditChanges($find("<%= rgARCategoryGoals.ClientID %>"));
                    BindARCategoryGoals();
                }
            }

            function ManageARCategoriesFailure(result) {
                alert(result.get_message());
            }

            function ClearARCategoriesBatchEditChanges(sender) {
                $find("<%= rlbARCategories.ClientId %>").get_items().clear();
                BatchXML = "";
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }


            function ARCategoriesUserCancelChanges_OnClientClick(sender) {
                var rgARCategoryGoals = $find("<%= rgARCategoryGoals.ClientID%>");
                var GridHasChanges = rgARCategoryGoals.get_batchEditingManager().hasChanges(rgARCategoryGoals.get_masterTableView());
                if (GridHasChanges == true) {
                    if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                        return false;
                    }
                }
                ClearARCategoriesBatchEditChanges($find("<%= rgARCategoryGoals.ClientID %>"));
                DeleteNegativeIndexItem($find("<%= rgARCategoryGoals.ClientID %>"));
                BindARCategoryGoals();
                return false;
            }

            function DeleteNegativeIndexItem(sender) {
                var masterTableView = sender.get_masterTableView();
                var itemCount = masterTableView.get_dataItems().length;
                if (itemCount > 0) {
                    for (var itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                        }
                        else
                            break;
                    }
                }
            }
            // Batch Edit Ends for AR Category Goals // 


            // AR Category Goals Grid Ends //

            // AR Response Weight Tab Starts   //

            function rgARResponseWeight_OnGridCreated(sender, args) {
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

                browserWinHeight = browserWinHeight - 170;
                var decideHt = browserWinHeight * 0.9;
                var scrollarea = $find("<%= rgARResponseWeight.ClientID %>").GridDataDiv;
                var dataHeight = $find("<%= rgARResponseWeight.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (decideHt < 50)
                    decideHt = 50;

                if (scrollarea != null) {

                    if (decideHt > dataHeight) {
                        scrollarea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgARResponseWeight.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgARResponseWeight.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"
                    }
                    else {
                        scrollarea.style.height = decideHt + "px";
                        $find("<%= rgARResponseWeight.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgARResponseWeight.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }




            function BindARResponseWeight() {
                $find('<%= ralpSetupARGrading.ClientID %>').show('<%= tblSetupARGrading.ClientID %>');
                var rgARResponseWeight = $find("<%= rgARResponseWeight.ClientID%>").get_masterTableView();
                var FilterExp = getFilterARResponseWeight();
                ClearARResponseWeightBatchEditChanges($find("<%= rgARResponseWeight.ClientID%>"));
                PageMethods.GetARResponseWeight(rgARResponseWeight.get_currentPageIndex(), rgARResponseWeight.get_pageSize(), rgARResponseWeight.get_sortExpressions().toString(),
                     FilterExp, GetARResponseWeightSuccess, GetARResponseWeightFailure);
                return false;
            }

            function GetARResponseWeightSuccess(Result) {
                var rgARResponseWeight = $find("<%= rgARResponseWeight.ClientID%>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsgARRes == "SUCCESS") {
                        rgARResponseWeight.set_virtualItemCount(Result[0].RowCountARRes);
                        rgARResponseWeight.set_dataSource(Result)
                        rgARResponseWeight.clearSelectedItems();
                        rgARResponseWeight.dataBind();
                        rgARResponseWeight_OnGridCreated($find("<%= rgARResponseWeight.ClientID%>"), '');
                        if (rgARResponseWeight.get_selectedItems().length == 0)
                            rgARResponseWeight.selectItem(rgARResponseWeight.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(Result[0].ErrMsgARRes)
                    }
                }
                else {
                    BindEmptyARResponseWeight();
                }
                ClearARResponseWeightBatchEditChanges($find("<%= rgARResponseWeight.ClientID%>"));
                $find('<%= ralpSetupARGrading.ClientID %>').hide('<%= tblSetupARGrading.ClientID %>');
            }


            function GetARResponseWeightFailure(Result) {
                alert(Result.get_message());
                $find('<%= ralpSetupARGrading.ClientID %>').hide('<%= tblSetupARGrading.ClientID %>');
            }


            function BindEmptyARResponseWeight() {
                var rgARResponseWeight = $find("<%= rgARResponseWeight.ClientID %>").get_masterTableView();
                rgARResponseWeight.clearSelectedItems();
                rgARResponseWeight.set_virtualItemCount(0);
                rgARResponseWeight.set_dataSource(new Array());
                rgARResponseWeight.dataBind();
                rgARResponseWeight_OnGridCreated($find("<%= rgARResponseWeight.ClientID %>"), '');
                return false;
            }

            function getFilterARResponseWeight() {
                var FilterExpressionQuery = "";
                var l_filterExpression = "";
                var rgARResponseWeight = $find("<%= rgARResponseWeight.ClientID%>");
                var FilterRow = $telerik.$(rgARResponseWeight.get_element()).find(".rgFilterRow");
                var rcbNegativeResponse = $telerik.findControl(FilterRow[0], "rcbNegativeResponse");
                if (FilterRow.length >= 1) {
                    var ar_category = $telerik.findElement(FilterRow[0], "ar_category");
                    var response = $telerik.findElement(FilterRow[0], "response");
                    var ar_rpt_resp_weight = $telerik.findElement(FilterRow[0], "ar_rpt_resp_weight");
                    var ar_rpt_neg_resp = $telerik.findElement(FilterRow[0], "ar_rpt_neg_resp");

                    if (ar_category.value != "") {
                        FilterExpressionQuery = getFilterARSetupGrading("ar_category", ar_category.value, rgARResponseWeight.get_masterTableView().getColumnByUniqueName("ar_category").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (response.value != "") {
                        FilterExpressionQuery = getFilterARSetupGrading("response", response.value, rgARResponseWeight.get_masterTableView().getColumnByUniqueName("response").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (rcbNegativeResponse.get_value() != "") {
                        var FilterFunction = "";
                        if (rcbNegativeResponse.get_value() == "All") {
                            FilterFunction = "NoFilter";
                        }
                        else {
                            FilterFunction = "EqualTo";
                        }
                        FilterExpressionQuery = getFilterARSetupGrading("ar_rpt_neg_resp", rcbNegativeResponse.get_value(), FilterFunction);
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (ar_rpt_resp_weight.value != "") {
                        FilterExpressionQuery = getFilterARSetupGrading("ar_rpt_resp_weight", ar_rpt_resp_weight.value, rgARResponseWeight.get_masterTableView().getColumnByUniqueName("ar_rpt_resp_weight").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    return l_filterExpression;
                }
                else
                    return l_filterExpression;
            }

            function rgARResponseWeight_Oncommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                    BindARResponseWeight();
                }
            }

            function lnkShowHideFilterARResponseWeight_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    sender.innerHTML = "Hide Filter";
                    $find("<%= rgARResponseWeight.ClientID %>").get_masterTableView().showFilterItem();
                    $telerik.findElement($find("<%= rgARResponseWeight.ClientID %>").get_element(), "lbARResponseWeightClearFilter").style.display = "";
                }
                else {
                    sender.innerHTML = "Show Filter";
                    $find("<%= rgARResponseWeight.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgARResponseWeight.ClientID %>").get_element(), "lbARResponseWeightClearFilter").style.display = "none";
                    clearARResponseWeightFilter();
                }
                return false;
            }

            function clearARResponseWeightFilter() {
                var rgARResponseWeight = $find("<%= rgARResponseWeight.ClientID %>");
                var filterRow = $telerik.$(rgARResponseWeight.get_element()).find(".rgFilterRow");
                var ar_category = $telerik.findElement(filterRow[0], "ar_category");
                var response = $telerik.findElement(filterRow[0], "response");
                var ar_rpt_resp_weight = $telerik.findElement(filterRow[0], "ar_rpt_resp_weight");

                $find("<%= rgARCategoryGoals.ClientID %>").get_masterTableView().get_filterExpressions().clear();

                ar_category.value = "";
                response.value = "";
                ar_rpt_resp_weight.value = "";

                var rcbNegativeResponse = $telerik.findControl(filterRow[0], "rcbNegativeResponse");
                if (rcbNegativeResponse.get_value() != "All") {
                    rcbNegativeResponse.findItemByText("All").select();
                }


                BindARResponseWeight();
                return false;
            }

            function lbARResponseWeightClearFilter_OnClientClick(sender) {
                clearARResponseWeightFilter();
                return false;
            }

            function imgRefreshARResponseWeight_OnClientClick(sender) {
                var GridARResponseWeightHasChanges = $find("<%=rgARResponseWeight.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgARResponseWeight.ClientID %>").get_masterTableView());
                if (GridARResponseWeightHasChanges == false) {
                    BindARResponseWeight();
                }
                else {
                    alert("Please save or cancel changes")
                }
                return false;
            }

            function rgARResponseWeight_OnRowDataBound(sender, args) {
                var ar_rpt_neg_resp = args.get_dataItem()["ar_rpt_neg_resp"];
                var cbResponseWeight = args.get_item().findElement("cbResponseWeight");
                if (cbResponseWeight != null) {
                    if (ar_rpt_neg_resp == "Y") {
                        cbResponseWeight.checked = true;
                    }
                    else {
                        cbResponseWeight.checked = false;
                    }
                }
            }

            function rbGetARResponseWeight_OnClientClick(sender) {
                BindARResponseWeight();
                return false;
            }


            function ARResponseWeight_OnkeyDown(e) {
                if (e.keyCode == 119) {
                    $telerik.findElement($find("<%= rgARResponseWeight.ClientID %>").get_element(), "lnkARResponseWeightGetRecord").click();
                }
                return false;
            }

            /// Batch Edit for AR Response Weight Starts ///

            function rgARResponseWeight_OnBatchEditOpened(sender, args) {
                if (args.get_columnUniqueName() == "ar_rpt_neg_resp") {
                    if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                        var element = document.createElement("input");
                        element.setAttribute("type", "checkbox");
                        element.setAttribute("disabled", "true");
                        element.style.textAlign = "center";
                        args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                        args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                    }
                }
            }

            function rgARResponseWeight_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_columnUniqueName() == "ar_rpt_resp_weight" || args.get_columnUniqueName() == "ar_rpt_neg_resp") {
                    var dataItem = args.get_row().control;
                    var ar_resp_id = dataItem.getDataKeyValue("ar_resp_id");
                    var old_ar_rpt_resp_weight = dataItem.getDataKeyValue("ar_rpt_resp_weight");
                    var old_ar_rpt_neg_resp = dataItem.getDataKeyValue("ar_rpt_neg_resp");
                    if (args.get_columnUniqueName() == "ar_rpt_resp_weight") {
                        var new_ar_rpt_resp_weight = args.get_editorValue();
                        if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ar_rpt_neg_resp")) == true) {
                            var new_ar_rpt_neg_resp = "Y";
                        }
                        else {
                            new_ar_rpt_neg_resp = "N";
                        }
                    }
                    if (args.get_columnUniqueName() == "ar_rpt_neg_resp") {
                        var new_ar_rpt_neg_resp;
                        if (args.get_editorValue() == true)
                            new_ar_rpt_neg_resp = "Y";
                        else
                            new_ar_rpt_neg_resp = "N";
                        new_ar_rpt_resp_weight = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "ar_rpt_resp_weight"));
                    }
                    var rlbARResponseWeight = $find("<%= rlbARResponseWeight.ClientID%>");
                    var matchItem = rlbARResponseWeight.findItemByValue(ar_resp_id);
                    if (matchItem == null) {
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        item.set_text(new_ar_rpt_resp_weight + "|" + new_ar_rpt_neg_resp);
                        item.set_value(ar_resp_id);
                        rlbARResponseWeight.trackChanges();
                        rlbARResponseWeight.get_items().add(item);
                        rlbARResponseWeight.commitChanges();
                    }
                    else {
                        if (old_ar_rpt_resp_weight != new_ar_rpt_resp_weight || old_ar_rpt_neg_resp != new_ar_rpt_neg_resp) {
                            matchItem.set_text(new_ar_rpt_resp_weight + "|" + new_ar_rpt_neg_resp);
                        }
                        else {
                            rlbARResponseWeight.trackChanges();
                            rlbARResponseWeight.get_items().remove(matchItem);
                            rlbARResponseWeight.commitChanges();
                        }
                    }
                }
            }

            function rgARResponseWeight_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "ar_rpt_neg_resp") {
                    rgARCategoryGoals_OnGridCreated($find("<%= rgARResponseWeight.ClientID %>"), '');
                }
            }

            function ARResponseWeightUserSaveChanges_OnClientClick(sender) {
                ARResponseWeightXML = "";
                var rgARResponseWeightHasChanges = $find("<%= rgARResponseWeight.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgARResponseWeight.ClientID%>").get_masterTableView());
                if (rgARResponseWeightHasChanges == true) {
                    var rlbARResponseWeight = $find("<%= rlbARResponseWeight.ClientID%>");
                    var ListBoxItemCount = rlbARResponseWeight.get_items().get_count();
                    if (ListBoxItemCount > 0) {
                        for (var ListItemIndex = 0; ListItemIndex < ListBoxItemCount; ListItemIndex++) {
                            var item = rlbARResponseWeight.getItem(ListItemIndex)
                            ARResponseWeightXMLFormat(item.get_value(), item.get_text().split("|")[1], item.get_text().split("|")[0], "UPDATE")
                        }
                    }
                    var rlbARResponseWeight = $find("<%= rlbARResponseWeight.ClientID%>").get_items();
                    PageMethods.ManageARResponseWeightXML("<ar_grade>" + ARResponseWeightXML + "</ar_grade>", ManageARResponseWeightXMLSuccess, ManageARResponseWeightXMLFailure);
                }
                else {
                    alert("No Changes to Save");
                }
                return false;
            }

            function ARResponseWeightXMLFormat(ar_resp_id, new_ar_rpt_neg_resp, new_ar_rpt_resp_weight) {
                ARResponseWeightXML = ARResponseWeightXML + "<resp_wgt><ar_resp_id>" + ar_resp_id + "</ar_resp_id>"
                ARResponseWeightXML = ARResponseWeightXML + "<ar_rpt_resp_weight>" + new_ar_rpt_resp_weight + "</ar_rpt_resp_weight>"
                ARResponseWeightXML = ARResponseWeightXML + " <ar_rpt_neg_resp>" + new_ar_rpt_neg_resp + "</ar_rpt_neg_resp></resp_wgt>"
            }


            function ManageARResponseWeightXMLSuccess(result) {
                if (result.split("|")[0] != "SUCCESS") {
                    alert(result.split("|")[1]);
                }
                else {
                    ClearARResponseWeightBatchEditChanges($find("<%= rgARResponseWeight.ClientID %>"));
                    BindARResponseWeight();
                }
            }

            function ManageARResponseWeightXMLFailure(result) {
                alert(result.get_message());
            }

            function ClearARResponseWeightBatchEditChanges(sender) {
                $find("<%= rlbARResponseWeight.ClientId %>").get_items().clear();
                ARCategoriesGoalXML = "";
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }


            function ARResponseWeightUserCancelChanges_OnClientClick(sender) {
                var rgARResponseWeight = $find("<%= rgARResponseWeight.ClientID%>");
                var rgARResponseWeightHasChanges = rgARResponseWeight.get_batchEditingManager().hasChanges(rgARResponseWeight.get_masterTableView());
                if (rgARResponseWeightHasChanges == true) {
                    if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                        return false;
                    }
                }
                ClearARResponseWeightBatchEditChanges($find("<%= rgARResponseWeight.ClientID %>"));
                BindARResponseWeight();
                return false;
            }

            /// Batch Edit for AR Response Weight Ends ///

            // AR Response Weight Tab Ends //

            //     Allocation Code Weight Starts         //

            function rgAllocationCodeWeight_OnGridCreated(sender, args) {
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

                browserWinHeight = browserWinHeight - 170;
                var decideHt = browserWinHeight * 0.98;
                var scrollarea = $find("<%= rgAllocationCodeWeight.ClientID %>").GridDataDiv;
                var dataHeight = $find("<%= rgAllocationCodeWeight.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (decideHt < 50)
                    decideHt = 50;

                if (scrollarea != null) {

                    if (decideHt > dataHeight) {
                        scrollarea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgAllocationCodeWeight.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgAllocationCodeWeight.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"
                    }
                    else {
                        scrollarea.style.height = decideHt + "px";
                        $find("<%= rgAllocationCodeWeight.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgAllocationCodeWeight.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function AllocationCodeWeight_OnkeyDown(e) {
                if (e.keyCode == 119) {
                    $telerik.findElement($find("<%= rgAllocationCodeWeight.ClientID %>").get_element(), "lnkAllocationCodeWeightGetRecord").click();
                }
                return false;
            }

            function lnkAllocationCodeWeightGetRecord_OnClientClick(sender) {
                BindAllocationCodeWeight();
                return false;
            }


            function rgAllocationCodeWeight_OnCommand(sender, args) {
                args.set_cancel(true)
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                    BindAllocationCodeWeight();
                }
                return false;
            }


            function BindAllocationCodeWeight() {
                $find('<%= ralpSetupARGrading.ClientID %>').show('<%= tblSetupARGrading.ClientID %>');
                var rgAllocationCodeWeight = $find("<%= rgAllocationCodeWeight.ClientID%>").get_masterTableView();
                var FilterExp = getFilterAllocationCodeWeight();
                ClearAllocationCodeWeightBatchEditChanges($find("<%= rgAllocationCodeWeight.ClientID%>"));
                PageMethods.GetAllocationCodeWeight(rgAllocationCodeWeight.get_currentPageIndex(), rgAllocationCodeWeight.get_pageSize(), rgAllocationCodeWeight.get_sortExpressions().toString(),
                             FilterExp, GetAllocationCodeWeightSuccess, GetAllocationCodeWeightFailure);
                return false;
            }


            function GetAllocationCodeWeightSuccess(Result) {
                var rgAllocationCodeWeight = $find("<%= rgAllocationCodeWeight.ClientID%>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsgAlloc == "SUCCESS") {
                        rgAllocationCodeWeight.set_virtualItemCount(Result[0].RowCountAlloc);
                        rgAllocationCodeWeight.set_dataSource(Result)
                        rgAllocationCodeWeight.clearSelectedItems();
                        rgAllocationCodeWeight.dataBind();
                        rgAllocationCodeWeight_OnGridCreated($find("<%= rgAllocationCodeWeight.ClientID%>"), '');
                        if (rgAllocationCodeWeight.get_selectedItems().length == 0)
                            rgAllocationCodeWeight.selectItem(rgAllocationCodeWeight.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(Result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyAllocationCodeWeight();
                }
                ClearAllocationCodeWeightBatchEditChanges($find("<%= rgAllocationCodeWeight.ClientID%>"));
                $find('<%= ralpSetupARGrading.ClientID %>').hide('<%= tblSetupARGrading.ClientID %>');
            }


            function GetAllocationCodeWeightFailure(Result) {
                alert(Result.get_message());
                $find('<%= ralpSetupARGrading.ClientID %>').hide('<%= tblSetupARGrading.ClientID %>');
            }

            function BindEmptyAllocationCodeWeight() {
                var rgAllocationCodeWeight = $find("<%= rgAllocationCodeWeight.ClientID %>").get_masterTableView();
                rgAllocationCodeWeight.clearSelectedItems();
                rgAllocationCodeWeight.set_virtualItemCount(0);
                rgAllocationCodeWeight.set_dataSource(new Array());
                rgAllocationCodeWeight.dataBind();
                rgAllocationCodeWeight_OnGridCreated($find("<%= rgAllocationCodeWeight.ClientID %>"), '');
                return false;
            }

            function getFilterAllocationCodeWeight() {
                var FilterExpressionQuery = "";
                var l_filterExpression = "";
                var rgAllocationCodeWeight = $find("<%= rgAllocationCodeWeight.ClientID%>");
                var FilterRow = $telerik.$(rgAllocationCodeWeight.get_element()).find(".rgFilterRow");
                if (FilterRow.length >= 1) {
                    var Claim_Alloc_Desc = $telerik.findElement(FilterRow[0], "Claim_Alloc_Desc");
                    var allocation_code = $telerik.findElement(FilterRow[0], "allocation_code");
                    var ar_rpt_alloc_weight = $telerik.findElement(FilterRow[0], "ar_rpt_alloc_weight");


                    if (Claim_Alloc_Desc.value != "") {
                        FilterExpressionQuery = getFilterARSetupGrading("Claim_Alloc_Desc", Claim_Alloc_Desc.value, rgAllocationCodeWeight.get_masterTableView().getColumnByUniqueName("Claim_Alloc_Desc").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (allocation_code.value != "") {
                        FilterExpressionQuery = getFilterARSetupGrading("allocation_code", allocation_code.value, rgAllocationCodeWeight.get_masterTableView().getColumnByUniqueName("allocation_code").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }

                    if (ar_rpt_alloc_weight.value != "") {
                        FilterExpressionQuery = getFilterARSetupGrading("ar_rpt_alloc_weight", ar_rpt_alloc_weight.value, rgAllocationCodeWeight.get_masterTableView().getColumnByUniqueName("ar_rpt_alloc_weight").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    return l_filterExpression;
                }
                else
                    return l_filterExpression;
            }

            // Allocation Code Weight Batch Edit Starts //


            function rgAllocationCodeWeight_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_columnUniqueName() == "ar_rpt_alloc_weight") {
                    var dataItem = args.get_row().control;
                    var clm_alloc_id = dataItem.getDataKeyValue("clm_alloc_id");
                    var old_ar_rpt_alloc_weight = dataItem.getDataKeyValue("ar_rpt_alloc_weight");
                    if (args.get_columnUniqueName() == "ar_rpt_alloc_weight") {
                        var new_ar_rpt_alloc_weight = args.get_editorValue();
                    }
                    var rlbAllocationCodeWeight = $find("<%= rlbAllocationCodeWeight.ClientID%>");
                    var matchItem = rlbAllocationCodeWeight.findItemByValue(clm_alloc_id);
                    if (matchItem == null) {
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        item.set_text(new_ar_rpt_alloc_weight);
                        item.set_value(clm_alloc_id);
                        rlbAllocationCodeWeight.trackChanges();
                        rlbAllocationCodeWeight.get_items().add(item);
                        rlbAllocationCodeWeight.commitChanges();
                    }
                    else {
                        if (old_ar_rpt_alloc_weight != new_ar_rpt_alloc_weight)
                            matchItem.set_text(new_ar_rpt_alloc_weight)
                        else {
                            rlbAllocationCodeWeight.trackChanges();
                            rlbAllocationCodeWeight.get_items().remove(matchItem);
                            rlbAllocationCodeWeight.commitChanges();
                        }
                    }
                }
            }

            function rgAllocationCodeWeight_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "ar_rpt_alloc_weight") {
                    rgAllocationCodeWeight_OnGridCreated($find("<%= rgAllocationCodeWeight.ClientID %>"), '');
                }
            }

            function AllocationCodeWeightSaveChanges_OnClientClick(sender) {
                AllocationCodeWeightXML = "";
                var rgAllocationCodeWeightHasChanges = $find("<%= rgAllocationCodeWeight.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgAllocationCodeWeight.ClientID%>").get_masterTableView());
                if (rgAllocationCodeWeightHasChanges == true) {
                    var rlbAllocationCodeWeight = $find("<%= rlbAllocationCodeWeight.ClientID%>");
                    var ListBoxItemCount = rlbAllocationCodeWeight.get_items().get_count();
                    if (ListBoxItemCount > 0) {
                        for (var ListItemIndex = 0; ListItemIndex < ListBoxItemCount; ListItemIndex++) {
                            var item = rlbAllocationCodeWeight.getItem(ListItemIndex)
                            AllocationCodeWeightXMLFormat(item.get_value(), item.get_text().split("|")[0], "UPDATE")
                        }
                    }
                    var rlbAllocationCodeWeight = $find("<%= rlbAllocationCodeWeight.ClientID%>").get_items();
                    PageMethods.ManageAllocationCodeWeight("<alloc_code>" + AllocationCodeWeightXML + "</alloc_code>", ManageAllocationCodeWeightSuccess, ManageAllocationCodeWeightFailure);
                }
                else {
                    alert("No Changes to Save");
                }
                return false;
            }

            function AllocationCodeWeightXMLFormat(clm_alloc_id, new_ar_rpt_alloc_weight) {
                AllocationCodeWeightXML = AllocationCodeWeightXML + "<alloc_wgt><clm_alloc_id>" + clm_alloc_id + "</clm_alloc_id>"
                AllocationCodeWeightXML = AllocationCodeWeightXML + "<ar_rpt_alloc_weight>" + new_ar_rpt_alloc_weight + "</ar_rpt_alloc_weight></alloc_wgt>"
            }

            function ManageAllocationCodeWeightSuccess(result) {
                if (result.split("|")[0] != "SUCCESS") {
                    alert(result.split("|")[1]);
                }
                else {
                    ClearAllocationCodeWeightBatchEditChanges($find("<%= rgAllocationCodeWeight.ClientID %>"));
                    BindAllocationCodeWeight();
                }
            }

            function ManageAllocationCodeWeightFailure(result) {
                alert(result.get_message());
            }

            function ClearAllocationCodeWeightBatchEditChanges(sender) {
                $find("<%= rlbAllocationCodeWeight.ClientId %>").get_items().clear();
                AllocationCodeWeightXML = "";
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }

            function AllocationCodeWeightCancelChanges_OnClientClick(sender) {
                var rgAllocationCodeWeight = $find("<%= rgAllocationCodeWeight.ClientID%>");
                var rgAllocationCodeWeightHasChanges = rgAllocationCodeWeight.get_batchEditingManager().hasChanges(rgAllocationCodeWeight.get_masterTableView());
                if (rgAllocationCodeWeightHasChanges == true) {
                    if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                        return false;
                    }
                }
                ClearAllocationCodeWeightBatchEditChanges($find("<%= rgAllocationCodeWeight.ClientID %>"));
                BindAllocationCodeWeight();
                return false;
            }


            // Allocation Code Weight Batch Edit Ends //

            function lbAllocationCodeWeightShowHideFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgAllocationCodeWeight.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgAllocationCodeWeight.ClientID %>").get_element(), "lbAllocationCodeWeightClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgAllocationCodeWeight.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgAllocationCodeWeight.ClientID %>").get_element(), "lbAllocationCodeWeightClearFilter").style.display = "none";
                    clearAllocationCodeWeightFilter();
                }
                return false;
            }

            function clearAllocationCodeWeightFilter() {
                var rgAllocationCodeWeight = $find("<%= rgAllocationCodeWeight.ClientID %>");
                var filterRow = $telerik.$(rgAllocationCodeWeight.get_element()).find(".rgFilterRow");
                $find("<%= rgAllocationCodeWeight.ClientID %>").get_masterTableView().get_filterExpressions().clear();

                $telerik.findElement(filterRow[0], "Claim_Alloc_Desc").value = "";
                $telerik.findElement(filterRow[0], "allocation_code").value = "";
                $telerik.findElement(filterRow[0], "ar_rpt_alloc_weight").value = "";

                BindAllocationCodeWeight();
                return false;
            }

            function lbAllocationCodeWeightClearFilter_OnclientClick(sender) {
                clearAllocationCodeWeightFilter();
                return false;
            }

            function imgRefreshAllocationCodeWeight_OnClientClick(sender) {
                var GridAllocationCodeWeightHasChanges = $find("<%=rgAllocationCodeWeight.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgAllocationCodeWeight.ClientID %>").get_masterTableView());
                if (GridAllocationCodeWeightHasChanges == false) {
                    BindAllocationCodeWeight();
                }
                else {
                    alert("Please save or cancel changes")
                }
                return false;
            }

            //     Allocation Code Weight Tab Ends         //

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblSetupARGrading" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsSetupArGrading" runat="server" MultiPageID="rmpSetupARGrading"
                        Width="100%" SelectedIndex="0" OnClientTabSelected="rtsSetupArGrading_OnClientTabSelected"
                        OnClientTabSelecting="rtsSetupArGrading_OnClientTabSelecting">
                        <Tabs>
                            <telerik:RadTab Text="AR Category Goals" PageViewID="rpvARCategoryGoals" Value="ARCategoryGoals"
                                Selected="true" ToolTip="AR Category Goals">
                            </telerik:RadTab>
                            <telerik:RadTab Text="AR Response Weight" PageViewID="rpvARResponseWeight" Value="ARResponseWeight"
                                ToolTip="AR Response Weight">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Allocation Code Weight" PageViewID="rpvAllocationCodeWeight"
                                Value="AllocationCodeWeight" ToolTip="Allocation Code Weight">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadMultiPage ID="rmpSetupARGrading" runat="server" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvARCategoryGoals" runat="server">
                            <table id="tblARCategoryGoals" runat="server" style="table-layout: fixed" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgARCategoryGoals" runat="server" AllowFilteringByColumn="true"
                                            GridLines="None" GroupPanelPosition="top" ResolvedRenderMode="Classic" AllowMultiColumnSorting="true"
                                            AllowSorting="true" AllowPaging="true" PageSize="50" Width="1080px" OnKeyDown="SetUpARGrading_OnkeyDown(event);">
                                            <PagerStyle AlwaysVisible="true" />
                                            <ValidationSettings ValidationGroup="vgARCategories" />
                                            <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="rgARCategoryGoals_OnGridCreated" OnRowDataBound="rgARCategoryGoals_OnRowDataBound"
                                                    OnCommand="rgARCategoryGoals_OnCommand" OnBatchEditClosed="rgARCategoryGoals_OnBatchEditClosed"
                                                    OnBatchEditCellValueChanged="rgARCategoryGoals_OnBatchEditCellValueChanged" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                TableLayout="Fixed" ClientDataKeyNames="pm_ar_cat_id, category_code, description, ar_rpt_daily_wrk_goal, ar_rpt_goal_age"
                                                InsertItemPageIndexAction="ShowItemOnCurrentPage" EditMode="Batch">
                                                <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No Records to display.
                                                    </center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px; white-space: nowrap">
                                                                <asp:ImageButton ID="ARCategoryGoalsSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                    ToolTip="Save Changes" OnClientClick="return ARCategoriesUserSaveChanges_OnclientClick(this);" />
                                                            </td>
                                                            <td style="width: 75px; white-space: nowrap">
                                                                <asp:LinkButton ID="lnkARCategoryGoalsSaveChanges" runat="server" Text="Save Changes"
                                                                    OnClientClick="return ARCategoriesUserSaveChanges_OnclientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ARCategoryGoalsCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                    ToolTip="Cancel Changes" OnClientClick="return ARCategoriesUserCancelChanges_OnClientClick(this);" />
                                                            </td>
                                                            <td align="left" style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkARCategoryGoalsCancelChanges" runat="server" Text="Cancel Changes"
                                                                    OnClientClick="return ARCategoriesUserCancelChanges_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkGetRecord" runat="server" Text="Get AR Category Goals(F8)"
                                                                    CommandName="Rebind" OnClientClick="return rbGetARCategoryGoals_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lbARCategoriesClearFilter" runat="server" Text="Clear Filter"
                                                                    CommandName="ClearFilter" OnClientClick="return lbARCategoriesClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lbARCategoriesShowHideFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" OnClientClick="return lnkShowHideFilterARCategories_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefreshARCategories" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshARCategories_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="description" UniqueName="description" FilterControlAltText="Filter description column"
                                                        SortExpression="description" CurrentFilterFunction="StartsWith" FilterControlWidth="350px"
                                                        HeaderText="Description" AutoPostBackOnFilter="false">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEdtdesc" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lbldesc" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </ItemTemplate>
                                                        <ClientItemTemplate>
                                                                       #= description #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="110px" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" Width="110px" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="category_code" UniqueName="category_code"
                                                        FilterControlAltText="Filter category_code column" SortExpression="category_code"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="230px" HeaderText="Category Code"
                                                        AutoPostBackOnFilter="false">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEdtCateg" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCateg" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </ItemTemplate>
                                                        <ClientItemTemplate>
                                                                       #= category_code #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="80px" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" Width="80px" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ar_rpt_daily_wrk_goal" UniqueName="ar_rpt_daily_wrk_goal"
                                                        FilterControlAltText="Filter ar_rpt_daily_wrk_goal column" SortExpression="ar_rpt_daily_wrk_goal"
                                                        CurrentFilterFunction="EqualTo" HeaderText="Daily Work Goal" AutoPostBackOnFilter="false"
                                                        FilterControlWidth="120px">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox runat="server" ID="rntbWrkGoal" Width="80px" NumberFormat-DecimalDigits="2"
                                                                TabIndex="1" EnabledStyle-HorizontalAlign="Right" MaxLength="5" NumberFormat-GroupSeparator="">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblrfvWrkGoal" runat="server" ForeColor="Red" Text="*">
                                                            </asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvWrkGoal" runat="server" ControlToValidate="rntbWrkGoal"
                                                                Display="Dynamic" ErrorMessage="<br/>Please Enter Daily Work Goal" ForeColor="Red"
                                                                ValidationGroup="vgARCategories">
                                                            </asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblWrkGoal" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </ItemTemplate>
                                                        <ClientItemTemplate>
                                                                       #= ar_rpt_daily_wrk_goal #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Font-Bold="true"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ar_rpt_goal_age" UniqueName="ar_rpt_goal_age"
                                                        FilterControlAltText="Filter ar_rpt_goal_age column" SortExpression="ar_rpt_goal_age"
                                                        CurrentFilterFunction="EqualTo" FilterControlWidth="120px" HeaderText="Max Age Goal"
                                                        AutoPostBackOnFilter="false">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox runat="server" ID="rntbGoalAge" Width="80px" NumberFormat-DecimalDigits="2"
                                                                TabIndex="2" EnabledStyle-HorizontalAlign="Right" NumberFormat-GroupSeparator=""
                                                                MaxLength="5">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblrfvGoalAge" runat="server" ForeColor="Red" Text="*">
                                                            </asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvGoalAge" runat="server" ControlToValidate="rntbGoalAge"
                                                                Display="Dynamic" ErrorMessage="<br/>Please Enter Max Age Goal" ForeColor="Red"
                                                                ValidationGroup="vgARCategories">
                                                            </asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblGoalAge" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </ItemTemplate>
                                                        <ClientItemTemplate>
                                                                       #= ar_rpt_goal_age #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Font-Bold="true"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <telerik:RadListBox ID="rlbARCategories" runat="server" Style="display: none;">
                                        </telerik:RadListBox>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvARResponseWeight" runat="server">
                            <table id="tblARResponceWeight" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgARResponseWeight" runat="server" AutoGenerateColumns="false"
                                            PagerStyle-AlwaysVisible="true" AllowSorting="true" AllowPaging="true" PageSize="50"
                                            GroupPanelPosition="Top" GridLines="None" HeaderStyle-HorizontalAlign="Center"
                                            HeaderStyle-Font-Bold="true" AllowFilteringByColumn="true" Width="1200px" AllowMultiColumnSorting="true"
                                            OnKeyDown="ARResponseWeight_OnkeyDown(event);">
                                            <ValidationSettings ValidationGroup="vgARResponseWeight" />
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgARResponseWeight_OnGridCreated" OnCommand="rgARResponseWeight_Oncommand"
                                                    OnRowDataBound="rgARResponseWeight_OnRowDataBound" OnBatchEditOpened="rgARResponseWeight_OnBatchEditOpened"
                                                    OnBatchEditCellValueChanged="rgARResponseWeight_OnBatchEditCellValueChanged"
                                                    OnBatchEditClosed="rgARResponseWeight_OnBatchEditClosed" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="false" Width="100%"
                                                EditMode="Batch" CommandItemDisplay="Top" ClientDataKeyNames="pm_ar_cat_id, ar_resp_id, ar_category, response, ar_rpt_resp_weight, ar_rpt_neg_resp">
                                                <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                <CommandItemTemplate>
                                                    <table width="100%" runat="server">
                                                        <tr>
                                                            <td style="width: 20px; white-space: nowrap">
                                                                <asp:ImageButton ID="ARResponseSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                    ToolTip="Save Changes" OnClientClick="return ARResponseWeightUserSaveChanges_OnClientClick(this);" />
                                                            </td>
                                                            <td style="width: 75px; white-space: nowrap">
                                                                <asp:LinkButton ID="lnkARResponseSaveChanges" runat="server" Text="Save Changes"
                                                                    OnClientClick="return ARResponseWeightUserSaveChanges_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="ARResponseCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                    ToolTip="Cancel Changes" OnClientClick="return ARResponseWeightUserCancelChanges_OnClientClick(this);" />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 400px;">
                                                                <asp:LinkButton ID="lnkARResponseCancelChanges" runat="server" Text="Cancel Changes"
                                                                    OnClientClick="return ARResponseWeightUserCancelChanges_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkARResponseWeightGetRecord" runat="server" Text="Get AR Response Weight(F8)"
                                                                    CommandName="Rebind" OnClientClick="return rbGetARResponseWeight_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="70px" style="white-space: nowrap">
                                                                <asp:LinkButton ID="lbARResponseWeightClearFilter" runat="server" Text="Clear Filter"
                                                                    CommandName="ClearFilter" OnClientClick="return lbARResponseWeightClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lbARResponseWeightShowHideFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" OnClientClick="return lnkShowHideFilterARResponseWeight_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap;" width="20px">
                                                                <asp:ImageButton ID="imgRefreshARResponseWeight" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefreshARResponseWeight_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="ar_category" UniqueName="ar_category" FilterControlAltText="Filter ar_category column"
                                                        SortExpression="ar_category" CurrentFilterFunction="StartsWith" FilterControlWidth="360px"
                                                        HeaderText="AR Category " AutoPostBackOnFilter="false">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEdtARCategory" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblARCategory" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </ItemTemplate>
                                                        <ClientItemTemplate>
                                                                       #= ar_category #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="response" UniqueName="response" FilterControlAltText="Filter response column"
                                                        SortExpression="response" CurrentFilterFunction="StartsWith" FilterControlWidth="360px"
                                                        HeaderText="Response" AutoPostBackOnFilter="false">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEdtResponse" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblResponse" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </ItemTemplate>
                                                        <ClientItemTemplate>
                                                                       #= response #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ar_rpt_resp_weight" HeaderText="Response Weight"
                                                        FilterControlWidth="150px" AutoPostBackOnFilter="true" FilterControlAltText="Filter ar_rpt_resp_weight  column"
                                                        UniqueName="ar_rpt_resp_weight" SortExpression="ar_rpt_resp_weight" CurrentFilterFunction="EqualTo">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox runat="server" ID="rntbResponseWeight" Width="80px" NumberFormat-DecimalDigits="2"
                                                                TabIndex="1" EnabledStyle-HorizontalAlign="Right" MaxLength="5" NumberFormat-GroupSeparator="">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblrfvResponseWeight" runat="server" ForeColor="Red" Text="*">
                                                            </asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvResponseWeight" runat="server" ControlToValidate="rntbResponseWeight"
                                                                Display="Dynamic" ErrorMessage="<br/>Please Enter AR Response Weight" ForeColor="Red"
                                                                ValidationGroup="vgARResponseWeight">
                                                            </asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ClientItemTemplate>
                                                                         #= ar_rpt_resp_weight #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="true" />
                                                        <ItemStyle HorizontalAlign="right" Width="50px" VerticalAlign="Top" Wrap="true" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ar_rpt_neg_resp" HeaderText="Negative Response"
                                                        FilterControlWidth="90px" AutoPostBackOnFilter="true" FilterControlAltText="Filter ar_rpt_neg_resp  column"
                                                        UniqueName="ar_rpt_neg_resp" SortExpression="ar_rpt_neg_resp" CurrentFilterFunction="EqualTo">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbNegativeResponse" runat="server" Filter="StartsWith"
                                                                AutoPostBack="false" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                Width="70px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ar_rpt_neg_resp").CurrentFilterValue %>'>
                                                                <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                        </FilterTemplate>
                                                        <EditItemTemplate>
                                                            <asp:CheckBox ID="cbEdtResponseWeight" runat="server" TabIndex="4" />
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbResponseWeight" runat="server" Enabled="false" />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="20px" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="true" />
                                                        <ItemStyle HorizontalAlign="Center" Width="20px" VerticalAlign="Top" Wrap="true" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <telerik:RadListBox ID="rlbARResponseWeight" runat="server" Style="display: none;">
                                        </telerik:RadListBox>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvAllocationCodeWeight" runat="server">
                            <table id="tblAllocationCodeWeight" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgAllocationCodeWeight" runat="server" AutoGenerateColumns="false"
                                            PagerStyle-AlwaysVisible="true" AllowSorting="true" AllowPaging="true" PageSize="50"
                                            GroupPanelPosition="Top" GridLines="None" HeaderStyle-HorizontalAlign="Center"
                                            HeaderStyle-Font-Bold="true" AllowFilteringByColumn="true" AllowMultiColumnSorting="true"
                                            OnKeyDown="AllocationCodeWeight_OnkeyDown(event);">
                                            <ValidationSettings ValidationGroup="vgAllocationCodeWeight" />
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgAllocationCodeWeight_OnGridCreated" OnCommand="rgAllocationCodeWeight_OnCommand"
                                                    OnBatchEditCellValueChanged="rgAllocationCodeWeight_OnBatchEditCellValueChanged"
                                                    OnBatchEditClosed="rgAllocationCodeWeight_OnBatchEditClosed" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="false" Width="100%"
                                                EditMode="Batch" CommandItemDisplay="Top" ClientDataKeyNames="clm_alloc_id, allocation_code, ar_rpt_alloc_weight, description">
                                                <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                <CommandItemTemplate>
                                                    <table id="Table2" width="100%" runat="server">
                                                        <tr>
                                                            <td style="width: 20px; white-space: nowrap">
                                                                <asp:ImageButton ID="AllocationCodeWeightSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                    ToolTip="Save Changes" OnClientClick="return AllocationCodeWeightSaveChanges_OnClientClick(this);" />
                                                            </td>
                                                            <td style="width: 75px; white-space: nowrap">
                                                                <asp:LinkButton ID="lnkAllocationCodeWeightSaveChanges" runat="server" Text="Save Changes"
                                                                    OnClientClick="return AllocationCodeWeightSaveChanges_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px">
                                                                <asp:ImageButton ID="AllocationCodeWeightCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                    ToolTip="Cancel Changes" OnClientClick="return AllocationCodeWeightCancelChanges_OnClientClick(this);" />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 400px;">
                                                                <asp:LinkButton ID="lnkAllocationCodeWeightCancelChanges" runat="server" Text="Cancel Changes"
                                                                    OnClientClick="return AllocationCodeWeightCancelChanges_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAllocationCodeWeightGetRecord" runat="server" Text="Get Allocation Code Weight(F8)"
                                                                    CommandName="Rebind" OnClientClick="return lnkAllocationCodeWeightGetRecord_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="70px" style="white-space: nowrap">
                                                                <asp:LinkButton ID="lbAllocationCodeWeightClearFilter" runat="server" Text="Clear Filter"
                                                                    CommandName="ClearFilter" OnClientClick="return lbAllocationCodeWeightClearFilter_OnclientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lbAllocationCodeWeightShowHideFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" OnClientClick="return lbAllocationCodeWeightShowHideFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap;" width="20px">
                                                                <asp:ImageButton ID="imgRefreshAllocationCodeWeight" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefreshAllocationCodeWeight_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridTemplateColumn DataField="allocation_code" UniqueName="allocation_code"
                                                        FilterControlAltText="Filter allocation_code column" SortExpression="allocation_code"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="65px" HeaderText="Allocation Code "
                                                        AutoPostBackOnFilter="false">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEdtAllocationCode" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAllocationCode" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </ItemTemplate>
                                                        <ClientItemTemplate>
                                                                       #= allocation_code #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="25px" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" Width="25px" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ar_rpt_alloc_weight" UniqueName="ar_rpt_alloc_weight"
                                                        FilterControlAltText="Filter ar_rpt_alloc_weight column" SortExpression="ar_rpt_alloc_weight"
                                                        CurrentFilterFunction="EqualTo" FilterControlWidth="" HeaderText="Code Weight"
                                                        AutoPostBackOnFilter="false">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox runat="server" ID="rntbCodeWeight" Width="80px" NumberFormat-DecimalDigits="2"
                                                                TabIndex="1" EnabledStyle-HorizontalAlign="Right" MaxLength="5" NumberFormat-GroupSeparator="">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblrfvCodeWeight" runat="server" ForeColor="Red" Text="*">
                                                            </asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvCodeWeight" runat="server" ControlToValidate="rntbCodeWeight"
                                                                Display="Dynamic" ErrorMessage="<br/>Please Enter<br/>Code Weight" ForeColor="Red"
                                                                ValidationGroup="vgARResponseWeight">
                                                            </asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCodeWeight" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </ItemTemplate>
                                                        <ClientItemTemplate>
                                                                       #= ar_rpt_alloc_weight #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="right" Width="30px" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="Claim_Alloc_Desc" UniqueName="Claim_Alloc_Desc"
                                                        FilterControlAltText="Filter Claim_Alloc_Desc column" SortExpression="Claim_Alloc_Desc"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="980px" HeaderText="Description"
                                                        AutoPostBackOnFilter="false">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblEdtAllocdesc" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAllocdesc" runat="server" SkinID="NoBold">
                                                            </asp:Label>
                                                        </ItemTemplate>
                                                        <ClientItemTemplate>
                                                                       #= Claim_Alloc_Desc #
                                                        </ClientItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="250px" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Left" Width="250px" VerticalAlign="Top" Wrap="true" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <telerik:RadListBox ID="rlbAllocationCodeWeight" runat="server" Style="display: none;">
                                        </telerik:RadListBox>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
