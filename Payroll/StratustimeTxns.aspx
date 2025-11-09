<%@ Page Language="VB" AutoEventWireup="false" CodeFile="StratustimeTxns.aspx.vb"
    Inherits="Payroll_StratustimeTxns" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmStratustimeTxns" runat="server">
    <telerik:RadScriptManager ID="rsmStratustime" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpStratustime" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramStratustime" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblStratustime">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblStratustime" LoadingPanelID="ralpStratustime" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbStratustime" runat="server">
        <script language="javascript" type="text/javascript">
            function pageLoad() {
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

            function rgStratustimeBatches_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.92;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 0 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
                if ($find("rgStratustimeBatches").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("rgStratustimeBatches").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            // Resize the grid while resizing the window.
            window.onresize = function () {
                rgStratustimeBatches_OnGridCreated($find("<%= rgStratustimeBatches.ClientID %>"), '');
            }

            function lnkResend_OnClientClick(sender, Index) {
                $find("<%= rgStratustimeBatches.ClientID %>").clearSelectedItems();
                $find("<%= rgStratustimeBatches.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                if (!confirm("Are you sure you want to Resend this Transaction? ") == true) {
                    return false;
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <table width="100%" runat="server" id="tblStratustime" style="table-layout: fixed">
        <tr>
            <td>
                <table>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblFrom" runat="server" Text="From: " Width="50px"></asp:Label>
                        </td>
                        <td width="130px" valign="top">
                            <telerik:RadDatePicker ID="rdpFrom" runat="server" Width="100px" AutoPostBack="false"
                                ValidationGroup="ValidateStratus" MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy"
                                DateInput-TabIndex="1">
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblManFrom" Text="*" ForeColor="Red" runat="server"></asp:Label>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblTo" runat="server" Text="To: "></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadDatePicker ID="rdpTo" runat="server" Width="100px" AutoPostBack="false"
                                ValidationGroup="ValidateStratus" MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy"
                                DateInput-TabIndex="2">
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblManTo" Text="*" ForeColor="Red" runat="server"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadButton ID="rbSearch" runat="server" Text="Search" Width="60px" ValidationGroup="ValidateStratus"
                                TabIndex="3" CausesValidation="true">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="2" valign="top">
                            <span style="color: Red">
                                <asp:RequiredFieldValidator ID="rfvFrom" ValidationGroup="ValidateStratus" Display="Dynamic"
                                    ControlToValidate="rdpFrom" ErrorMessage="Please enter From Date" runat="server">
                                </asp:RequiredFieldValidator></span>
                        </td>
                        <td colspan="2" valign="top">
                            <span style="color: Red">
                                <asp:RequiredFieldValidator ID="rfvTo" ValidationGroup="ValidateStratus" Display="Dynamic"
                                    ControlToValidate="rdpTo" ErrorMessage="Please enter To Date" runat="server">
                                </asp:RequiredFieldValidator></span>
                        </td>
                        <td>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgStratustimeBatches" runat="server" Width="100%" AllowFilteringByColumn="true"
                    AllowSorting="true" DataSourceID="sdsStratustimeBatches" AutoGenerateColumns="false"
                    AllowPaging="true" PageSize="20" GridLines="None" GroupPanelPosition="Top" HeaderStyle-HorizontalAlign="Center">
                    <GroupingSettings CaseSensitive="false" />
                    <ExportSettings Excel-Format="Xlsx" ExportOnlyData="true" OpenInNewWindow="true">
                    </ExportSettings>
                    <ClientSettings>
                        <Selecting AllowRowSelect="true" />
                        <Scrolling AllowScroll="True" UseStaticHeaders="true" FrozenColumnsCount="4" SaveScrollPosition="true" />
                        <ClientEvents OnGridCreated="rgStratustimeBatches_OnGridCreated" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" DataKeyNames="sta_time_txn_id"
                        CommandItemDisplay="Top">
                        <CommandItemSettings ShowExportToExcelButton="true" ShowAddNewRecordButton="false"
                            ShowRefreshButton="true" RefreshText="" />
                        <Columns>
                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="false">
                                <ItemTemplate>
                                    <asp:LinkButton ID="lnkResend" runat="server" ForeColor="#0000ff" CommandName="Resend"
                                        ToolTip="Resend Transaction" Text="Resend"></asp:LinkButton>
                                </ItemTemplate>
                                <HeaderStyle Width="70px" />
                                <ItemStyle Width="70px" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridBoundColumn DataField="sta_time_bch_id" FilterControlAltText="Filter sta_time_bch_id column"
                                HeaderText="Batch Id" SortExpression="sta_time_bch_id" UniqueName="sta_time_bch_id"
                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" Width="100px" Wrap="false" />
                                <ItemStyle Width="100px" Wrap="false" VerticalAlign="Top" HorizontalAlign="Right" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="batch_date" FilterControlAltText="Filter batch_date column"
                                HeaderText="Batch Date" SortExpression="batch_date" UniqueName="batch_date" CurrentFilterFunction="EqualTo"
                                AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy hh:mm:ss}">
                                <HeaderStyle Font-Bold="True" Width="125px" Wrap="false" />
                                <ItemStyle Width="125px" HorizontalAlign="Center" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                HeaderText="Status" SortExpression="status" UniqueName="status" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" Width="90px" Wrap="false" />
                                <ItemStyle Width="90px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                HeaderText="Group Num" SortExpression="grp_num" UniqueName="grp_num" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" Width="90px" Wrap="false" />
                                <ItemStyle Width="90px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                HeaderText="Group" SortExpression="name" UniqueName="name" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" Width="250px" Wrap="false" />
                                <ItemStyle Width="250px" Wrap="true" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="operation" FilterControlAltText="Filter operation column"
                                HeaderText="Operation" SortExpression="operation" UniqueName="operation" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" Width="90px" Wrap="false" />
                                <ItemStyle Width="90px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="first_name" FilterControlAltText="Filter first_name column"
                                HeaderText="First Name" SortExpression="first_name" UniqueName="first_name" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" Width="200px" Wrap="false" />
                                <ItemStyle Width="200px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="last_name" FilterControlAltText="Filter last_name column"
                                HeaderText="Last Name" SortExpression="last_name" UniqueName="last_name" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" Width="200px" Wrap="false" />
                                <ItemStyle Width="200px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="title" FilterControlAltText="Filter title column"
                                HeaderText="Title" SortExpression="title" UniqueName="title" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" Width="200px" Wrap="false" />
                                <ItemStyle Width="200px" Wrap="true" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="employee_number" FilterControlAltText="Filter employee_number column"
                                HeaderText="Emp Number" SortExpression="employee_number" UniqueName="employee_number"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" Width="100px" Wrap="false" />
                                <ItemStyle Width="100px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="empStatus" FilterControlAltText="Filter empStatus column"
                                HeaderText="Emp Status" SortExpression="empStatus" UniqueName="empStatus" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" Width="100px" Wrap="false" />
                                <ItemStyle Width="100px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="hire_date" FilterControlAltText="Filter hire_date column"
                                HeaderText="Hire Date" SortExpression="hire_date" UniqueName="hire_date" CurrentFilterFunction="EqualTo"
                                AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy}">
                                <HeaderStyle Font-Bold="True" Width="100px" Wrap="false" />
                                <ItemStyle Width="100px" HorizontalAlign="Center" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="term_date" FilterControlAltText="Filter term_date column"
                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Term Date"
                                SortExpression="term_date" UniqueName="term_date" DataFormatString="{0:MM-dd-yyyy}">
                                <HeaderStyle Font-Bold="True" Width="100px" Wrap="false" />
                                <ItemStyle Width="100px" HorizontalAlign="Center" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="address_1" FilterControlAltText="Filter address_1 column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Address 1"
                                SortExpression="address_1" UniqueName="address_1">
                                <HeaderStyle Font-Bold="True" Width="200px" Wrap="false" />
                                <ItemStyle Width="200px" Wrap="true" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="address_2" FilterControlAltText="Filter address_2 column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="address 2"
                                SortExpression="address_2" UniqueName="address_2">
                                <HeaderStyle Font-Bold="True" Width="200px" Wrap="false" />
                                <ItemStyle Width="200px" Wrap="true" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="city" FilterControlAltText="Filter city column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="City"
                                SortExpression="city" UniqueName="city">
                                <HeaderStyle Font-Bold="True" Width="150px" Wrap="false" />
                                <ItemStyle Width="150px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="state" FilterControlAltText="Filter state column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="State"
                                SortExpression="state" UniqueName="state">
                                <HeaderStyle Font-Bold="True" Width="100px" Wrap="false" />
                                <ItemStyle Width="100px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="zip" FilterControlAltText="Filter zip column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Zip"
                                SortExpression="zip" UniqueName="zip">
                                <HeaderStyle Font-Bold="True" Width="120px" Wrap="false" />
                                <ItemStyle Width="120px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="salary_type" FilterControlAltText="Filter salary_type column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Salary Type"
                                SortExpression="salary_type" UniqueName="salary_type">
                                <HeaderStyle Font-Bold="True" Width="100px" Wrap="false" />
                                <ItemStyle Width="100px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="pay_rate" FilterControlAltText="Filter pay_rate column"
                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="Pay Rate"
                                SortExpression="pay_rate" UniqueName="pay_rate">
                                <HeaderStyle Font-Bold="True" Width="100px" Wrap="false" />
                                <ItemStyle Width="100px" Wrap="false" VerticalAlign="Top" HorizontalAlign="Right" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="pay_rate_eff_date" FilterControlAltText="Filter pay_rate_eff_date column"
                                HeaderText="Pay Rate Eff Date" SortExpression="pay_rate_eff_date" UniqueName="pay_rate_eff_date"
                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy}">
                                <HeaderStyle Font-Bold="True" Width="110px" Wrap="false" />
                                <ItemStyle Width="110px" HorizontalAlign="Center" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="ssn" FilterControlAltText="Filter ssn column"
                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="SSN"
                                SortExpression="ssn" UniqueName="ssn">
                                <HeaderStyle Font-Bold="True" Width="100px" Wrap="false" />
                                <ItemStyle Width="100px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="source" FilterControlAltText="Filter source column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Source"
                                SortExpression="source" UniqueName="source">
                                <HeaderStyle Font-Bold="True" Width="100px" Wrap="false" />
                                <ItemStyle Width="100px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="cost_center_code" FilterControlAltText="Filter cost_center_code column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Cost Center Code"
                                SortExpression="cost_center_code" UniqueName="cost_center_code">
                                <HeaderStyle Font-Bold="True" Width="110px" Wrap="false" />
                                <ItemStyle Width="110px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="work_site_code" FilterControlAltText="Filter work_site_code column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Work Site Code"
                                SortExpression="work_site_code" UniqueName="work_site_code">
                                <HeaderStyle Font-Bold="True" Width="110px" Wrap="false" />
                                <ItemStyle Width="110px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="department_code" FilterControlAltText="Filter department_code column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Department Code"
                                SortExpression="department_code" UniqueName="department_code">
                                <HeaderStyle Font-Bold="True" Width="120px" Wrap="false" />
                                <ItemStyle Width="120px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="emp_pay_info_id" FilterControlAltText="Filter emp_pay_info_id column"
                                HeaderText="Pay Info Id" SortExpression="emp_pay_info_id" UniqueName="emp_pay_info_id"
                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                <HeaderStyle Font-Bold="True" Width="100px" Wrap="false" />
                                <ItemStyle Width="100px" Wrap="false" VerticalAlign="Top" HorizontalAlign="Right" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Batch Desc"
                                SortExpression="description" UniqueName="description">
                                <HeaderStyle Font-Bold="True" Width="250px" Wrap="false" />
                                <ItemStyle Width="250px" Wrap="true" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="failed_reason" FilterControlAltText="Filter failed_reason column"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Failed Reason"
                                SortExpression="failed_reason" UniqueName="failed_reason">
                                <HeaderStyle Font-Bold="True" Width="400px" Wrap="false" />
                                <ItemStyle Width="400px" Wrap="true" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:SqlDataSource ID="sdsStratustimeBatches" runat="server" ProviderName="System.Data.OracleClient"
                    SelectCommand="SELECT
                                                                        st.sta_time_txn_id
                                                                        ,st.status
                                                                        ,g.grp_num
                                                                        ,g.name
                                                                        ,st.operation
                                                                        ,st.first_name
                                                                        ,st.last_name
                                                                        ,st.middle_initial
                                                                        ,st.title
                                                                        ,st.employee_number
                                                                        ,st.employee_status empStatus
                                                                        ,st.hire_date
                                                                        ,st.employment_term_date  term_date
                                                                        ,st.address_1
                                                                        ,st.address_2
                                                                        ,st.city
                                                                        ,st.state
                                                                        ,st.zip
                                                                        ,st.salary_type
                                                                        ,st.pay_rate
                                                                        , (SELECT prh.effective_date FROM payroll_rate_history prh WHERE prh.pay_rate_history_id = st.pay_rate_history_id) pay_rate_eff_date 
                                                                        ,st.ssn
                                                                        ,st.source
                                                                        ,st.cost_center_code
                                                                        ,st.work_site_code
                                                                        ,st.department_code
                                                                        ,st.sta_time_bch_id
                                                                        ,st.emp_pay_info_id
                                                                        ,st.last_update_date
                                                                        ,st.failed_reason                                                                        
                                                                        ,sb.batch_date
                                                                        ,sb.description
                                                                 FROM
                                                                        stratustime_txns st	
                                                                        LEFT JOIN stratustime_batches sb	ON   (sb.sta_time_bch_id = st.sta_time_bch_id)
                                                                        JOIN emp_payroll_info epi ON (epi.emp_pay_info_id = st.emp_pay_info_id)
                                                                        JOIN group_insured gi	ON   (gi.grp_ins_id = epi.grp_ins_id)
                                                                        JOIN groups	g	ON   (g.grp_id = gi.grp_id)
                                                                 WHERE
                                                                        TRUNC(st.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
                                                                        ORDER BY sb.batch_date DESC, sb.sta_time_bch_id DESC">
                    <SelectParameters>
                        <asp:ControlParameter ControlID="rdpFrom" DbType="Date" Name="P_FROM_DATE" PropertyName="SelectedDate" />
                        <asp:ControlParameter ControlID="rdpTo" DbType="Date" Name="P_TO_DATE" PropertyName="SelectedDate" />
                    </SelectParameters>
                </asp:SqlDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
