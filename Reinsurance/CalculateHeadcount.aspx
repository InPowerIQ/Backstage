<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CalculateHeadcount.aspx.vb"
    Inherits="Reinsurance_CalculateHeadcount" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCalculateHeadcount" runat="server">
    <telerik:RadScriptManager ID="rsmCalculateHeadcount" runat="server" EnablePageMethods ="true" >
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCalculateHeadcount" runat="server">
    </telerik:RadAjaxLoadingPanel>    
    <telerik:RadScriptBlock ID="rsCalculateHeadcnt" runat="server">
        <script type="text/javascript" language="javascript">

            function pageLoad() {
                BindEmptyCalculateHeadCount();
                document.getElementById("<%= hfPrevRow.ClientID %>").value = "";
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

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
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function rgCalculateHeadcount_OnGridCreated(sender, args) {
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
                browserWinHeight = (browserWinHeight - 30);

                var scrollArea = sender.GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.68;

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
            window.onresize = function () {
                rgCalculateHeadcount_OnGridCreated($find("<%= rgCalculateHeadcount.ClientID %>"), ' ');
            }

            function rgCalculateHeadcount_OnCommand(sender, args) {
                args.set_cancel(true);

                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    if ($find("<%= rgCalculateHeadcount.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        BindEmptyCalculateHeadCount();
                    }
                    else {
                        BindCalculateHeadCount();
                    }
                }
            }

            function imgRefresh_OnClientClick(sender, args) {
                if ($find("rgCalculateHeadcount").get_masterTableView().get_dataItems().length == 0)
                    BindEmptyCalculateHeadCount();
                else
                    BindCalculateHeadCount();
                document.getElementById("<%= hfPrevRow.ClientID %>").value = "";
                return false;
            }

            function BindCalculateHeadCount() {                
                var FilterExp = getFilterExpression();
                var rgCalculateHeadcount = $find("<%= rgCalculateHeadcount.ClientID %>").get_masterTableView();
                if ($find("<%= rdpCalHeadCountDate.ClientID %>").get_selectedDate() != null) {                    
                    $find("<%= ralpCalculateHeadcount.ClientID %>").show("<%= tblCalculateHeadcount.ClientID %>");
                    PageMethods.GetCalculaterHeadCount(rgCalculateHeadcount.get_currentPageIndex(), rgCalculateHeadcount.get_pageSize(), rgCalculateHeadcount.get_sortExpressions().toString(),
                                                FilterExp, $find("<%= rdpCalHeadCountDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), GetCalculaterHeadCountSuccess, GetCalculaterHeadCountFailure);
                }
                else
                    BindEmptyCalculateHeadCount();
                return false;
            }

            function GetCalculaterHeadCountSuccess(result) {
                var rgCalculateHeadcount = $find("<%= rgCalculateHeadcount.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgCalculateHeadcount.set_virtualItemCount(result[0].RowCount);
                        rgCalculateHeadcount.set_dataSource(result);
                        rgCalculateHeadcount.clearSelectedItems();
                        rgCalculateHeadcount.dataBind();
                        rgCalculateHeadcount_OnGridCreated($find("<%= rgCalculateHeadcount.ClientID %>"), '');
                    }
                    else
                        alert(result[0].ErrMsg);
                }
                else {
                    BindEmptyCalculateHeadCount();
                    $find("<%= ralpCalculateHeadcount.ClientID %>").hide("<%= tblCalculateHeadcount.ClientID %>");
                    return false;
                }
                $find("<%= ralpCalculateHeadcount.ClientID %>").hide("<%= tblCalculateHeadcount.ClientID %>");
            }

            function GetCalculaterHeadCountFailure(result) {
                $find("<%= ralpCalculateHeadcount.ClientID %>").hide("<%= tblCalculateHeadcount.ClientID %>");
                alert(result.get_message());
            }

            function BindEmptyCalculateHeadCount() {
                var rgCalculateHeadcount = $find("<%= rgCalculateHeadcount.ClientID %>").get_masterTableView();
                rgCalculateHeadcount.clearSelectedItems();
                rgCalculateHeadcount.set_virtualItemCount(0);
                rgCalculateHeadcount.set_dataSource(new Array());
                rgCalculateHeadcount.dataBind();
                rgCalculateHeadcount_OnGridCreated($find("<%= rgCalculateHeadcount.ClientID %>"), '');
            }

            function getFilterExpression() {
                var FilterExpressionQuery = "";
                var l_filterExpression = "";

                var rgCalculateHeadcount = $find("<%= rgCalculateHeadcount.ClientID %>");
                var filterRow = $telerik.$(rgCalculateHeadcount.get_element()).find(".rgFilterRow");
                if (filterRow.length >= 1) {
                    var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                    var name = $telerik.findElement(filterRow[0], "name");
                    var description = $telerik.findElement(filterRow[0], "description");
                    var incurred_effective_date = $telerik.findElement(filterRow[0], "incurred_effective_date");
                    var incurred_term_date = $telerik.findElement(filterRow[0], "incurred_term_date");
                    var paid_effective_date = $telerik.findElement(filterRow[0], "paid_effective_date");
                    var paid_term_date = $telerik.findElement(filterRow[0], "paid_term_date");
                    var pty_num = $telerik.findElement(filterRow[0], "pty_num");
                    var eff_date = $telerik.findElement(filterRow[0], "eff_date");
                    var termination_date = $telerik.findElement(filterRow[0], "termination_date");

                    if (grp_num.value != "") {
                        FilterExpressionQuery = getFilterQuery("grp_num", grp_num.value, rgCalculateHeadcount.get_masterTableView().getColumnByUniqueName("grp_num").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (name.value != "") {
                        FilterExpressionQuery = getFilterQuery("name", name.value, rgCalculateHeadcount.get_masterTableView().getColumnByUniqueName("name").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (description.value != "") {
                        FilterExpressionQuery = getFilterQuery("description", description.value, rgCalculateHeadcount.get_masterTableView().getColumnByUniqueName("description").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (incurred_effective_date.value != "") {
                        FilterExpressionQuery = getFilterQuery("incurred_effective_date", new Date(incurred_effective_date.value).format("dd-MMM-yy"), rgCalculateHeadcount.get_masterTableView().getColumnByUniqueName("incurred_effective_date").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (incurred_term_date.value != "") {
                        FilterExpressionQuery = getFilterQuery("incurred_term_date", new Date(incurred_term_date.value).format("dd-MMM-yy"), rgCalculateHeadcount.get_masterTableView().getColumnByUniqueName("incurred_term_date").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (paid_effective_date.value != "") {
                        FilterExpressionQuery = getFilterQuery("paid_effective_date", new Date(paid_effective_date.value).format("dd-MMM-yy"), rgCalculateHeadcount.get_masterTableView().getColumnByUniqueName("paid_effective_date").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (paid_term_date.value != "") {
                        FilterExpressionQuery = getFilterQuery("paid_term_date", new Date(paid_term_date.value).format("dd-MMM-yy"), rgCalculateHeadcount.get_masterTableView().getColumnByUniqueName("paid_term_date").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (pty_num.value != "") {
                        FilterExpressionQuery = getFilterQuery("pty_num", pty_num.value, rgCalculateHeadcount.get_masterTableView().getColumnByUniqueName("pty_num").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (eff_date.value != "") {
                        FilterExpressionQuery = getFilterQuery("eff_date", new Date(eff_date.value).format("dd-MMM-yy"), rgCalculateHeadcount.get_masterTableView().getColumnByUniqueName("eff_date").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }

                    if (termination_date.value != "") {
                        FilterExpressionQuery = getFilterQuery("termination_date", new Date(termination_date.value).format("dd-MMM-yy"), rgCalculateHeadcount.get_masterTableView().getColumnByUniqueName("termination_date").get_filterFunction());
                        if (FilterExpressionQuery != "")
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                    }
                    return l_filterExpression;
                }
                else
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

            function rbGetRecord_OnClientClicking(sender, args) {
                var rgCalculateHeadcount = $find("<% = rgCalculateHeadcount.ClientID %>");
                var filterRow = $telerik.$(rgCalculateHeadcount.get_element()).find(".rgFilterRow");
                var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                var name = $telerik.findElement(filterRow[0], "name");
                var description = $telerik.findElement(filterRow[0], "description");
                var incurred_effective_date = $telerik.findElement(filterRow[0], "incurred_effective_date");
                var incurred_term_date = $telerik.findElement(filterRow[0], "incurred_term_date");
                var paid_effective_date = $telerik.findElement(filterRow[0], "paid_effective_date");
                var paid_term_date = $telerik.findElement(filterRow[0], "paid_term_date");
                var pty_num = $telerik.findElement(filterRow[0], "pty_num");
                var eff_date = $telerik.findElement(filterRow[0], "eff_date");
                var termination_date = $telerik.findElement(filterRow[0], "termination_date");
                var rdpCalHeadCountDate = $find("<%= rdpCalHeadCountDate.ClientID %>").get_selectedDate();

                if (rdpCalHeadCountDate == null && grp_num.value == "" && name.value == "" && description.value == "" && incurred_effective_date.value == "" && paid_effective_date.value == "" && paid_effective_date.value == "" && paid_term_date.value == "" && pty_num.value == "" && eff_date.value == "" && termination_date.value == "") {
                    BindEmptyCalculateHeadCount();
                    alert("Please Select As Of Date ");                    
                    args.set_cancel(true);
                    return false;
                }
                else {
                    if (rdpCalHeadCountDate == null && rgCalculateHeadcount.get_masterTableView().get_selectedItems().length == 0) {
                        BindEmptyCalculateHeadCount();
                        alert("Please Select As Of Date ");                        
                        args.set_cancel(true);
                        return false;
                    }
                }
                BindCalculateHeadCount();
                args.set_cancel(true);
            }

            function rbClear_OnClientClicking(sender, args) {
                if ($find("rgCalculateHeadcount").get_masterTableView().get_dataItems().length == 0) {
                    BindEmptyCalculateHeadCount();
                    args.set_cancel(true);
                    return false;
                }
            }

            function rbClear_OnClientClicked(sender, args) {
                var rgBillDetails = $find("<%= rgCalculateHeadcount.ClientID%>");
                var filterRow = $telerik.$(rgBillDetails.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "grp_num").value = "";
                $telerik.findElement(filterRow[0], "name").value = "";
                $telerik.findElement(filterRow[0], "description").value = "";
                $telerik.findElement(filterRow[0], "incurred_effective_date").value = "";
                $telerik.findElement(filterRow[0], "incurred_term_date").value = "";
                $telerik.findElement(filterRow[0], "paid_effective_date").value = "";
                $telerik.findElement(filterRow[0], "paid_term_date").value = "";
                $telerik.findElement(filterRow[0], "pty_num").value = "";
                $telerik.findElement(filterRow[0], "eff_date").value = "";
                $telerik.findElement(filterRow[0], "termination_date").value = "";                
                BindCalculateHeadCount();
            }

            function rbCalculateHeadCount_OnClientClicking(sender, args) {
                if ($find("rgCalculateHeadcount").get_masterTableView().get_selectedItems().length == 0) {
                    alert("Reinsurance Agreements must be queried.");
                    args.set_cancel(true);
                }
            }

            function rbCalculateHeadCount_OnClientClicked(sender, args) {
                var rgCalculateHeadcount = $find("<%= rgCalculateHeadcount.ClientID %>").get_masterTableView();
                var rag_id = "";
                var count = rgCalculateHeadcount.get_selectedItems().length;
                for (var index = 0; index < count; index++) {                    
                        if (rag_id == "")
                            rag_id = rgCalculateHeadcount.get_selectedItems()[0].getDataKeyValue("rag_id");
                        else
                            rag_id = rag_id + "," + rgCalculateHeadcount.get_selectedItems()[index].getDataKeyValue("rag_id");
                }         
                if (rag_id != "") {
                    $find("<%= ralpCalculateHeadcount.ClientID %>").show("<%= tblCalculateHeadcount.ClientID %>");
                    PageMethods.CalcHeadcount($find("<%= rdpCalHeadCountDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), rag_id, CalculateHeadcountSuccess, CalculateHeadcountFailure)
                }
                return false;
            }

            function CalculateHeadcountSuccess(result) {
                if (result == "SUCCESS") {
                    $find("<%= ralpCalculateHeadcount.ClientID %>").hide("<%= tblCalculateHeadcount.ClientID %>")
                    alert("Calculate Headcount... Done.");
                    return false;
                }
                else
                    alert(result);
                $find("<%= ralpCalculateHeadcount.ClientID %>").hide("<%= tblCalculateHeadcount.ClientID %>");
            }

            function CalculateHeadcountFailure(result) {
                $find("<%= ralpCalculateHeadcount.ClientID %>").hide("<%= tblCalculateHeadcount.ClientID %>");
                alert(result.get_message());
            }

            function rgCalculateHeadcount_OnRowClick(sender, args) {
                if ($find("rgCalculateHeadcount").get_masterTableView().get_selectedItems().length > 0) {
                    var rrpID = $find("<%= rgCalculateHeadcount.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rrp_id");
                    var ragID = $find("<%= rgCalculateHeadcount.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("rag_id");
                    var AsofDATE = $find("<%= rdpCalHeadCountDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        if (rrpID == "MULTIPLE") {
                            if (confirm(" More than one Reins_Agreement_Rep_Periods found for RAG_ID= " + ragID + " as of " + AsofDATE + " ") == true) {
                            }
                            else {
                                rrpID == null;
                            }
                        }
                    }
                }
            }

            function rgCalculateHeadcount_OnRowSelecting(sender, args) {
                if (document.getElementById("<%= hfPrevRow.ClientID %>").value != "") {
                    var newval = args.getDataKeyValue("reins_headcount");
                    var oldvalheadcount = $find('<%= rgCalculateHeadcount.ClientID %>').get_masterTableView().get_dataItems()[document.getElementById("<%= hfPrevRow.ClientID %>").value].getDataKeyValue("reins_headcount");
                    var oldvalgrpnum = $find('<%= rgCalculateHeadcount.ClientID %>').get_masterTableView().get_dataItems()[document.getElementById("<%= hfPrevRow.ClientID %>").value].getDataKeyValue("grp_num");
                    if (oldvalheadcount > 0) {
                        if (confirm(" " + oldvalgrpnum + " Headcount has already been calculated for this Reinsurance Agreement and Reporting Period. Do you wish to re-calculate?") == true) {
                        }
                        else {
                            alert("Since you do not wish to re-calculate, Select will be set to No?");
                            $find("<%= rgCalculateHeadcount.ClientID %>").get_masterTableView().get_dataItems()[document.getElementById("hfPrevRow").value].set_selected(false);
                        }
                    }
                    document.getElementById("<%= hfPrevRow.ClientID %>").value = args.get_itemIndexHierarchical();
                }
                else
                    document.getElementById("<%= hfPrevRow.ClientID %>").value = args.get_itemIndexHierarchical();
            }

            function gridKeyDown(evt) {
                if (evt.keyCode == 119) {                    
                    BindCalculateHeadCount();
                }                
            }          

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblCalculateHeadcount" runat="server" style="table-layout: fixed" width="100%">
            <tr>
                <td>
                    <table onkeydown="gridKeyDown(event);">
                        <tr>
                            <td>
                                <asp:Label ID="lblCalculateHeadCountDate" Text="Calculate HeadCount As Of :" runat="server"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpCalHeadCountDate" runat="server" MaxDate="01-01-3000"
                                    MinDate="01-01-1800" Width="105px">
                                    <DateInput ID="divCalcountDate" runat="server" TabIndex="1" DateFormat="MM-dd-yyyy">
                                        <ClientEvents OnKeyPress="RestrictEnterKey"/>
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top" style="padding-left: 30px">
                                <telerik:RadButton ID="rbGetRecord" runat="server" OnClientClicking="rbGetRecord_OnClientClicking" AutoPostBack ="false" 
                                    TabIndex="2" Text="Get Record (F8)">
                                </telerik:RadButton>
                            </td>
                            <td valign ="top" style ="padding-left : 20px">
                                <telerik:RadButton ID="rbClear" runat="server" TabIndex="3" Text="Clear Filter" AutoPostBack ="false" OnClientClicked = "rbClear_OnClientClicked" 
                                OnClientClicking = "rbClear_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                            <td valign="top" style="padding-left: 20px">
                                <telerik:RadButton ID="rbCalculateHeadCount" Width="140px" Text="Calculate HeadCount" AutoPostBack ="false" 
                                    TabIndex="4" ToolTip="Calculate the Headcount for the selected Reinsurance Agreements"
                                    OnClientClicking="rbCalculateHeadCount_OnClientClicking" runat="server" OnClientClicked = "rbCalculateHeadCount_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCalculateHeadcount" runat="server" AutoGenerateColumns="False"
                        GridLines="None" GroupPanelPosition="Top" AllowPaging="true" AllowSorting="true" PageSize="100" AllowFilteringByColumn="true"
                        AllowMultiRowSelection="true" Width="100%" onkeydown="gridKeyDown(event);" PagerStyle-AlwaysVisible ="true">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgCalculateHeadcount_OnGridCreated" OnRowClick="rgCalculateHeadcount_OnRowClick"
                                OnRowSelecting="rgCalculateHeadcount_OnRowSelecting"  OnCommand ="rgCalculateHeadcount_OnCommand"/>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount ="3" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="reins_headcount,grp_num,rrp_id,rag_id" AllowMultiColumnSorting="true"
                            CommandItemDisplay="Top">
                            <CommandItemSettings ShowAddNewRecordButton="false" />
                            <CommandItemTemplate>
                                <table id="tblCalHead" runat="server" width="100%">
                                    <tr>
                                        <td style="white-space: nowrap;" valign="top">
                                            <asp:Label ID="lblCalculateHeadcount" runat="server" Text="Reinsurance Aggregate Agreements" />
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;" valign="top">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick = "return imgRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn Text="Sel?" UniqueName="SELECT_FLAG" CommandName="RowClick">
                                    <HeaderStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridClientSelectColumn>                                
                                <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group Num" UniqueName="grp_num"
                                    FilterControlAltText="Filter grp_num column" AutoPostBackOnFilter="false" FilterControlWidth="77%"
                                    CurrentFilterFunction="StartsWith" SortExpression="grp_num" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top"  ItemStyle-Wrap="false" ItemStyle-Width="150px"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Width="150px"
                                    HeaderStyle-VerticalAlign ="Top" HeaderStyle-Wrap ="false" >
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="name" HeaderText="Name" UniqueName="name"
                                    FilterControlAltText="Filter name column" AutoPostBackOnFilter="false" FilterControlWidth="77%"
                                    CurrentFilterFunction="StartsWith" SortExpression="name" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top"  ItemStyle-Wrap="false" ItemStyle-Width="300px"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Width="300px"
                                    HeaderStyle-VerticalAlign ="Top" HeaderStyle-Wrap ="false" >
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="description" HeaderText="Description" UniqueName="description"
                                    FilterControlAltText="Filter description column" AutoPostBackOnFilter="false" FilterControlWidth="77%"
                                    CurrentFilterFunction="StartsWith" SortExpression="description" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top"  ItemStyle-Wrap="false" ItemStyle-Width="200px"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Width="200px"
                                    HeaderStyle-VerticalAlign ="Top" HeaderStyle-Wrap ="false" >
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField ="incurred_effective_date" DataType ="System.DateTime"  FilterControlAltText ="Filter incurred_effective_date column"
                                 HeaderText ="Incurred Effective" SortExpression ="incurred_effective_date" UniqueName ="incurred_effective_date" CurrentFilterFunction ="EqualTo" PickerType ="None"
                                 FilterDateFormat ="MM-dd-yyyy" AutoPostBackOnFilter ="false" FilterControlWidth ="90px"
                                 EnableTimeIndependentFiltering ="true">
                                 <HeaderStyle Font-Bold ="true" HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 <ItemStyle HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField ="incurred_term_date" DataType ="System.DateTime"  FilterControlAltText ="Filter incurred_term_date column"
                                 HeaderText ="Incurred Term" SortExpression ="incurred_term_date" UniqueName ="incurred_term_date" CurrentFilterFunction ="EqualTo" PickerType ="None"
                                 FilterDateFormat ="MM-dd-yyyy" AutoPostBackOnFilter ="false" FilterControlWidth ="90px"
                                 EnableTimeIndependentFiltering ="true">
                                 <HeaderStyle Font-Bold ="true" HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 <ItemStyle HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField ="paid_effective_date" DataType ="System.DateTime"  FilterControlAltText ="Filter paid_effective_date column"
                                 HeaderText ="Paid Effective" SortExpression ="paid_effective_date" UniqueName ="paid_effective_date" CurrentFilterFunction ="EqualTo" PickerType ="None"
                                 FilterDateFormat ="MM-dd-yyyy" AutoPostBackOnFilter ="false" FilterControlWidth ="90px"
                                 EnableTimeIndependentFiltering ="true">
                                 <HeaderStyle Font-Bold ="true" HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 <ItemStyle HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField ="paid_term_date" DataType ="System.DateTime"  FilterControlAltText ="Filter paid_term_date column"
                                 HeaderText ="Paid Term" SortExpression ="paid_term_date" UniqueName ="paid_term_date" CurrentFilterFunction ="EqualTo" PickerType ="None"
                                 FilterDateFormat ="MM-dd-yyyy" AutoPostBackOnFilter ="false" FilterControlWidth ="90px"
                                 EnableTimeIndependentFiltering ="true">
                                 <HeaderStyle Font-Bold ="true" HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 <ItemStyle HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="pty_num" HeaderText="Treaty Party Num" UniqueName="pty_num"
                                    FilterControlAltText="Filter pty_num column" AutoPostBackOnFilter="false" FilterControlWidth="69%"
                                    CurrentFilterFunction="StartsWith" SortExpression="pty_num" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top"  ItemStyle-Wrap="false" ItemStyle-Width="150px"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Width="150px"
                                    HeaderStyle-VerticalAlign ="Top" HeaderStyle-Wrap ="false" >
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField ="eff_date" DataType ="System.DateTime"  FilterControlAltText ="Filter eff_date column"
                                 HeaderText ="Treaty Effective" SortExpression ="eff_date" UniqueName ="eff_date" CurrentFilterFunction ="EqualTo" PickerType ="None"
                                 FilterDateFormat ="MM-dd-yyyy" AutoPostBackOnFilter ="false" FilterControlWidth ="90px"
                                 EnableTimeIndependentFiltering ="true">
                                 <HeaderStyle Font-Bold ="true" HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 <ItemStyle HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField ="termination_date" DataType ="System.DateTime"  FilterControlAltText ="Filter termination_date column"
                                 HeaderText ="Treaty Term" SortExpression ="termination_date" UniqueName ="termination_date" CurrentFilterFunction ="EqualTo" PickerType ="None"
                                 FilterDateFormat ="MM-dd-yyyy" AutoPostBackOnFilter ="false" FilterControlWidth ="90px"
                                 EnableTimeIndependentFiltering ="true">
                                 <HeaderStyle Font-Bold ="true" HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 <ItemStyle HorizontalAlign ="Center" VerticalAlign ="Top" Width ="130px" Wrap ="false" />
                                 </telerik:GridDateTimeColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>                    
                    <asp:HiddenField ID="hfPrevRow" runat="server" />                    
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
