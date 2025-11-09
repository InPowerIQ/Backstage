<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucACAImport.ascx.vb"
    Inherits="Tools_ucACAImport" %>
<telerik:RadScriptBlock ID="rsbDownloadControl" runat="server">
    <script type="text/javascript" language="javascript">

        //        function rgACABatchError_OnGridCreated(sender, args) {

        //            if (typeof (window.innerWidth) == 'number') {
        //                //Non-IE                  
        //                browserWinHeight = window.innerHeight;
        //            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
        //                //IE 6+ in 'standards compliant mode'                   
        //                browserWinHeight = document.documentElement.clientHeight;
        //            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
        //                //IE 4 compatible                  
        //                browserWinHeight = document.body.clientHeight;
        //            }
        //            browserWinHeight = (browserWinHeight - 200);

        //            var scrollArea = $find("<%= rgACABatchError.ClientID %>").GridDataDiv;
        //            var provdecidedHt = browserWinHeight * 0.2;

        //            if (scrollArea != null) {
        //                var dataHeight = $find("<%= rgACABatchError.ClientID %>").get_masterTableView().get_element().clientHeight;
        //                if (provdecidedHt > dataHeight) {
        //                    scrollArea.style.height = dataHeight + 17 + "px";
        //                }

        //                else {
        //                    scrollArea.style.height = provdecidedHt + "px";
        //                }
        //            }

        //        }

        //        function rgACAErrorDownload_OnGridCreated(sender, args) {
        //            if (typeof (window.innerWidth) == 'number') {
        //                //Non-IE                  
        //                browserWinHeight = window.innerHeight;
        //            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
        //                //IE 6+ in 'standards compliant mode'                   
        //                browserWinHeight = document.documentElement.clientHeight;
        //            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
        //                //IE 4 compatible                  
        //                browserWinHeight = document.body.clientHeight;
        //            }
        //            browserWinHeight = (browserWinHeight - 200);

        //            var scrollArea = $find("<%= rgACAErrorDownload.ClientID %>").GridDataDiv;
        //            var provdecidedHt = browserWinHeight * 0.8;

        //            if (scrollArea != null) {
        //                var dataHeight = $find("<%= rgACAErrorDownload.ClientID %>").get_masterTableView().get_element().clientHeight;
        //                if (provdecidedHt > dataHeight) {
        //                    scrollArea.style.height = dataHeight + 17 + "px";
        //                }

        //                else {
        //                    scrollArea.style.height = provdecidedHt + "px";
        //                }
        //            }

        //        }

      
    </script>
</telerik:RadScriptBlock>
<asp:HiddenField ID="hfACABatchError" runat="server" />
<asp:HiddenField ID="hfACAEmpError" runat="server" />
<asp:HiddenField ID="hfClickedErrorBtn" runat="server" />
<table id="tblRWACABatchErrors" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgACAErrorDownload" runat="server" GroupPanelPosition="Top"
                AutoGenerateColumns="false" AllowPaging="true" ResolvedRenderMode="Classic" AllowAutomaticDeletes="false"
                DataSourceID="sdsACAErrorDownload" Width="100%" AllowAutomaticInserts="true"
                PagerStyle-PageButtonCount="5" AllowAutomaticUpdates="false" HeaderStyle-Font-Bold="true"
                PagerStyle-AlwaysVisible="false" AllowFilteringByColumn="false" AllowSorting="true"
                PageSize="10" PagerStyle-Mode="NextPrevNumericAndAdvanced">
                <ExportSettings ExportOnlyData="true" IgnorePaging="True" OpenInNewWindow="true">
                </ExportSettings>
                <ClientSettings>
                    <ClientEvents OnGridCreated="rgACAErrorDownload_OnGridCreated" />
                    <Scrolling UseStaticHeaders="true" FrozenColumnsCount="4" AllowScroll="true" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="EMP_INT_ID" InsertItemPageIndexAction="ShowItemOnFirstPage"
                    AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                    <CommandItemSettings ShowAddNewRecordButton="false" ShowRefreshButton="false" ShowExportToExcelButton="true"
                        ShowExportToWordButton="false" ShowExportToCsvButton="false" ShowExportToPdfButton="false" />
                    <Columns>
                        <telerik:GridTemplateColumn DataField="EMPLOYEE_FLAG" FilterControlAltText="Filter EMPLOYEE_FLAG_FLAG column"
                            HeaderText="Emp Flag?" SortExpression="EMPLOYEE_FLAG" UniqueName="EMPLOYEE_FLAG"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="40px">
                            <ItemTemplate>
                                <asp:CheckBox ID="chkEmpViewEmpFlag" runat="server" Checked='<%#IIF(Eval("employee_flag")is DBNull.Value,"False",Eval("employee_flag")) %>' />
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridBoundColumn DataField="EMPLOYEE_SSN" FilterControlAltText="Filter EMPLOYEE_SSN column"
                            HeaderText="Emp SSN" SortExpression="EMPLOYEE_SSN" UniqueName="EMPLOYEE_SSN"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="100px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="False" Width="150px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                            HeaderText="First Name" SortExpression="FIRST_NAME" UniqueName="FIRST_NAME" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="100px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="MIDDLE_INITIAL" FilterControlAltText="Filter MIDDLE_INITIAL column"
                            HeaderText="Middle Initial" SortExpression="MIDDLE_INITIAL" UniqueName="MIDDLE_INITIAL"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="40px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="LAST_NAME" FilterControlAltText="Filter LAST_NAME column"
                            HeaderText="Last Name" SortExpression="LAST_NAME" UniqueName="LAST_NAME" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="200px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="SUFFIX" FilterControlAltText="Filter SUFFIX column"
                            HeaderText="Suffix" SortExpression="SUFFIX" UniqueName="SUFFIX" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="30px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="70px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="BIRTH_DATE" DataType="System.DateTime" FilterControlAltText="Filter BIRTH_DATE column"
                            HeaderText="Birth Date" SortExpression="BIRTH_DATE" UniqueName="BIRTH_DATE" CurrentFilterFunction="EqualTo"
                            DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true" FilterControlWidth="80px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="MARTIAL_STATUS" FilterControlAltText="Filter MARTIAL_STATUS column"
                            HeaderText="Marital Status" SortExpression="MARTIAL_STATUS" UniqueName="MARTIAL_STATUS"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="110px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="GENDER" FilterControlAltText="Filter GENDER column"
                            HeaderText="Gender" SortExpression="GENDER" UniqueName="GENDER" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="60px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="HIRE_DATE" DataType="System.DateTime" FilterControlAltText="Filter HIRE_DATE column"
                            HeaderText="Hire Date" SortExpression="HIRE_DATE" UniqueName="HIRE_DATE" CurrentFilterFunction="EqualTo"
                            AutoPostBackOnFilter="true" FilterControlWidth="80px" DataFormatString="{0:MM-dd-yyyy}">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Termination Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" CurrentFilterFunction="EqualTo"
                            AutoPostBackOnFilter="true" FilterControlWidth="80px" DataFormatString="{0:MM-dd-yyyy}">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ADDRESS1" FilterControlAltText="Filter ADDRESS1 column"
                            HeaderText="Address 1" SortExpression="ADDRESS1" UniqueName="ADDRESS1" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="250px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="300px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ADDRESS2" FilterControlAltText="Filter ADDRESS2 column"
                            HeaderText="Address 2" SortExpression="ADDRESS2" UniqueName="ADDRESS2" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="250px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="300px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                            HeaderText="City" SortExpression="CITY" UniqueName="CITY" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="200px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                            HeaderText="State" SortExpression="STATE" UniqueName="STATE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="80px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                            HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="110px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="HOME_PHONE" FilterControlAltText="Filter HOME_PHONE column"
                            HeaderText="Home Phone" SortExpression="HOME_PHONE" UniqueName="HOME_PHONE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="210px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="CELL_PHONE" FilterControlAltText="Filter CELL_PHONE column"
                            HeaderText="Cell" SortExpression="CELL_PHONE" UniqueName="CELL_PHONE" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="210px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="EMAIL" FilterControlAltText="Filter EMAIL column"
                            HeaderText="Email" SortExpression="EMAIL" UniqueName="EMAIL" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="250px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="300px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="BENEFIT_ANNUAL_SALARY" FilterControlAltText="Filter BENEFIT_ANNUAL_SALARY column"
                            HeaderText="Annual Sal" SortExpression="BENEFIT_ANNUAL_SALARY" UniqueName="BENEFIT_ANNUAL_SALARY"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="210px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="BENE_REP_LOC_CODE" FilterControlAltText="Filter BENE_REP_LOC_CODE column"
                            HeaderText="Location" SortExpression="BENE_REP_LOC_CODE" UniqueName="BENE_REP_LOC_CODE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="BEN_CLASS_CODE" FilterControlAltText="Filter BEN_CLASS_CODE column"
                            HeaderText="Benefit Class" SortExpression="BEN_CLASS_CODE" UniqueName="BEN_CLASS_CODE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ACA_STAT_CODE" FilterControlAltText="Filter ACA_STAT_CODE column"
                            HeaderText="ACA Status" SortExpression="ACA_STAT_CODE" UniqueName="ACA_STAT_CODE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="RELATIONSHIP_CODE" FilterControlAltText="Filter RELATIONSHIP_CODE column"
                            HeaderText="Rel Code" SortExpression="RELATIONSHIP_CODE" UniqueName="RELATIONSHIP_CODE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="DEP_SSN" FilterControlAltText="Filter DEP_SSN column"
                            HeaderText="Dep SSN" SortExpression="DEP_SSN" UniqueName="DEP_SSN" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="160px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" Width="200px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PLN_NUM" FilterControlAltText="Filter PLN_NUM column"
                            HeaderText="Pln Num" SortExpression="PLN_NUM" UniqueName="PLN_NUM" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" FilterControlWidth="110px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PLN_EFF_DATE" DataType="System.DateTime" FilterControlAltText="Filter PLN_EFF_DATE column"
                            HeaderText="Pln Eff Date" SortExpression="PLN_EFF_DATE" UniqueName="PLN_EFF_DATE"
                            CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true"
                            FilterControlWidth="80px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PLN_TERM_DATE" DataType="System.DateTime" FilterControlAltText="Filter PLN_TERM_DATE column"
                            HeaderText="Pln Term Date" SortExpression="PLN_TERM_DATE" UniqueName="PLN_TERM_DATE"
                            CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true"
                            FilterControlWidth="80px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PLN_CVG_CODE" FilterControlAltText="Filter PLN_CVG_CODE column"
                            HeaderText="Pln Cvg Code" SortExpression="PLN_CVG_CODE" UniqueName="PLN_CVG_CODE"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PLN_PRT_EFF_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter PLN_PRT_EFF_DATE column" HeaderText="Pln Prt Eff Date"
                            SortExpression="PLN_PRT_EFF_DATE" UniqueName="PLN_PRT_EFF_DATE" CurrentFilterFunction="EqualTo"
                            DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true" FilterControlWidth="80px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PLN_PRT_TRM_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter PLN_PRT_TRM_DATE column" HeaderText="Pln Prt Term Date"
                            SortExpression="PLN_PRT_TRM_DATE" UniqueName="PLN_PRT_TRM_DATE" CurrentFilterFunction="EqualTo"
                            DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true" FilterControlWidth="80px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                        </telerik:GridBoundColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr>
        <td>
            <asp:SqlDataSource ID="sdsACAErrorDownload" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand=" SELECT
                                             aef.emp_int_id
                                              , DECODE (aef.employee_flag , 'Y', 'TRUE'	, 'N', 'FALSE')    employee_flag		                                           
                                              , aef.employee_ssn
                                              , aef.first_name
                                              , aef.middle_initial
                                              , aef.last_name
                                              , aef.suffix
                                              , TO_CHAR(aef.birth_date,'MM-DD-YYYY')          birth_date  
                                              , aef.martial_status
                                              , aef.gender
                                              , TO_CHAR(aef.hire_date,'MM-DD-YYYY')           hire_date   
                                              , TO_CHAR(aef.termination_date,'MM-DD-YYYY')    termination_date 
                                              , aef.address1
                                              , aef.address2
                                              , aef.city
                                              , aef.state
                                              , aef.zip
                                              , aef.home_phone
                                              , aef.cell_phone
                                              , aef.email
                                              , aef.benefit_annual_salary
                                              , aef.bene_rep_loc_code
                                              , aef.ben_class_code  
                                              , aef.aca_stat_code
                                              , aef.relationship_code
                                              , aef.dep_ssn
                                              , aef.pln_num
                                              , TO_CHAR(aef.pln_eff_date,'MM-DD-YYYY')         pln_eff_date 
                                              , TO_CHAR(aef.pln_term_date,'MM-DD-YYYY')        pln_term_date
                                              , aef.pln_cvg_code
                                              , TO_CHAR(aef.pln_prt_eff_date,'MM-DD-YYYY')     pln_prt_eff_date
                                              , TO_CHAR(aef.pln_prt_trm_date,'MM-DD-YYYY')     pln_prt_trm_date                                                                    
                                         FROM
                                              aca_emp_interface aef
                                         WHERE
                                              aef.aca_emp_bch_id = :P_ACA_EMP_BCH_ID
                                              AND                                                                                                                                       
                                              exists (SELECT 
                                                           1
                                                     FROM
                                                            aca_emp_batch_errors aebe
                                                      WHERE
                                                            aebe.aca_emp_bch_id = :P_ACA_EMP_BCH_ID
                                                            AND
                                                            aebe.emp_int_id = aef.emp_int_id                                                            
                                                            AND
                                                            aebe.error_type = :P_ERROR
                                                        )              
                                       ORDER BY
                                               aef.first_name asc,aef.last_name asc">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfACABatchError" PropertyName="Value" Name="P_ACA_EMP_BCH_ID"
                        DefaultValue="0" DbType="Int32" />
                    <asp:ControlParameter ControlID="hfClickedErrorBtn" Name="P_ERROR" DefaultValue="0" />
                </SelectParameters>
            </asp:SqlDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgACABatchError" runat="server" DataSourceID="sdsACABatchError"
                Width="640px" HeaderStyle-Font-Bold="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                <ClientSettings>
                    <ClientEvents OnGridCreated="rgACABatchError_OnGridCreated" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" ScrollHeight="53.8px" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="EMP_BCH_ERR_ID" DataSourceID="sdsACABatchError">
                    <Columns>
                        <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                            HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="550px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="550px" />
                        </telerik:GridBoundColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:SqlDataSource ID="sdsACABatchError" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                        aebe.emp_bch_err_id
                                          ,aebe.description
                                     FROM
                                          aca_emp_batch_errors aebe
                                     WHERE
                                         aebe.aca_emp_bch_id = :P_ACA_EMP_BCH_ID
                                         AND
                                         aebe.emp_int_id =:P_EMP_INT_ID
                                         AND aebe.error_type = :P_ERROR
                                      ORDER BY
                                         aebe.description
                                         ">
                <SelectParameters>
                    <asp:ControlParameter ControlID="rgACAErrorDownload" PropertyName="SelectedValue"
                        Name="P_EMP_INT_ID" DefaultValue="0" />
                    <asp:ControlParameter ControlID="hfACABatchError" PropertyName="Value" Name="P_ACA_EMP_BCH_ID"
                        DefaultValue="0" />
                    <asp:ControlParameter ControlID="hfClickedErrorBtn" Name="P_ERROR" DefaultValue="0"
                        PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
        </td>
    </tr>
</table>
