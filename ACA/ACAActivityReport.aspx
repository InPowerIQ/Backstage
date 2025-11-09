<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACAActivityReport.aspx.vb"
    Inherits="ACA_ACAActivityReport" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpACAActivityReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmACAActivityReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramACAActivityReport" runat="server">
            <%--  <ClientEvents OnRequestStart="onRequestStart" />--%>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblACAActivityReport">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblACAActivityReport" LoadingPanelID="ralpACAActivityReport" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rcbYear">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblACAActivityReport" LoadingPanelID="ralpACAActivityReport" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbACAActivityReport" runat="server">
            <script type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function ACAUpload_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function ACA_GridCreated(sender, args) {
                    var scrollArea = $find(sender.get_id()).GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = $find(sender.get_id()).get_masterTableView().get_element().clientHeight;
                        if (dataHeight < 200) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "300" + "px";
                        }
                    }
                }

                function ACA_BatchGridCreated(sender, args) {
                    var scrollArea = $find(sender.get_id()).GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = $find(sender.get_id()).get_masterTableView().get_element().clientHeight;
                        if (dataHeight < 80) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "150" + "px";
                        }
                    }
                }

                function imgExportExcel_OnClientClick(sender, args) {
                    var yearID = $telerik.findControl($find("<%=rgActivity.ClientID %>").get_element(), "rcbYear").get_value();
                    var year = $telerik.findControl($find("<%=rgActivity.ClientID %>").get_element(), "rcbYear").get_text();
                    var ActiveFlag = $telerik.findControl($find("<%=rgActivity.ClientID %>").get_element(), "rcbActive").get_value();
                    if (year == "") {
                        alert("Please select year");
                        return false;
                    }
                    else {

                        if (sender.id == "rgActivity_ctl00_ctl02_ctl00_imgExportExcel") {
                            PageMethods.GetActivityReport(year, ActiveFlag, yearID, RunReportSuccess, RunReportFailure);
                        }
                        else if (sender.id == "rgCobra_ctl00_ctl02_ctl00_imgExportExcel") {
                            PageMethods.GetCobraReport(year, ActiveFlag, yearID, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.GetRetireeReport(year, ActiveFlag, yearID, RunReportSuccess, RunReportFailure);
                        }

                    }
                }

                function RunReportSuccess(retval) {
                    $find('<%= ralpACAActivityReport.ClientID %>').show('<%= tblACAActivityReport.ClientID %>');
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }

                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find('<%= ralpACAActivityReport.ClientID %>').hide('<%= tblACAActivityReport.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpACAActivityReport.ClientID %>').hide('<%= tblACAActivityReport.ClientID %>');
                    alert(retval.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblACAActivityReport" runat="server" width="100%" style="table-layout: fixed;"
            cellpadding="0" cellspacing="0">
            <tr>
                <td>
                    <table id="tblACAActivity" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgActivity" runat="server" AllowSorting="true" AllowMultiRowSelection="false"
                                    AllowFilteringByColumn="true" DataSourceID="sdsActivity" Width="100%">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings ClientEvents-OnGridCreated="ACA_GridCreated">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" ScrollHeight="500px" />
                                        <Selecting AllowRowSelect="false" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                        <CommandItemTemplate>
                                            <table id="tblCmItmTmplte" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 5px;">
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblYear" runat="server" Text="Select Year :"></asp:Label>
                                                        <telerik:RadComboBox ID="rcbYear" runat="server" AppendDataBoundItems="true" MarkFirstMatch="true"
                                                            EmptyMessage="Select" EnableLoadOnDemand="true" DataSourceID="sdsYear" DataTextField="year"
                                                            TabIndex="1" DataValueField="yearid" Width="110px" Filter="StartsWith" OnSelectedIndexChanged="rcbYear_SelectedIndexChanged"
                                                            OnClientKeyPressing="ACAUpload_OnClientKeyPressing" AutoPostBack="true">
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="white-space: nowrap; padding-left: 10px">
                                                        <asp:Label ID="lblActive" runat="server" Text="Status :"></asp:Label>
                                                        <telerik:RadComboBox ID="rcbActive" runat="server" MarkFirstMatch="true" OnSelectedIndexChanged="rcbActive_SelectedIndexChanged"
                                                            AutoPostBack="true" TabIndex="2" Width="110px" Filter="StartsWith" OnClientKeyPressing="ACAUpload_OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="ACTIVE" Value="ACTIVE" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="SHOW ALL" Value="SHOW ALL" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="white-space: nowrap; width: 100%; padding-left: 280px">
                                                        <asp:Label ID="lblHdrText" runat="server" Text="Activity Report"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <%--<asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>--%>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:ImageButton ID="imgExportExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                            OnClientClick="return imgExportExcel_OnClientClick(this);" Width="18px" Height="18px"
                                                            ToolTip="Export to Excel" />
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group Num" SortExpression="grp_num"
                                                ReadOnly="true" UniqueName="grp_num" FilterControlWidth="75%" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="group_name" HeaderText="Group Name" SortExpression="group_name"
                                                UniqueName="Groupname" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="250px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="employer_name" HeaderText="Employer Name" SortExpression="employer_name"
                                                UniqueName="EmployerName" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="250px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ein" HeaderText="EIN" SortExpression="ein" UniqueName="EIN"
                                                FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="val_req_status" HeaderText="Val Req Status" SortExpression="val_req_status"
                                                UniqueName="ValReqStatus" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="val_req_status_date" HeaderText="Status Date"
                                                SortExpression="val_req_status_date" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                UniqueName="StatusDate" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="val_req_user" HeaderText="Val Req User" SortExpression="val_req_user"
                                                UniqueName="ValReqUser" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="report" HeaderText="Report" SortExpression="report"
                                                UniqueName="Report" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="form_1094_status" HeaderText="1094 Status" SortExpression="form_1094_status"
                                                UniqueName="1094Status" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="no_of_forms" HeaderText="No Of Forms" SortExpression="form_1094_status"
                                                UniqueName="NoOfForms" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                    Width="100px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="print_status" HeaderText="Print Status" SortExpression="print_status"
                                                UniqueName="PrintStatus" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="print_status_date" HeaderText="Print Status Date"
                                                SortExpression="print_status_date" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                UniqueName="PrintStatusDate" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="print_status_user" HeaderText="Print Status User"
                                                SortExpression="print_status_user" UniqueName="PrintStatusUser" FilterControlWidth="80%"
                                                AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="vertical-align: top">
                                            <telerik:RadGrid ID="rgCobra" runat="server" AllowSorting="True" HeaderStyle-HorizontalAlign="Center"
                                                AllowFilteringByColumn="true" AllowPaging="false" HeaderStyle-Font-Bold="true"
                                                AutoGenerateColumns="false" Width="680px" EmptyDataText="No Data Found" CellSpacing="0"
                                                DataSourceID="sdsCobra" GridLines="None">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" Scrolling-SaveScrollPosition="true"
                                                    ClientEvents-OnGridCreated="ACA_BatchGridCreated">
                                                </ClientSettings>
                                                <MasterTableView Width="100%" HeaderStyle-Font-Bold="true" CommandItemDisplay="Top"
                                                    HeaderStyle-HorizontalAlign="Center">
                                                    <CommandItemTemplate>
                                                        <table id="tblCmItmTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 5px;">
                                                                </td>
                                                                <td align="center" style="white-space: nowrap; width: 100%">
                                                                    <asp:Label ID="lblHdrText" runat="server" Text="COBRA"></asp:Label>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <%--<asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>--%>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:ImageButton ID="imgExportExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                                        OnClientClick="return imgExportExcel_OnClientClick(this);" Width="18px" Height="18px"
                                                                        ToolTip="Export to Excel" />
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group Num" SortExpression="grp_num"
                                                            ReadOnly="true" UniqueName="grp_num" FilterControlWidth="75%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="name" HeaderText="Group Name" SortExpression="name"
                                                            UniqueName="Groupname" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="340px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="340px" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="status" HeaderText="Val Req Status" SortExpression="status"
                                                            UniqueName="ValReqStatus" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="180px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td style="vertical-align: top">
                                            <telerik:RadGrid ID="rgRetiree" runat="server" AllowSorting="True" HeaderStyle-HorizontalAlign="Center"
                                                AllowFilteringByColumn="true" AllowPaging="false" HeaderStyle-Font-Bold="true"
                                                AutoGenerateColumns="false" Width="680px" EmptyDataText="No Data Found" CellSpacing="0"
                                                DataSourceID="sdsRetiree" GridLines="None">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" Scrolling-SaveScrollPosition="true"
                                                    ClientEvents-OnGridCreated="ACA_BatchGridCreated">
                                                </ClientSettings>
                                                <MasterTableView Width="100%" HeaderStyle-Font-Bold="true" CommandItemDisplay="Top"
                                                    HeaderStyle-HorizontalAlign="Center">
                                                    <CommandItemTemplate>
                                                        <table id="tblCmItmTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 5px;">
                                                                </td>
                                                                <td align="center" style="white-space: nowrap; width: 100%">
                                                                    <asp:Label ID="lblHdrText" runat="server" Text="RETIREE"></asp:Label>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <%--<asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>--%>
                                                                </td>
                                                                <%--<td align="right" style="white-space: nowrap; width: 63px;">
                                                                <%--<asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>--%>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:ImageButton ID="imgExportExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                                        OnClientClick="return imgExportExcel_OnClientClick(this);" Width="18px" Height="18px"
                                                                        ToolTip="Export to Excel" />
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group Num" SortExpression="grp_num"
                                                            ReadOnly="true" UniqueName="grp_num" FilterControlWidth="75%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="name" HeaderText="Group Name" SortExpression="name"
                                                            UniqueName="Groupname" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="340px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="340px" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="status" HeaderText="Val Req Status" SortExpression="status"
                                                            UniqueName="ValReqStatus" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="180px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
        <asp:SqlDataSource ID="sdsYear" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT 
                                report_year      year
                                , aca_rep_year_id yearid
                            FROM
                                aca_reporting_year
                            ORDER BY year desc"></asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsActivity" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
    tt.grp_num
    , tt.group_name
    , tt.employer_name
    , tt.ein
    , avrh.status                               val_req_status
    , TO_CHAR(avrh.status_date, 'MM-DD-RRRR')   val_req_status_date
    , avrh.processed_user                       val_req_user
    , anr.report
    , DECODE(anr.report
	, '1095B', ( SELECT status FROM aca_1094b WHERE aca_rep_info_id = anr.aca_rep_info_id AND aca_rep_year_id = anr.aca_rep_year_id )
	, '1095C', ( SELECT status FROM aca_1094c_part1_2 WHERE aca_rep_info_id = anr.aca_rep_info_id AND aca_rep_year_id = anr.aca_rep_year_id)
	) form_1094_status
    , DECODE(anr.report
	, '1095B', ( SELECT COUNT(*) FROM aca_1095b_part1_2_3 WHERE aca_ann_rep_id = anr.aca_ann_rep_id )
	, '1095C', ( SELECT COUNT(*) FROM aca_1095c_part1 WHERE aca_ann_rep_id = anr.aca_ann_rep_id )
	) no_of_forms
    , CASE WHEN anr.aca_ann_rep_id IS NOT NULL THEN NVL(apsh.status, 'NEW') ELSE apsh.status END print_status
    , TO_CHAR(apsh.status_date, 'MM-DD-RRRR')   print_status_date
    , apsh.status_user                          print_status_user
FROM
    (
        SELECT
            grp.grp_num
            , grp.name                  group_name
            , ari.employer_name
            , ari.ein
            , ari.aca_rep_info_id
            , ary.aca_rep_year_id
            , (
                SELECT
                    MAX(aca_val_req_his_id)
                FROM
                    aca_val_requests avr
                    JOIN aca_val_req_history avh ON (avh.aca_val_req_id = avr.aca_val_req_id)
                WHERE
                    avr.grp_id =  grp.grp_id
                    AND avr.aca_rep_year_id = ary.aca_rep_year_id
                ) val_req_his_id
            , (
                SELECT
                    MAX(aca_print_sta_his_id)
                FROM
                    aca_annual_reports aar
                    JOIN aca_print_status_history aph ON (aph.aca_ann_rep_id = aar.aca_ann_rep_id)
                WHERE
                    aar.aca_rep_info_id =  ari.aca_rep_info_id
                    AND aar.aca_rep_year_id = ary.aca_rep_year_id
                    AND aar.report IN ('1095C', '1095B')
                ) print_sta_his_id
        FROM
            groups grp
            JOIN aca_reporting_info ari ON (ari.grp_id = grp.grp_id)
            JOIN aca_reporting_year ary ON (ary.aca_rep_year_id = :P_ACA_REP_YEAR_ID)
        WHERE
             (
              :P_ACTIVE = 'ACTIVE' AND ari.active_flag = 'Y'  
                OR 
             :P_ACTIVE = 'SHOW ALL'
             ) 
    ) tt
    LEFT JOIN aca_val_req_history avrh ON (avrh.aca_val_req_his_id = tt.val_req_his_id)
    LEFT JOIN aca_print_status_history apsh ON (apsh.aca_print_sta_his_id = tt.print_sta_his_id)
    LEFT JOIN aca_annual_reports anr  ON ( anr.aca_rep_info_id = tt.aca_rep_info_id AND anr.aca_rep_year_id = tt.aca_rep_year_id AND anr.report IN ('1095C', '1095B'))
ORDER BY
    tt.grp_num
    , tt.ein">
            <SelectParameters>
                <asp:Parameter Name="P_ACA_REP_YEAR_ID" DefaultValue="0" />
            </SelectParameters>
            <SelectParameters>
                <asp:Parameter Name="P_ACTIVE" DefaultValue="ACTIVE" />
            </SelectParameters>
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsCobra" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
    g.name
    , g.grp_num
    , avr.status
FROM
    aca_val_requests avr
    JOIN aca_reporting_info ari ON (avr.grp_id = ari.grp_id)
    JOIN aca_val_benefits avb ON (avr.aca_val_req_id = avb.aca_val_req_id)
    JOIN groups g ON (avr.grp_id = g.grp_id)
WHERE
    avr.aca_rep_year_id = :P_ACA_REP_YEAR_ID
    AND avb.cobra_retiree_type = 'COBRA'
     AND (
              :P_ACTIVE = 'ACTIVE' AND ari.active_flag = 'Y'  
                OR 
             :P_ACTIVE = 'SHOW ALL'
             ) 
GROUP BY
    g.name
    , g.grp_num
    , avr.status
                ORDER BY
                      g.name">
            <SelectParameters>
                <asp:Parameter Name="P_ACA_REP_YEAR_ID" DefaultValue="0" />
            </SelectParameters>
            <SelectParameters>
                <asp:Parameter Name="P_ACTIVE" DefaultValue="ACTIVE" />
            </SelectParameters>
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsRetiree" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
    g.name
    , g.grp_num
    , avr.status
FROM
     aca_val_requests avr
    JOIN aca_reporting_info ari ON (avr.grp_id = ari.grp_id)
    JOIN aca_val_benefits avb ON (avr.aca_val_req_id = avb.aca_val_req_id)
    JOIN groups g ON (avr.grp_id = g.grp_id)
WHERE
    avr.aca_rep_year_id =  :P_ACA_REP_YEAR_ID
    AND avb.cobra_retiree_type = 'RETIREE'
     AND (
              :P_ACTIVE = 'ACTIVE' AND ari.active_flag = 'Y'  
                OR 
             :P_ACTIVE = 'SHOW ALL'
             ) 
GROUP BY
    g.name
    , g.grp_num
    , avr.status
ORDER BY
                      g.name">
            <SelectParameters>
                <asp:Parameter Name="P_ACA_REP_YEAR_ID" DefaultValue="0" />
            </SelectParameters>
            <SelectParameters>
                <asp:Parameter Name="P_ACTIVE" DefaultValue="ACTIVE" />
            </SelectParameters>
        </asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
