<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACAPrintQueue.aspx.vb" Inherits="ACA_ACAPrintQueue" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .rgAdvPart
        {
            display: none;
        }
    </style>
</head>
<body>
    <form id="frmACAPrintQueue" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmACAPrintQueue" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpACAPrintQueue" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rjmACAPrintQueue" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbACAPrintQueue" runat="server">
            <script type="text/javascript">
                function rgPrintQueue_OnGridCreated(sender, args) {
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
                    var provdecidedHt = (browserWinHeight - 86) * 0.78;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            sender.GridHeaderDiv.style.marginRight = "17px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function pageLoad() {
                    BindACAPrintQueue();
                }

                function rbtnGetForms_OnClientClicked(sender, args) {
                    BindACAPrintQueue();
                }

                function BindACAPrintQueue() {
                    $find("<%= ralpACAPrintQueue.ClientID %>").show("<%= tblACAPrintQueue.ClientID %>");
                    var rgPrintQueue = $find("<%= rgPrintQueue.ClientID %>");
                    $find("<%= rgPrintQueue.ClientID %>").get_masterTableView().clearSelectedItems();
                    document.getElementById("<%= tblACAPrintQueue.ClientID %>").style.height = 490 + "px";
                    var filterExpressionsAsSQL = getFilterExpression($find("<%=rgPrintQueue.ClientID %>"));
                    PageMethods.GetACAPrintQueue(rgPrintQueue.get_masterTableView().get_currentPageIndex(), filterExpressionsAsSQL, rgPrintQueue.get_masterTableView().get_sortExpressions().toString(),
                                                 $find("<%= rcbYear.ClientID %>").get_value(), $find("<%= rcbACAForm.ClientID %>").get_value(), document.getElementById("<%=cbShowAll.ClientID %>").checked,
                                                  GetACAPrintQueueSuccess, GetACAPrintQueueFailure);
                }


                function rbClear_OnClientClicking(sender, args) {
                    var filterRow = $telerik.$($find("<%=rgPrintQueue.ClientID %>").get_element()).find(".rgFilterRow");

                    $telerik.findElement(filterRow[0], "grp_num").value = "";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    $telerik.findElement(filterRow[0], "ein").value = "";
                    $telerik.findElement(filterRow[0], "employer_name").value = "";
                    $telerik.findElement(filterRow[0], "report").value = "";
                    $telerik.findElement(filterRow[0], "cnt").value = "";
                    $telerik.findElement(filterRow[0], "print_status").value = "";
                    BindACAPrintQueue();
                    return false;
                }


                function getFilterExpression(sender) {
                    var FilterExpressionQuery = "";
                    var l_filterExpression = "";

                    var filterRow = $telerik.$($find("<%=rgPrintQueue.ClientID %>").get_element()).find(".rgFilterRow");

                    var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                    var name = $telerik.findElement(filterRow[0], "name");
                    var ein = $telerik.findElement(filterRow[0], "ein");
                    var employer_name = $telerik.findElement(filterRow[0], "employer_name");
                    var report = $telerik.findElement(filterRow[0], "report");
                    var cnt = $telerik.findElement(filterRow[0], "cnt");
                    var print_status = $telerik.findElement(filterRow[0], "print_status");

                    if (grp_num.value != "") {
                        FilterExpressionQuery = getFilterQuery("grp_num", grp_num.value, sender.get_masterTableView().getColumnByUniqueName("grp_num").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (name.value != "") {
                        FilterExpressionQuery = getFilterQuery("name", name.value, sender.get_masterTableView().getColumnByUniqueName("name").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (ein.value != "") {
                        FilterExpressionQuery = getFilterQuery("ein", ein.value, sender.get_masterTableView().getColumnByUniqueName("ein").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (employer_name.value != "") {
                        FilterExpressionQuery = getFilterQuery("employer_name", employer_name.value, sender.get_masterTableView().getColumnByUniqueName("employer_name").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (report.value != "") {
                        FilterExpressionQuery = getFilterQuery("report", report.value, sender.get_masterTableView().getColumnByUniqueName("report").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (cnt.value != "") {
                        FilterExpressionQuery = getFilterQuery("cnt", cnt.value, sender.get_masterTableView().getColumnByUniqueName("cnt").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (print_status.value != "") {
                        FilterExpressionQuery = getFilterQuery("print_status", print_status.value, sender.get_masterTableView().getColumnByUniqueName("print_status").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    return l_filterExpression;
                }

                function GetACAPrintQueueSuccess(result) {
                    var rgPrintQueue = $find("<%= rgPrintQueue.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgPrintQueue.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rgPrintQueue.get_masterTableView().set_dataSource(result);
                            rgPrintQueue.get_masterTableView().dataBind();
                            rgPrintQueue_OnGridCreated(rgPrintQueue, '');
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindACAPrintQueueEmptyGrid();
                    }
                    $find("<%= ralpACAPrintQueue.ClientID %>").hide("<%= tblACAPrintQueue.ClientID %>");
                }

                function GetACAPrintQueueFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpACAPrintQueue.ClientID %>").hide("<%= tblACAPrintQueue.ClientID %>");
                }

                function BindACAPrintQueueEmptyGrid() {
                    var rgPrintQueue = $find("<%= rgPrintQueue.ClientID %>").get_masterTableView();
                    rgPrintQueue.clearSelectedItems();
                    rgPrintQueue.set_virtualItemCount(0);
                    rgPrintQueue.set_dataSource(new Array());
                    rgPrintQueue.dataBind();
                    rgPrintQueue_OnGridCreated($find("<%= rgPrintQueue.ClientID %>"), '');
                }

                function rgPrintQueue_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page") {
                        BindACAPrintQueue();
                    }
                }

                function rgPrintQueue_OnRowDataBound(sender, args) {
                    if (args.get_dataItem()["print_status"] == "PRINTED") {
                        args.get_item().findElement("rbPrint").style.display = "none";
                    }
                    else {
                        args.get_item().findElement("rbPrint").style.display = "inline-block";
                    }
                    if (args.get_dataItem()["print_status"] == "MAILED") {
                        args.get_item().findElement("rbMailed").style.display = "none";
                        args.get_item().findElement("rbPrint").style.display = "none";
                    }
                    else {
                        args.get_item().findElement("rbMailed").style.display = "inline-block";
                    }
                    if (args.get_dataItem()["print_status"] == "UPDATED") {
                        args.get_item().findElement("rbMailed").style.display = "none";
                        args.get_item().findElement("rbPrint").style.display = "none";
                    }

                    if (args.get_dataItem()["mailed_cnt"] != null) {
                        args.get_item().findElement("lnkMailedForms").innerHTML = args.get_dataItem()["mailed_cnt"];
                    }
                    else {
                        args.get_item().findElement("lnkMailedForms").innerHTML = "";
                    }

                    if (args.get_dataItem()["upd_aca_gen_form_id"] != null && args.get_dataItem()["print_status"] == "UPDATED") {
                        args.get_item().findElement("lnkCount").innerHTML = args.get_dataItem()["cnt"];
                    }
                    else if (args.get_dataItem()["aca_gen_form_id"] != null && args.get_dataItem()["print_status"] != "UPDATED") {
                        args.get_item().findElement("lnkCount").innerHTML = args.get_dataItem()["cnt"];
                    }
                    else {
                        args.get_item().findElement("lnkCount").innerHTML = "";
                        args.get_item().findElement("rbMailed").style.display = "none";
                        args.get_item().findElement("rbPrint").style.display = "none";
                    }
                }

                function lnkMailedForms_OnClientClick(sender) {
                    var rgPrintQueue = $find("<%= rgPrintQueue.ClientID %>");
                    rgPrintQueue.clearSelectedItems();
                    rgPrintQueue.get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1);
                    document.getElementById("<%= hfAcaGenFormID.ClientID %>").value = rgPrintQueue.get_masterTableView().get_selectedItems()[0].getDataKeyValue("aca_gen_form_id");
                    document.getElementById("<%= btnACAPrint.ClientID %>").click();
                    return false;
                }

                 function lnkCount_OnClientClick(sender) {
                     var rgPrintQueue = $find("<%= rgPrintQueue.ClientID %>");
                     rgPrintQueue.clearSelectedItems();
                     rgPrintQueue.get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1);
                     if (rgPrintQueue.get_masterTableView().get_selectedItems()[0].getDataKeyValue("upd_aca_gen_form_id") != null) {
                         document.getElementById("<%= hfAcaGenFormID.ClientID %>").value = rgPrintQueue.get_masterTableView().get_selectedItems()[0].getDataKeyValue("upd_aca_gen_form_id");
                     }
                     else {
                         document.getElementById("<%= hfAcaGenFormID.ClientID %>").value = rgPrintQueue.get_masterTableView().get_selectedItems()[0].getDataKeyValue("aca_gen_form_id");
                     }
                     document.getElementById("<%= btnACAPrint.ClientID %>").click();
                     return false;
                 }

                function rbPrint_OnClientClicking(sender, args) {
                    PrintStatus(sender, "PRINTED");
                }

                function rbMailed_OnClientClicking(sender, args) {
                    PrintStatus(sender, "MAILED");
                }

                function PrintStatus(sender, status) {
                    var rgPrintQueue = $find("<%= rgPrintQueue.ClientID %>");
                    rgPrintQueue.clearSelectedItems();
                    rgPrintQueue.get_masterTableView().selectItem(sender.get_element().getAttribute("RowIndex"));
                    var annualRepId = rgPrintQueue.get_masterTableView().get_selectedItems()[0].getDataKeyValue("aca_ann_rep_id");
                    var report = rgPrintQueue.get_masterTableView().get_selectedItems()[0].getDataKeyValue("report");
                    PageMethods.UpdateStatus(annualRepId, report, status, UpdateStatusSuccess, UpdateStatusFailure);
                    BindACAPrintQueue();
                    return false;
                }

                function UpdateStatusSuccess(UpdateResult) {
                    if (UpdateResult != "SUCCESS") {
                        alert(UpdateResult);
                    }
                    return false;
                }

                function UpdateStatusFailure(UpdateResult) {
                    alert(UpdateResult.get_message());
                    return false;
                }

                function imgbtnHistory_OnClientClick(sender) {
                    var rgPrintQueue = $find("<%= rgPrintQueue.ClientID %>");
                    rgPrintQueue.clearSelectedItems();
                    rgPrintQueue.get_masterTableView().selectItem(sender.parentNode.parentNode.rowIndex - 1);
                    PageMethods.GetHistory($find("<%= rgPrintQueue.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("aca_ann_rep_id"), GetHistorySuccess, GetHistoryFailure);
                    return false;
                }

                function GetHistorySuccess(HistoryList) {
                    var rgHistory = $find("<%= rgHistory.ClientID %>").get_masterTableView();
                    if (HistoryList.length > 0) {
                        if (HistoryList[0].ErrMsg == "SUCCESS") {
                            rgHistory.set_dataSource(HistoryList)
                            rgHistory.dataBind();
                        }
                        else {
                            alert(HistoryList[0].ErrMsg);
                        }
                    }
                    else {
                        rgHistory.set_dataSource(new Array());
                        rgHistory.dataBind();
                    }
                    $find("<%= rwPrintQueueHistory.ClientID%>").show();
                }

                function GetHistoryFailure(HistoryList) {
                    alert(HistoryList.get_message());
                }

                function cbShowAll_onclick(sender) {
                    $find("<%= ralpACAPrintQueue.ClientID %>").show("<%= tblACAPrintQueue.ClientID %>");
                    var rgPrintQueue = $find("<%= rgPrintQueue.ClientID %>");
                    $find("<%= rgPrintQueue.ClientID %>").get_masterTableView().clearSelectedItems();
                    document.getElementById("<%= tblACAPrintQueue.ClientID %>").style.height = 490 + "px";
                    var filterExpressionsAsSQL = getFilterExpression($find("<%=rgPrintQueue.ClientID %>"));
                    PageMethods.GetACAPrintQueue(rgPrintQueue.get_masterTableView().get_currentPageIndex(), filterExpressionsAsSQL, rgPrintQueue.get_masterTableView().get_sortExpressions().toString(),
                                                 $find("<%= rcbYear.ClientID %>").get_value(), $find("<%= rcbACAForm.ClientID %>").get_value(), sender.checked,
                                                  GetACAPrintQueueSuccess, GetACAPrintQueueFailure);
                }

                function rgHistory_GridCreated(sender, args) {
                    var decidedHt = 250;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                    if ($find("<%= rwPrintQueueHistory.ClientID %>") != null) {
                        $find("<%= rwPrintQueueHistory.ClientID %>").set_height(document.getElementById("<%= tblHistory.ClientID %>").clientHeight + 50);
                    }
                }

                function rwPrintQueueHistory_OnClientShow(sender, args) {
                    rgHistory_GridCreated($find("<%= rgHistory.ClientID %>"), ''); 
                    $find("<%=rwPrintQueueHistory.ClientID %>").set_height(document.getElementById("<%=tblHistory.ClientID %>").clientHeight + 50 + "px");
                }

                function imgRefresh_OnClientClick(sender) {
                    BindACAPrintQueue();
                    return false;
                }

                function rbGetRecords_OnClientClicking(sender, args) {
                    BindACAPrintQueue();
                    return false;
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

                function tblACAPrintQueue_onkeydown(sender,e) {
                    if (e.keyCode == 119) {
                        BindACAPrintQueue();
                        return false;
                    }
                }

                function rcbYear_OnClientSelectedIndexChanged(sender, args) {
                    BindACAPrintQueue();
                }

                function rcbACAForm_OnClientSelectedIndexChanged(sender, args) {
                    BindACAPrintQueue();
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblACAPrintQueue" runat="server" style="table-layout: fixed;" width="100%" onkeydown="return tblACAPrintQueue_onkeydown(this, event);">
            <tr>
                <td valign="top">
                    <table id="tblPrintQ" cellpadding="0" cellspacing="0" runat="server" width="100%"
                        style="table-layout: fixed;">
                        <tr>
                            <td width="40px" valign="top">
                                <asp:Label ID="lblYear" runat="server" Text="Year"></asp:Label>
                            </td>
                            <td valign="top" style="width: 90px; padding-bottom: 3px">
                                <telerik:RadComboBox ID="rcbYear" runat="server" Width="80px" DataSourceID="sdsYear"
                                    Filter="StartsWith" DataTextField="report_year" MarkFirstMatch="true" DataValueField="aca_rep_year_id"
                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientSelectedIndexChanged ="rcbYear_OnClientSelectedIndexChanged">
                                </telerik:RadComboBox>
                            </td>
                            <td width="70px" valign="top">
                                <asp:Label ID="lblForm" runat="server" Text="Form Type"></asp:Label>
                            </td>
                            <td width="100px" valign="top">
                                <telerik:RadComboBox ID="rcbACAForm" runat="server" Width="80px" Filter="StartsWith"
                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbACAForm_OnClientSelectedIndexChanged">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Value="1095" Text="1095" />
                                        <telerik:RadComboBoxItem runat="server" Value="1094" Text="1094" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td width="90px" valign="top">
                                <asp:CheckBox ID="cbShowAll" runat="server" Text="Show All" onclick="cbShowAll_onclick(this)" />
                            </td>
                            <td width="120px" valign ="top">
                                <telerik:RadButton ID="rbtnGetForms" runat="server" Text="Get Forms - F8" AutoPostBack="false"
                                    OnClientClicked="rbtnGetForms_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                            <td valign ="top">
                                <telerik:RadButton ID="rbClear" runat="server" Text="Clear"  OnClientClicking="rbClear_OnClientClicking"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="7" valign="top">
                                <telerik:RadGrid ID="rgPrintQueue" runat="server" AllowFilteringByColumn="true" PageSize="15"
                                    Width="100%" AllowSorting="true" PagerStyle-AlwaysVisible="true">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true"/>
                                        <ClientEvents OnGridCreated="rgPrintQueue_OnGridCreated" OnCommand="rgPrintQueue_OnCommand"
                                            OnRowDataBound="rgPrintQueue_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowSorting="true" CommandItemDisplay="Top"
                                        ClientDataKeyNames="aca_ann_rep_id, report,aca_rep_info_id,upd_aca_gen_form_id,aca_gen_form_id" HeaderStyle-HorizontalAlign="Center"
                                        HeaderStyle-Wrap="false" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="top" AllowMultiColumnSorting="true" AllowPaging="true">
                                        <CommandItemSettings ShowAddNewRecordButton="false" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="padding-left: 10px; white-space: nowrap;">
                                                        <asp:Label ID="lblACaPrintQueueText" runat="server" Text="ACA Print Queue" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                    </td>
                                                    <td style="padding-left: 10px; white-space: nowrap;">
                                                    </td> 
                                                    <td style="white-space: nowrap;">
                                                    </td>
                                                    <td align="right" style="width: 94%; white-space: nowrap;">
                                                    </td>
                                                    <td align="right" style="width: 40%; white-space: nowrap;">
                                                    </td>
                                                    <td align="right" width="5%" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            OnClientClick="return imgRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                            ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group Num" SortExpression="grp_num"
                                                ReadOnly="true" UniqueName="grp_num" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%" ItemStyle-VerticalAlign="top" HeaderStyle-Width="150px"
                                                ItemStyle-Width="150px" ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="name" HeaderText="Group Name" SortExpression="name"
                                                ReadOnly="true" UniqueName="name" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%" ItemStyle-VerticalAlign="top" ItemStyle-Wrap="false" HeaderStyle-Width="230px"
                                                ItemStyle-Width="230px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ein" HeaderText="FEIN" SortExpression="ein" ReadOnly="true"
                                                UniqueName="ein" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%" ItemStyle-VerticalAlign="top" HeaderStyle-Width="120px" ItemStyle-Wrap="false"
                                                ItemStyle-Width="120px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="employer_name" HeaderText="Employer Name" SortExpression="employer_name"
                                                ReadOnly="true" UniqueName="employer_name" CurrentFilterFunction="StartsWith"
                                                AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" ItemStyle-VerticalAlign="top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="170px" ItemStyle-Width="170px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="report" HeaderText="Report" SortExpression="report"
                                                ReadOnly="true" UniqueName="report" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="60%" ItemStyle-VerticalAlign="top" ItemStyle-Wrap="false"
                                                ItemStyle-Width="80px">
                                                <HeaderStyle Width="80px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="Current Forms" FilterControlWidth="60%" UniqueName="cnt"
                                                SortExpression="cnt" DataField="cnt" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="lnkCount" runat="server" ForeColor="Blue" OnClientClick="return lnkCount_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                    Width="90px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="print_status" HeaderText="Status" SortExpression="print_status"
                                                ReadOnly="true" UniqueName="print_status" CurrentFilterFunction="StartsWith"
                                                AndCurrentFilterFunction="StartsWith" FilterControlWidth="65%" ItemStyle-VerticalAlign="top"
                                                ItemStyle-Wrap="false" ItemStyle-Width="110px">
                                                <HeaderStyle Width="110px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                AllowFiltering="false" AllowSorting="false">
                                                <ItemTemplate>
                                                    <telerik:RadButton ID="rbPrint" runat="server" ToolTip="Mark as Printed" Text="Printed"
                                                        Width="50px" OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false">
                                                    </telerik:RadButton>
                                                </ItemTemplate>
                                                <HeaderStyle Width="60px"></HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                AllowFiltering="false" AllowSorting="false">
                                                <ItemTemplate>
                                                    <telerik:RadButton ID="rbMailed" runat="server" Text="Mailed" ToolTip="Mark as Mailed"
                                                        Width="50px" AutoPostBack="false" OnClientClicking="rbMailed_OnClientClicking">
                                                    </telerik:RadButton>
                                                </ItemTemplate>
                                                <HeaderStyle Width="60px"></HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                AllowFiltering="false" AllowSorting="false">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgbtnHistory" runat="server" ToolTip="History" ImageUrl="~/Picture/History.jpg"
                                                        Width="20px" Height="20px" OnClientClick="return imgbtnHistory_OnClientClick(this);" />
                                                </ItemTemplate>
                                                <HeaderStyle Width="60px"></HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                              <telerik:GridTemplateColumn HeaderText="Mailed Forms" FilterControlWidth="60%" UniqueName="mailed_cnt"
                                                SortExpression="mailed_cnt" DataField="mailed_cnt" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="lnkMailedForms" runat="server" ForeColor="Blue" OnClientClick="return lnkMailedForms_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                    Width="90px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                  <asp:HiddenField ID="hfAcaGenFormID" runat="server" />
                                <asp:HiddenField ID="hfAcaFormType" runat="server" />
                                <asp:HiddenField ID="hfAcaYrID" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:SqlDataSource ID="sdsYear" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT 
                                                                    aca_rep_year_id
                                                                    , report_year 
                                                               FROM 
                                                                    aca_reporting_year 
                                                               ORDER BY 
                                                                    report_year desc"></asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:Button ID="btnACAPrint" runat="server" Style="display: none" />
    </div>
    <telerik:RadWindow ID="rwPrintQueueHistory" runat="server" Behaviors="Close, Move, Resize"
        Style="display: none" DestroyOnClose="true" VisibleStatusbar="false" Title="Print Queue History"
        Modal="true" Width="500px" OnClientShow="rwPrintQueueHistory_OnClientShow">
        <ContentTemplate>
            <table id="tblHistory" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgHistory" runat="server" Width="470px" GroupPanelPosition="Top"
                            ResolvedRenderMode="Classic">
                            <ClientSettings ClientEvents-OnCommand="function(){}" ClientEvents-OnGridCreated="rgHistory_GridCreated"
                                Selecting-AllowRowSelect="true">
                                <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true">
                                <Columns>
                                    <telerik:GridBoundColumn DataField="printStatus" HeaderText="Status" UniqueName="printStatus"
                                        HeaderStyle-Width="50px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                        HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Left">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="statusUser" HeaderText="User Name" UniqueName="statusUser"
                                        HeaderStyle-Width="50px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                        HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Left">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="statusDate" HeaderText="Status Date" UniqueName="statusDate" 
                                        HeaderStyle-Width="80px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                        HeaderStyle-Font-Bold="true">
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    </form>
</body>
</html>
