<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACA1094Status.aspx.vb" Inherits="ACA_ACA1094Status" %>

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
    <form id="frm1094Status" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmACA1094Status" runat="server" EnablePageMethods="true"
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
        <telerik:RadAjaxLoadingPanel ID="ralpCA1094Status" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbACAPrintQueue" runat="server">
            <script type="text/javascript">
                function rg1094Status_OnGridCreated(sender, args) {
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

                    var decidedHt = browserWinHeight * 0.6;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            sender.GridHeaderDiv.style.marginRight = "17px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rg1094Status_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page") {
                        BindACA1094Status();
                    }
                }

                function pageLoad() {
                    BindACA1094Status();
                }

                function BindACA1094Status() {
                    $find("<%= ralpCA1094Status.ClientID %>").show("<%= tblACA1094Status.ClientID %>");
                    var rg1094Status = $find("<%= rg1094Status.ClientID %>");
                    $find("<%= rg1094Status.ClientID %>").get_masterTableView().clearSelectedItems();
                    //  document.getElementById("<%= tblACA1094Status.ClientID %>").style.height = 490 + "px";
                    var filterExpressionsAsSQL = getFilterExpression(rg1094Status);
                    PageMethods.GetACA1094Status(rg1094Status.get_masterTableView().get_currentPageIndex(), filterExpressionsAsSQL, rg1094Status.get_masterTableView().get_sortExpressions().toString(), $find("<%= rcbYear.ClientID %>").get_value(),
                                                  GetACA1094StatusSuccess, GetACA1094StatusFailure);
                }

                function GetACA1094StatusSuccess(result) {
                    var rg1094Status = $find("<%= rg1094Status.ClientID %>");
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rg1094Status.get_masterTableView().set_virtualItemCount(result[0].RowCount);
                            rg1094Status.get_masterTableView().set_dataSource(result);
                            rg1094Status.get_masterTableView().dataBind();
                            rg1094Status_OnGridCreated(rg1094Status, '');
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindACA1094StatusEmptyGrid();
                    }
                    $find("<%= ralpCA1094Status.ClientID %>").hide("<%= tblACA1094Status.ClientID %>");

                }

                function GetACA1094StatusFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpCA1094Status.ClientID %>").hide("<%= tblACA1094Status.ClientID %>");
                }

                function BindACA1094StatusEmptyGrid() {
                    var rg1094Status = $find("<%= rg1094Status.ClientID %>").get_masterTableView();
                    rg1094Status.clearSelectedItems();
                    rg1094Status.set_virtualItemCount(0);
                    rg1094Status.set_dataSource(new Array());
                    rg1094Status.dataBind();
                    rg1094Status_OnGridCreated($find("<%= rg1094Status.ClientID %>"), '');
                }

                function rbGetForms_OnClientClicked(sender, args) {
                    BindACA1094Status();
                }

                function rbClear_OnClientClicking(sender, args) {
                    var filterRow = $telerik.$($find("<%=rg1094Status.ClientID %>").get_element()).find(".rgFilterRow");

                    $telerik.findElement(filterRow[0], "employer_name").value = "";
                    $telerik.findElement(filterRow[0], "fein").value = "";
                    $telerik.findElement(filterRow[0], "report").value = "";
                    $telerik.findElement(filterRow[0], "no_of_1095").value = "";
                    $telerik.findElement(filterRow[0], "status").value = "";
                    $telerik.findElement(filterRow[0], "status_date").value = "";
                    $telerik.findElement(filterRow[0], "status_user").value = "";
                    $telerik.findElement(filterRow[0], "lastAcaIrsBchID").value = "";
                    $telerik.findElement(filterRow[0], "grpNum").value = "";
                    $telerik.findElement(filterRow[0], "grpName").value = "";
                    BindACA1094Status();
                    return false;
                }


                function getFilterExpression(sender) {
                    var FilterExpressionQuery = "";
                    var l_filterExpression = "";

                    var filterRow = $telerik.$($find("<%=rg1094Status.ClientID %>").get_element()).find(".rgFilterRow");

                    var employer_name = $telerik.findElement(filterRow[0], "employer_name");
                    var fein = $telerik.findElement(filterRow[0], "fein");
                    var report = $telerik.findElement(filterRow[0], "report");
                    var no_of_1095 = $telerik.findElement(filterRow[0], "no_of_1095");
                    var status = $telerik.findElement(filterRow[0], "status");
                    var status_date = $telerik.findElement(filterRow[0], "status_date");
                    var status_user = $telerik.findElement(filterRow[0], "status_user");
                    var lastAcaIrsBchID = $telerik.findElement(filterRow[0], "lastAcaIrsBchID");
                    var grpNum = $telerik.findElement(filterRow[0], "grpNum");
                    var grpName = $telerik.findElement(filterRow[0], "grpName");

                    if (employer_name.value != "") {
                        FilterExpressionQuery = getFilterQuery("employer_name", employer_name.value, sender.get_masterTableView().getColumnByUniqueName("employer_name").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (fein.value != "") {
                        FilterExpressionQuery = getFilterQuery("fein", fein.value, sender.get_masterTableView().getColumnByUniqueName("fein").get_filterFunction());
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
                    if (no_of_1095.value != "") {
                        FilterExpressionQuery = getFilterQuery("no_of_1095", no_of_1095.value, sender.get_masterTableView().getColumnByUniqueName("no_of_1095").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (status.value != "") {
                        FilterExpressionQuery = getFilterQuery("status", status.value, sender.get_masterTableView().getColumnByUniqueName("status").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (status_date.value != "") {
                        FilterExpressionQuery = getFilterQuery("status_date", new Date(status_date.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("status_date").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (status_user.value != "") {
                        FilterExpressionQuery = getFilterQuery("status_user", status_user.value, sender.get_masterTableView().getColumnByUniqueName("status_user").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (lastAcaIrsBchID.value != "") {
                        FilterExpressionQuery = getFilterQuery("lastAcaIrsBchID", lastAcaIrsBchID.value, sender.get_masterTableView().getColumnByUniqueName("lastAcaIrsBchID").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (grpNum.value != "") {
                        FilterExpressionQuery = getFilterQuery("grpNum", grpNum.value, sender.get_masterTableView().getColumnByUniqueName("grpNum").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (grpName.value != "") {
                        FilterExpressionQuery = getFilterQuery("grpName", grpName.value, sender.get_masterTableView().getColumnByUniqueName("grpName").get_filterFunction());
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

                function tblACA1094Status_onkeydown(sender, e) {
                    if (e.keyCode == 119) {
                        BindACA1094Status();
                        return false;
                    }
                }

                function imgRefresh_OnClientClick(sender) {
                    BindACA1094Status();
                    return false;
                }


            </script>
        </telerik:RadScriptBlock>
        <table id="tblACA1094Status" runat="server" style="table-layout: fixed;" width="100%"
            onkeydown="return tblACA1094Status_onkeydown(this,event);">
            <tr>
                <td>
                    <table id="tbl1094Status" runat="server" style="table-layout: fixed;" width="100%">
                        <tr>
                            <td valign="top" width="40px">
                                <asp:Label ID="lblYear" runat="server" Text="Year"></asp:Label>
                            </td>
                            <td valign="top" width="90px">
                                <telerik:RadComboBox ID="rcbYear" runat="server" Width="80px" DataSourceID="sdsYear"
                                    Filter="StartsWith" DataTextField="report_year" MarkFirstMatch="true" DataValueField="aca_rep_year_id"
                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true">
                                </telerik:RadComboBox>
                            </td>
                            <td width="120px" valign="top">
                                <telerik:RadButton ID="rbGetForms" runat="server" Text="Get Forms - F8" AutoPostBack="false"
                                    OnClientClicked="rbGetForms_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbClear" runat="server" Text="Clear" OnClientClicking="rbClear_OnClientClicking"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rg1094Status" runat="server" AllowSorting="true" Width="100%"
                                    PagerStyle-AlwaysVisible="true" PageSize="10" AllowFilteringByColumn="true" GroupPanelPosition="Top"
                                    ResolvedRenderMode="Classic">
                                    <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                        <ClientEvents OnCommand="rg1094Status_OnCommand" OnGridCreated="rg1094Status_OnGridCreated" />
                                        <Selecting AllowRowSelect="True" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="True" CommandItemDisplay="Top"
                                        HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center" AllowPaging="true">
                                        <CommandItemSettings ShowAddNewRecordButton="false" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="padding-left: 10px; white-space: nowrap;">
                                                        <asp:Label ID="lblACa1094Status" runat="server" Text="ACA 1094 Status" SkinID="NoBold"></asp:Label>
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
                                            <telerik:GridBoundColumn DataField="grpNum" HeaderText="Group Num" SortExpression="grpNum"
                                                ReadOnly="true" UniqueName="grpNum" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%" ItemStyle-VerticalAlign="top" HeaderStyle-Width="80px"
                                                ItemStyle-Width="80px" ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="employer_name" HeaderText="Employer Name" SortExpression="employer_name"
                                                ReadOnly="true" UniqueName="employer_name" CurrentFilterFunction="StartsWith"
                                                AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%" ItemStyle-VerticalAlign="top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="180px" ItemStyle-Width="180px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="fein" HeaderText="FEIN" SortExpression="fein"
                                                ReadOnly="true" UniqueName="fein" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%" ItemStyle-VerticalAlign="top" ItemStyle-Wrap="false"
                                                HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="report" HeaderText="Report" SortExpression="report"
                                                ReadOnly="true" UniqueName="report" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%" ItemStyle-VerticalAlign="top" ItemStyle-Wrap="false"
                                                HeaderStyle-Width="60px" ItemStyle-Width="60px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="no_of_1095" HeaderText="Count" SortExpression="no_of_1095"
                                                ReadOnly="true" UniqueName="no_of_1095" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="60%" ItemStyle-VerticalAlign="top" ItemStyle-Wrap="false"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="50px" ItemStyle-Width="50px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="status" HeaderText="Status" SortExpression="status"
                                                ReadOnly="true" UniqueName="status" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%" ItemStyle-VerticalAlign="top" ItemStyle-Wrap="false"
                                                HeaderStyle-Width="90px" ItemStyle-Width="90px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="status_date" HeaderText="Status Date" SortExpression="status_date"
                                                ReadOnly="true" UniqueName="status_date" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                ItemStyle-VerticalAlign="top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                ItemStyle-Width="80px" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="status_user" HeaderText="Status User" SortExpression="status_user"
                                                ReadOnly="true" UniqueName="status_user" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%" ItemStyle-VerticalAlign="top" ItemStyle-Wrap="false"
                                                HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="lastAcaIrsBchID" HeaderText="IRS Batch ID" SortExpression="lastAcaIrsBchID"
                                                ReadOnly="true" UniqueName="lastAcaIrsBchID" CurrentFilterFunction="StartsWith"
                                                ItemStyle-HorizontalAlign="Right" AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                                ItemStyle-VerticalAlign="top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grpName" HeaderText="Group Name" SortExpression="grpName"
                                                ReadOnly="true" UniqueName="grpName" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%" ItemStyle-VerticalAlign="top" ItemStyle-Wrap="true"
                                                HeaderStyle-Width="180px" ItemStyle-Width="180px">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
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
    </div>
    </form>
</body>
</html>
