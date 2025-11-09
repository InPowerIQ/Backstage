<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CovidTestBatches.aspx.vb" Inherits="PM_CovidTestBatches" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCovidTestBatches" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCovidTestBatchs" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCovidTestBatches" runat="server">
            </telerik:RadAjaxLoadingPanel>          
            <telerik:RadScriptBlock ID="rsbCovidTestBatches" runat="server">
                <script language="javascript" type="text/javascript">
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });                      
                        BindBatchDetails();                        
                    }

                    function BindBatchDetails() {
                        var masterTableView = $find("<%= rgCovidTestBatches.ClientID%>").get_masterTableView();
                        $find("<%= ralpCovidTestBatches.ClientID %>").show("<%= tblCovidTestBatches.ClientID %>");
                        var filterExpressionsAsSQL = getFilterExpression($find("<%=rgCovidTestBatches.ClientID %>"));
                        PageMethods.GetBatchDetails(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), filterExpressionsAsSQL, GetBatchDetailsSuccess, GetBatchDetailsFailure);
                    }

                    function GetBatchDetailsSuccess(result) {
                        var rgCovidTestBatches = $find("<%= rgCovidTestBatches.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg.split("|")[0] == "SUCCESS") {
                                rgCovidTestBatches.set_virtualItemCount(result[0].rowCount);
                                rgCovidTestBatches.set_dataSource(result);
                                rgCovidTestBatches.clearSelectedItems();
                                rgCovidTestBatches.dataBind();
                                rgCovidTestBatches_OnGridCreated($find("<%= rgCovidTestBatches.ClientID%>"), '');
                                if (rgCovidTestBatches.get_selectedItems().length == 0)
                                    rgCovidTestBatches.selectItem(rgCovidTestBatches.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(result.ErrMsg);
                            }
                        }
                        else {
                            BindBatchEmptyGrid();
                        }
                        $find("<%= ralpCovidTestBatches.ClientID %>").hide("<%= tblCovidTestBatches.ClientID %>");
                    }

                    function GetBatchDetailsFailure() {
                        $find("<%= ralpCovidTestBatches.ClientID %>").hide("<%= tblCovidTestBatches.ClientID %>");
                        alert(result.ErrMsg);
                    }

                    function getFilterExpression(sender) {
                        var FilterExpressionQuery = "";
                        var l_filterExpression = "";

                        var filterRow = $telerik.$($find("<%=rgCovidTestBatches.ClientID %>").get_element()).find(".rgFilterRow");

                        var BchId = $telerik.findElement(filterRow[0], "BchId");
                        var ImpDate = $telerik.findElement(filterRow[0], "ImpDate");
                        var HcName = $telerik.findElement(filterRow[0], "HcName");
                        var ProviderName = $telerik.findElement(filterRow[0], "ProviderName");
                        var DxCode = $telerik.findElement(filterRow[0], "DxCode");
                        var GrpName = $telerik.findElement(filterRow[0], "GrpName");
                        var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
                        var MedCnt = $telerik.findElement(filterRow[0], "MedCnt");
                        var ClmCnt = $telerik.findElement(filterRow[0], "ClmCnt");
                        var UserName = $telerik.findElement(filterRow[0], "UserName");

                        if (BchId.value != "") {
                            FilterExpressionQuery = getFilterQuery("BchId", BchId.value, sender.get_masterTableView().getColumnByUniqueName("BchId").get_filterFunction());
                             if (FilterExpressionQuery != "") {
                                 l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                             }
                         }
                        if (ImpDate.value != "") {
                            FilterExpressionQuery = getFilterQuery("ImpDate", ImpDate.value, sender.get_masterTableView().getColumnByUniqueName("ImpDate").get_filterFunction());
                             if (FilterExpressionQuery != "") {
                                 l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                             }
                         }
                        if (HcName.value != "") {
                            FilterExpressionQuery = getFilterQuery("HcName", HcName.value, sender.get_masterTableView().getColumnByUniqueName("HcName").get_filterFunction());
                             if (FilterExpressionQuery != "") {
                                 l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                             }
                         }
                        if (ProviderName.value != "") {
                            FilterExpressionQuery = getFilterQuery("ProviderName", ProviderName.value, sender.get_masterTableView().getColumnByUniqueName("ProviderName").get_filterFunction());
                             if (FilterExpressionQuery != "") {
                                 l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                             }
                         }
                        if (DxCode.value != "") {
                            FilterExpressionQuery = getFilterQuery("DxCode", DxCode.value, sender.get_masterTableView().getColumnByUniqueName("DxCode").get_filterFunction());
                             if (FilterExpressionQuery != "") {
                                 l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                             }
                         }
                        if (GrpName.value != "") {
                            FilterExpressionQuery = getFilterQuery("GrpName", GrpName.value, sender.get_masterTableView().getColumnByUniqueName("GrpName").get_filterFunction());
                             if (FilterExpressionQuery != "") {
                                 l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                             }
                         }
                        if (GrpNum.value != "") {
                            FilterExpressionQuery = getFilterQuery("GrpNum", GrpNum.value, sender.get_masterTableView().getColumnByUniqueName("GrpNum").get_filterFunction());
                             if (FilterExpressionQuery != "") {
                                 l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                             }
                        }
                        if (MedCnt.value != "") {
                            FilterExpressionQuery = getFilterQuery("MedCnt", MedCnt.value, sender.get_masterTableView().getColumnByUniqueName("MedCnt").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (ClmCnt.value != "") {
                            FilterExpressionQuery = getFilterQuery("ClmCnt", ClmCnt.value, sender.get_masterTableView().getColumnByUniqueName("ClmCnt").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                        if (UserName.value != "") {
                            FilterExpressionQuery = getFilterQuery("UserName", UserName.value, sender.get_masterTableView().getColumnByUniqueName("UserName").get_filterFunction());
                            if (FilterExpressionQuery != "") {
                                l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                            }
                        }
                         return l_filterExpression;
                    }

                    function rgCovidTestBatches_OnCommand(sender, args) {
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid" ) {
                            BindBatchDetails();
                        }
                        args.set_cancel(true);
                    }

                    function rgCovidTestBatches_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (dataHeight < 200) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = 250 + "px";
                            }
                        }      
                    }
                    function rgCovidTestBatches_OnRowSelected(sender, args, Index) {
                        BindErrorDetails();
                    }

                    function BindErrorDetails() {
                        $find("<%= ralpCovidTestBatches.ClientID %>").show("<%= tblCovidTestBatches.ClientID %>");
                          var masterTableView = $find("<%= rgError.ClientID%>").get_masterTableView();
                          var rgCovidTestBatches = $find("<%= rgCovidTestBatches.ClientID%>").get_masterTableView();
                        var BchId = rgCovidTestBatches.get_selectedItems(0)[0].getDataKeyValue("BchId");
                        PageMethods.GetBatchError(BchId, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), GetBatchErrorSuccess, GetBatchErrorFailure);
                    }

                    function GetBatchErrorSuccess(result) {
                        var rgError = $find("<%= rgError.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgError.set_virtualItemCount(result[0].RowCount);
                                rgError.set_dataSource(result);                               
                                rgError.dataBind();                                
                            }
                            else if (result[0].ErrMsg == "NO RECORD") {
                                rgError.set_virtualItemCount(0);
                                rgError.set_dataSource(new Array());
                                rgError.dataBind();
                            }
                        }                       
                        else {
                            BindErrorEmptygrid();
                        }
                        rgError_OnGridCreated($find("<%= rgError.ClientID %>"), '');
                        $find("<%= ralpCovidTestBatches.ClientID %>").hide("<%= tblCovidTestBatches.ClientID %>");
                        return false;
                    }

                    function rgError_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (dataHeight < 200) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = 250 + "px";
                            }
                        }
                    }

                    function rgError_OnCommand(sender, args) {
                        args.set_cancel(true);
                    }

                    function GetBatchErrorFailure(result) {
                        $find("<%= ralpCovidTestBatches.ClientID %>").hide("<%= tblCovidTestBatches.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function lnkViewAttach_OnClientClick(sender, Index) {
                        $find("<%= ralpCovidTestBatches.ClientID %>").show("<%= rgCovidTestBatches.ClientID %>");
                        var rgCovidTestBatches = $find("<%= rgCovidTestBatches.ClientID %>").get_masterTableView().get_dataItems()[Index];
                        var Index = sender.getAttribute("Index");
                        var AttId = $find("<%=rgCovidTestBatches.ClientID %>").get_masterTableView().get_dataItems()[Index].getDataKeyValue("AttId");
                        wsBackStage.GetAttachmentImage(AttId, RunAttachmentViewSuccess, RunAttachmentViewFailure);
                        return false;
                    }
                    function RunAttachmentViewSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfAttId.ClientID %>").value = retval.split("|")[1];
                            document.getElementById("<%= btnViewAttach.ClientID %>").click();
                            $find("<%= ralpCovidTestBatches.ClientID %>").hide("<%= rgCovidTestBatches.ClientID %>");
                            return false;                            

                        }
                        else {
                            alert(retval.split("|")[0]);
                        }
                        $find("<%= ralpCovidTestBatches.ClientID %>").hide("<%= rgCovidTestBatches.ClientID %>");
                    }

                    function RunAttachmentViewFailure(retval) {
                        $find("<%= ralpCovidTestBatches.ClientID %>").hide("<%= rgCovidTestBatches.ClientID %>");
                        alert(retval.get_message());
                    }

                    function BindBatchEmptyGrid() {
                        var rgCovidTestBatches = $find("<%= rgCovidTestBatches.ClientID %>").get_masterTableView();
                        rgCovidTestBatches.clearSelectedItems();
                        rgCovidTestBatches.set_virtualItemCount(0);
                        rgCovidTestBatches.set_dataSource(new Array());
                        rgCovidTestBatches.dataBind();
                       rgCovidTestBatches_OnGridCreated($find("<%= rgCovidTestBatches.ClientID %>"), "");                    
                    }

                    function rgCovidTestBatches_OnRowDataBound(sender, args, Index) {
                        var Index = args.get_item().get_itemIndex();
                        document.getElementById("<%= hfAttId.ClientID %>").value = $find("<%=rgCovidTestBatches.ClientID %>").get_masterTableView().get_dataItems()[Index].getDataKeyValue("AttId");
                        var loadMsg = $find("<%=rgCovidTestBatches.ClientID %>").get_masterTableView().get_dataItems()[Index].getDataKeyValue("LoadMsg");
                        var lnkMessage = args.get_item().findElement("lnkMessage");
                        var lnkViewAttach = args.get_item().findElement("lnkViewAttach");
                        var lblMessage = args.get_item().findElement("lblMessage");
                        if (loadMsg == "SUCCESS") {
                            lnkMessage.style.display = "none"
                            lblMessage.innerHTML = "SUCCESS"
                        }
                        else {
                            lnkMessage.style.display = ""
                            lblMessage.innerHTML = ""
                        }
                        if (args.get_item().findElement("lnkMessage") != null) {
                            document.getElementById(args.get_item().findElement("lnkMessage").id).setAttribute("Index", Index);
                            document.getElementById(args.get_item().findElement("lnkMessage").id).setAttribute("onclick", "javascript:return lnkViewMessage_OnClientClick(this)");
                        }
                        if (args.get_item().findElement("lnkViewAttach") != null) {
                            document.getElementById(args.get_item().findElement("lnkViewAttach").id).setAttribute("Index", Index);
                            document.getElementById(args.get_item().findElement("lnkViewAttach").id).setAttribute("onclick", "javascript:return lnkViewAttach_OnClientClick(this)");
                        }
                    }

                   function lnkViewMessage_OnClientClick(sender, Index) {
                       var rgCovidTestBatches = $find("<%= rgCovidTestBatches.ClientID %>").get_masterTableView().get_dataItems()[Index];
                       var Index = sender.getAttribute("Index");
                       var loadMsg = $find("<%=rgCovidTestBatches.ClientID %>").get_masterTableView().get_dataItems()[Index].getDataKeyValue("LoadMsg");
                       document.getElementById("<%= lblCovidMessage.ClientID%>").innerHTML = loadMsg
                        $find("<%=rwCovidMessage.ClientID%>").show();
                        return false;
                    }

                    function imgRefresh_OnClientClick(sender) {                       
                        BindBatchDetails();                                               
                        return false;
                    }

                    function lbClearFilter_OnClientClick(sender) {
                        clearFilterCovidTestBatches();
                        return false;
                    }

                    function clearFilterCovidTestBatches() {
                        var filterRow = $telerik.$($find("<%=rgCovidTestBatches.ClientID %>").get_element()).find(".rgFilterRow");
                        var rgCovidTestBatches = $find("<%= rgCovidTestBatches.ClientID %>");
                        rgCovidTestBatches.get_masterTableView().get_filterExpressions().clear();

                        $telerik.findElement(filterRow[0], "ImpDate").value="";
                        $telerik.findElement(filterRow[0], "BchId").value = "";
                        $telerik.findElement(filterRow[0], "HcName").value = "";
                        $telerik.findElement(filterRow[0], "ProviderName").value = "";
                        $telerik.findElement(filterRow[0], "DxCode").value = "";
                        $telerik.findElement(filterRow[0], "GrpName").value = "";
                        $telerik.findElement(filterRow[0], "GrpNum").value = "";
                        $telerik.findElement(filterRow[0], "MedCnt").value = "";
                        $telerik.findElement(filterRow[0], "ClmCnt").value = "";
                        $telerik.findElement(filterRow[0], "UserName").value = "";
                        BindBatchDetails();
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
                    
                </script>
            </telerik:RadScriptBlock>
            <table id="tblCovidTestBatches" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                      <table id="tblCovidBatches" runat="server" width="100%" style="table-layout:fixed;">
                       <tr>
                        <td> 
                        <telerik:RadGrid ID="rgCovidTestBatches" runat="server" Width="100%" AllowSorting="true" AutoGenerateColumns="false"
                            AllowPaging="true" PagerStyle-Mode="NumericPages" PageSize="15" AllowFilteringByColumn="true">
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnGridCreated="rgCovidTestBatches_OnGridCreated" OnCommand="rgCovidTestBatches_OnCommand" OnRowSelected="rgCovidTestBatches_OnRowSelected"  OnRowDataBound="rgCovidTestBatches_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false"  HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ClientDataKeyNames="BchId,ImpDate,HcName,ProviderName,
                               DxCode,GrpName,GrpNum,MedCnt,ClmCnt,LoadMsg,AttId,UserName" AllowMultiColumnSorting="true" CommandItemDisplay="Top" AllowFilteringByColumn="true">       
                                <NoRecordsTemplate>
                                    <center>
                                        No records to display
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblCovidBatches" runat="server" width="100%">
                                        <tr>
                                            <td style="white-space:nowrap; align-content:initial" align="right">
                                                <asp:LinkButton ID="lnkClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lbClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>                                             
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                     Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                           </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                               <Columns>
                                    <telerik:GridBoundColumn DataField="BchId" HeaderText="Batch No" SortExpression="BchId"
                                        ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" UniqueName="BchId" 
                                        FilterControlAltText="Filter BchId column" FilterControlWidth="70px" CurrentFilterFunction="StartsWith"
                                         AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Middle" Width="90px" />
                                        <HeaderStyle Width="90px" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                     <telerik:GridBoundColumn DataField="GrpNum" HeaderText="Group Num" SortExpression="GrpNum"
                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="GrpNum"
                                          FilterControlAltText="Filter GrpNum column" FilterControlWidth="80px" CurrentFilterFunction="StartsWith"
                                          AndCurrentFilterFunction="StartsWith"  AutoPostBackOnFilter="true">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="100px" />
                                        <HeaderStyle Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="GrpName" HeaderText="Group Name" SortExpression="GrpName"
                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="GrpName"
                                        FilterControlAltText="Filter GrpName column" FilterControlWidth="100px" CurrentFilterFunction="StartsWith"
                                         AndCurrentFilterFunction="StartsWith"  AutoPostBackOnFilter="true">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="130px" />
                                        <HeaderStyle Width="130px" />
                                    </telerik:GridBoundColumn>
                                     <telerik:GridBoundColumn DataField="HcName" HeaderText="Health Center Name" SortExpression="HcName"
                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="HcName"
                                         FilterControlAltText="Filter HcName column" FilterControlWidth="100px" CurrentFilterFunction="StartsWith"
                                          AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="130px" />
                                        <HeaderStyle Width="130px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ProviderName" HeaderText="Provider" SortExpression="ProviderName"
                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="ProviderName"
                                        FilterControlAltText="Filter ProviderName column" FilterControlWidth="100px" CurrentFilterFunction="StartsWith"
                                         AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="130px" />
                                        <HeaderStyle Width="130px" />
                                    </telerik:GridBoundColumn>                                     
                                    <telerik:GridBoundColumn DataField="DxCode" HeaderText="DX Code" SortExpression="DxCode"
                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="DxCode"
                                        FilterControlAltText="Filter DxCode column" FilterControlWidth="100px" CurrentFilterFunction="StartsWith"
                                         AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="120px" />
                                        <HeaderStyle Width="120px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="UserName" HeaderText="User Name" SortExpression="UserName"
                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="UserName"
                                         FilterControlAltText="Filter UserName column" FilterControlWidth="80px" CurrentFilterFunction="StartsWith"
                                         AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="100px" />
                                        <HeaderStyle Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ImpDate" HeaderText="Imported Date" SortExpression="ImpDate"
                                        ItemStyle-HorizontalAlign="center" HeaderStyle-Font-Bold="true" UniqueName="ImpDate"
                                        FilterControlAltText="Filter ImpDate column" FilterControlWidth="110px" CurrentFilterFunction="StartsWith"
                                         AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="130px" />
                                        <HeaderStyle Width="130px" />
                                    </telerik:GridBoundColumn>  
                                     <telerik:GridTemplateColumn HeaderText="Message" DataField="LoadMsg" UniqueName="LoadMsg"  HeaderStyle-Font-Bold="true" AllowFiltering="false">
                                                                <ItemStyle HorizontalAlign="Center" Width="50px" Font-Bold="false" />
                                                                <HeaderStyle Width="50px" HorizontalAlign="Center"  />
                                                                 <ItemTemplate>
                                                                     <asp:Label ID="lblMessage" runat="server" SkinID="NoBold"></asp:Label>
                                                                     <asp:LinkButton ID="lnkMessage" runat="server" Text="Message"
                                                                                          Width="18px" Height="18px" ForeColor="Blue"/>
                                                                  </ItemTemplate>                                                                
                                                            </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="MedCnt" HeaderText="Imported Lines" SortExpression="MedCnt"
                                        ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true" UniqueName="MedCnt"
                                        FilterControlAltText="Filter MedCnt column" FilterControlWidth="50px" CurrentFilterFunction="StartsWith"
                                         AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Middle" Width="70px" />
                                        <HeaderStyle Width="70px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ClmCnt" HeaderText="Claim Counts" SortExpression="ClmCnt"
                                        ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true" UniqueName="ClmCnt"
                                        FilterControlAltText="Filter ClmCnt column" FilterControlWidth="50px" CurrentFilterFunction="StartsWith"
                                         AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Middle" Width="70px" />
                                        <HeaderStyle Width="70px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn  HeaderText="Imported Files" 
                                        ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" AllowFiltering="false" >
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="50px" Font-Bold="false" />
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkViewAttach" runat="server" Text="View"
                                                Width="18px" Height="18px" ForeColor="Blue" OnClientClick="return lnkViewAttach_OnClientClick(this);" />
                                        </ItemTemplate>
                                        <HeaderStyle Width="50px" />
                                    </telerik:GridTemplateColumn>
                                </Columns>
                            </MasterTableView>
                          </telerik:RadGrid>
                           </td>
                         </tr>
                      </table>
                      <table id="tblError" runat="server" width="100%" style="table-layout:fixed">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgError" runat="server" Width="100%" AllowSorting="true" 
                                        AllowPaging="true" PagerStyle-Mode="NumericPages" PageSize="15">
                                        <ClientSettings>
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="rgError_OnGridCreated" OnCommand="rgError_OnCommand"/>
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="center">
                                            <NoRecordsTemplate>
                                                <center>
                                                    No records to display
                                                </center>                                         
                                            </NoRecordsTemplate>
                                             <Columns>
                                                    <telerik:GridBoundColumn DataField="ErrorDescription" HeaderText="Errors" SortExpression="ErrorDescription"
                                                        ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" UniqueName="">
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="100px" />
                                                        <HeaderStyle Width="100px" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                              </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                         <telerik:RadWindow ID="rwCovidMessage" runat="server" VisibleStatusbar="false" Behaviors="Move,Close" Width="500px"
                                                    Height="280px" EnableShadow="true" KeepInScreenBounds="true" Modal="true" Skin="Web20" Title="Error Message">
                                                    <ContentTemplate>
                                                        <table id="tbl" runat="server">
                                                            <tr>
                                                                <td>
                                                                    <asp:Label ID="lblCovidMessage" runat="server" SkinID="NoBold" Text="Message"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ContentTemplate>
                                                </telerik:RadWindow>
                        <asp:Button ID="btnViewAttach" runat="server" Style="display: none" />
                        <asp:HiddenField ID="hfAttId" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
