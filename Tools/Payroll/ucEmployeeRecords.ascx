<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucEmployeeRecords.ascx.vb"
    Inherits="Tools_Payroll_ucEmployeeRecords" %>
<asp:HiddenField ID="hfPayInterHdrID" runat="server" />
<telerik:RadScriptBlock ID="rsbEmpRecords" runat="server">
    <script type="text/javascript" language="javascript">

        function rgPayInterDetails_OnGridCreated(sender, args) {
            scrollArea = sender.GridDataDiv;
            dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (180 > dataHeight) {
                scrollArea.style.height = dataHeight + "px";
            }
            else {
                scrollArea.style.height = (180 * 0.67) + "px";
            }
        }

    </script>
</telerik:RadScriptBlock>
<table id="tblDetails" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgPayInterDetails" runat="server" DataSourceID="edsPayInterDetails"
                Width="100%" AllowSorting="true">
                <ClientSettings EnablePostBackOnRowClick="false">
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgPayInterDetails_OnGridCreated" />
                </ClientSettings>
                <ExportSettings ExportOnlyData="true" OpenInNewWindow="true">
                    <Excel Format="Xlsx" />
                </ExportSettings>
                <MasterTableView EditMode="InPlace" AutoGenerateColumns="False" DataKeyNames="PAY_INTER_LOAD_DET_ID"
                    CommandItemDisplay="Top" DataSourceID="edsPayInterDetails" AllowMultiColumnSorting="true">
                    <CommandItemSettings ShowExportToExcelButton="true" />
                    <CommandItemTemplate>
                        <table id="tblEmpRecordsCmItmTmplte" runat="server" width="100%">
                            <tr>
                                <td align="left" style="white-space: nowrap;">
                                    <asp:Label ID="lblCmdItemTempl" runat="server" Text="Employee Records"></asp:Label>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 70px;">
                                    <asp:LinkButton ID="lnkEmpRecordClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 63px">
                                    <asp:LinkButton ID="lnkEmpRecordFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="20px" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                </td>
                                <td id="tdExcel" align="right" style="width: 1%; display: none">
                                    <asp:ImageButton ID="imgExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                        CommandName="ExportToExcel" ToolTip="Export To Excel" Width="18px" Height="18px"
                                        Visible="true" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridBoundColumn DataField="FID_SSN" FilterControlAltText="Filter FID_SSN column"
                            HeaderText="Fid SSN" SortExpression="FID_SSN" UniqueName="FID_SSN" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="LAST_NAME" FilterControlAltText="Filter LAST_NAME column"
                            HeaderText="Last Name" SortExpression="LAST_NAME" UniqueName="LAST_NAME" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="SUFFIX" FilterControlAltText="Filter SUFFIX column"
                            HeaderText="Suffix" SortExpression="SUFFIX" UniqueName="SUFFIX" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="30%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="90px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="MIDDLE_INITIAL" FilterControlAltText="Filter MIDDLE_INITIAL column"
                            HeaderText="Middle Initial" SortExpression="MIDDLE_INITIAL" UniqueName="MIDDLE_INITIAL"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="30%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="80px"
                                Wrap="true" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                            HeaderText="First Name" SortExpression="FIRST_NAME" UniqueName="FIRST_NAME" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="BIRTH_DATE" FilterControlAltText="Filter BIRTH_DATE column"
                            DataFormatString="{0:MM-dd-yyyy}" HeaderText="Birth Date" SortExpression="BIRTH_DATE"
                            UniqueName="BIRTH_DATE" DataType="System.DateTime" CurrentFilterFunction="EqualTo"
                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="GENDER" FilterControlAltText="Filter GENDER column"
                            HeaderText="Gender" SortExpression="GENDER" UniqueName="GENDER" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="50%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="MARITAL_STATUS" FilterControlAltText="Filter MARITAL_STATUS column"
                            HeaderText="Marital Status" SortExpression="MARITAL_STATUS" UniqueName="MARITAL_STATUS"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="40%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ADDRESS1" FilterControlAltText="Filter ADDRESS1 column"
                            HeaderText="Address1" SortExpression="ADDRESS1" UniqueName="ADDRESS1" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="75%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="210px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="210px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ADDRESS2" FilterControlAltText="Filter ADDRESS2 column"
                            HeaderText="Address2" SortExpression="ADDRESS2" UniqueName="ADDRESS2" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="75%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="210px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="210px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                            HeaderText="City" SortExpression="CITY" UniqueName="CITY" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="COUNTY" FilterControlAltText="Filter COUNTY column"
                            HeaderText="County" SortExpression="COUNTY" UniqueName="COUNTY" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                            HeaderText="State" SortExpression="STATE" UniqueName="STATE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="50%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                            HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="50%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="EMERGENCY_CONTACT_NAME" FilterControlAltText="Filter EMERGENCY_CONTACT_NAME column"
                            HeaderText="Emergency Contact Name" SortExpression="EMERGENCY_CONTACT_NAME" UniqueName="EMERGENCY_CONTACT_NAME"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                Wrap="true" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="HOME_PHONE" FilterControlAltText="Filter HOME_PHONE column"
                            HeaderText="Home Phone" SortExpression="HOME_PHONE" UniqueName="HOME_PHONE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="125px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="125px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="WORK_PHONE" FilterControlAltText="Filter WORK_PHONE column"
                            HeaderText="Work Phone" SortExpression="WORK_PHONE" UniqueName="WORK_PHONE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="115px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="115px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="EMAIL" FilterControlAltText="Filter EMAIL column"
                            HeaderText="Email" SortExpression="EMAIL" UniqueName="EMAIL" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="CELL" FilterControlAltText="Filter CELL column"
                            HeaderText="Cell" SortExpression="CELL" UniqueName="CELL" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="FAX" FilterControlAltText="Filter FAX column"
                            HeaderText="Fax" SortExpression="FAX" UniqueName="FAX" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="HIRE_DATE" FilterControlAltText="Filter HIRE_DATE column"
                            DataFormatString="{0:MM-dd-yyyy}" HeaderText="Hire Date" SortExpression="HIRE_DATE"
                            UniqueName="HIRE_DATE" DataType="System.DateTime" CurrentFilterFunction="EqualTo"
                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="LOCATION_CODE" FilterControlAltText="Filter LOCATION_CODE column"
                            HeaderText="Location" SortExpression="LOCATION_CODE" UniqueName="LOCATION_CODE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="50%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="JOB_TITLE" FilterControlAltText="Filter JOB_TITLE column"
                            HeaderText="Job Title" SortExpression="JOB_TITLE" UniqueName="JOB_TITLE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="50%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ANNUAL_SALARY" FilterControlAltText="Filter ANNUAL_SALARY column"
                            HeaderText="Annual Salary" SortExpression="ANNUAL_SALARY" UniqueName="ANNUAL_SALARY"
                            DataType="System.Decimal" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                            FilterControlWidth="60%" DataFormatString="{0:n2}">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="FILING_STATUS_TYPE" FilterControlAltText="Filter FILING_STATUS_TYPE column"
                            HeaderText="Filing Status Type" SortExpression="FILING_STATUS_TYPE" UniqueName="FILING_STATUS_TYPE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="50%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="115px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="115px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PAY_TYPE" FilterControlAltText="Filter PAY_TYPE column"
                            HeaderText="Pay Type" SortExpression="PAY_TYPE" UniqueName="PAY_TYPE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="50%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="BASE_RATE" DataType="System.Decimal" FilterControlAltText="Filter BASE_RATE column"
                            HeaderText="Base Rate" SortExpression="BASE_RATE" UniqueName="BASE_RATE" CurrentFilterFunction="EqualTo"
                            AutoPostBackOnFilter="true" FilterControlWidth="50%" DataFormatString="{0:n2}">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="RATE_EFF_DATE" DataType="System.DateTime" FilterControlAltText="Filter RATE_EFF_DATE column"
                            HeaderText="Rate Eff Date" SortExpression="RATE_EFF_DATE" UniqueName="RATE_EFF_DATE"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                            DataFormatString="{0:MM-dd-yyyy}">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="WORK_HOURS_PER_YEAR" FilterControlAltText="Filter WORK_HOURS_PER_YEAR column"
                            HeaderText="Work Hours Per Year" SortExpression="WORK_HOURS_PER_YEAR" UniqueName="WORK_HOURS_PER_YEAR"
                            DataType="System.Int16" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PAYROLL_CYCLE" FilterControlAltText="Filter PAYROLL_CYCLE column"
                            HeaderText="Payroll Cycle" SortExpression="PAYROLL_CYCLE" UniqueName="PAYROLL_CYCLE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="WORK_COMP_CODE" FilterControlAltText="Filter WORK_COMP_CODE column"
                            HeaderText="Work Comp Code" SortExpression="WORK_COMP_CODE" UniqueName="WORK_COMP_CODE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="115px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="115px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="WORK_SITE_CODE" FilterControlAltText="Filter WORK_SITE_CODE column"
                            HeaderText="Work Site Code" SortExpression="WORK_SITE_CODE" UniqueName="WORK_SITE_CODE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="SUTA_STATE" FilterControlAltText="Filter SUTA_STATE column"
                            HeaderText="Suta State" SortExpression="SUTA_STATE" UniqueName="SUTA_STATE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="50%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="COST_CENTER_CODE" FilterControlAltText="Filter COST_CENTER_CODE column"
                            HeaderText="Cost Center Code" SortExpression="COST_CENTER_CODE" UniqueName="COST_CENTER_CODE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="50%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                Wrap="true" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="BANK_NAME" FilterControlAltText="Filter BANK_NAME column"
                            HeaderText="Bank Name" SortExpression="BANK_NAME" UniqueName="BANK_NAME" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ACCOUNT_TYPE" FilterControlAltText="Filter ACCOUNT_TYPE column"
                            HeaderText="Account Type" SortExpression="ACCOUNT_TYPE" UniqueName="ACCOUNT_TYPE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ACCOUNT_NUMBER" FilterControlAltText="Filter ACCOUNT_NUMBER column"
                            HeaderText="Account Number" SortExpression="ACCOUNT_NUMBER" UniqueName="ACCOUNT_NUMBER"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ROUTING_NUMBER" FilterControlAltText="Filter ROUTING_NUMBER column"
                            HeaderText="Routing Number" SortExpression="ROUTING_NUMBER" UniqueName="ROUTING_NUMBER"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                            HeaderText="Grp Num" SortExpression="GRP_NUM" UniqueName="GRP_NUM" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ETHNIC_CODE" FilterControlAltText="Filter ETHNIC_CODE column"
                            HeaderText="Ethnic Code" SortExpression="ETHNIC_CODE" UniqueName="ETHNIC_CODE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                            HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ACA_STATUS" FilterControlAltText="Filter ACA_STATUS column"
                            HeaderText="ACA Status" SortExpression="ACA_STATUS" UniqueName="ACA_STATUS" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="125px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="125px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ACA_EFF_DATE" FilterControlAltText="Filter ACA_EFF_DATE column"
                            HeaderText="ACA Status Eff Date" SortExpression="ACA_EFF_DATE" UniqueName="ACA_EFF_DATE"
                            DataType="System.DateTime" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                            FilterControlWidth="60%" DataFormatString="{0:MM-dd-yyyy}">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="EMPMT_STATUS" FilterControlAltText="Filter EMPMT_STATUS column"
                            HeaderText="Emplymnt Status" SortExpression="EMPMT_STATUS" UniqueName="EMPMT_STATUS"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="125px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="125px" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="EMPMT_EFF_DATE" FilterControlAltText="Filter EMPMT_EFF_DATE column"
                            HeaderText="Emplymnt Status Eff Date" SortExpression="EMPMT_EFF_DATE" UniqueName="EMPMT_EFF_DATE"
                            DataType="System.DateTime" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                            DataFormatString="{0:MM-dd-yyyy}">
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="145px"
                                Wrap="true" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="145px" Wrap="false" />
                        </telerik:GridBoundColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:HiddenField ID="hfErrField" runat="server" Value="" />
            <asp:EntityDataSource ID="edsPayInterDetails" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                EnableFlattening="False" EntitySetName="PAY_INTER_LOAD_DETAILS" Include="PAY_INTER_LOAD_HDRS, PAY_INTER_LOAD_ERRORS"
                OrderBy="it.[LAST_NAME], it.[FIRST_NAME], it.[FID_SSN]">
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
