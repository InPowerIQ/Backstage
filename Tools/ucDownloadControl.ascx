<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucDownloadControl.ascx.vb"
    Inherits="Tools_ucDownloadControl" %>
<telerik:RadScriptBlock ID="rsbDownloadControl" runat="server">
    <script type="text/javascript" language="javascript">
        var browserWinHeight;
        function rgBatchErrors_OnGridCreated(sender, args) {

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
            browserWinHeight = (browserWinHeight - 200);

            var scrollArea = $find("<%= rgBatchErrors.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.2;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgBatchErrors.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                }
            }

        }

        function rgStuIntErrors_OnGridCreated(sender, args) {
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
            browserWinHeight = (browserWinHeight - 200);

            var scrollArea = $find("<%= rgStuIntErrors.ClientID %>").GridDataDiv;
            var provdecidedHt = browserWinHeight * 0.8;

            if (scrollArea != null) {
                var dataHeight = $find("<%= rgStuIntErrors.ClientID %>").get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }

                else {
                    scrollArea.style.height = provdecidedHt + "px";
                }
            }

        }

      
    </script>
</telerik:RadScriptBlock>
<table id="tblDownloadControl" runat="server" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgStuIntErrors" runat="server" CellSpacing="-1" DataSourceID="edsStuIntError"
                AllowFilteringByColumn="true" PagerStyle-PageButtonCount="5" PagerStyle-Mode="NextPrevNumericAndAdvanced"
                PagerStyle-AlwaysVisible="false" AllowAutomaticDeletes="true" AllowAutomaticInserts="true"
                AllowSorting="true" AllowAutomaticUpdates="true" GridLines="None" GroupPanelPosition="Top"
                ResolvedRenderMode="Classic" HeaderStyle-Font-Bold="true" AllowPaging="true"
                PageSize="10" Width="850px">
                <ClientSettings EnablePostBackOnRowClick="true">
                    <ClientEvents OnGridCreated="rgStuIntErrors_OnGridCreated" />
                    <Scrolling AllowScroll="true" FrozenColumnsCount="1" UseStaticHeaders="true" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="STU_INT_ID" DataSourceID="edsStuIntError"
                    InsertItemPageIndexAction="ShowItemOnFirstPage">
                    <Columns>
                        <telerik:GridBoundColumn DataField="STUDENT_ID" FilterControlAltText="Filter STUDENT_ID column"
                            HeaderText="Student Id" SortExpression="STUDENT_ID" UniqueName="STUDENT_ID" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="100px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="LAST_NAME" FilterControlAltText="Filter LAST_NAME column"
                            HeaderText="Last Name" SortExpression="LAST_NAME" UniqueName="LAST_NAME" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="175px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="MIDDLE_INITIAL" FilterControlAltText="Filter MIDDLE_INITIAL column"
                            HeaderText="Middle Initial" SortExpression="MIDDLE_INITIAL" UniqueName="MIDDLE_INITIAL"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="50px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                            HeaderText="First Name" SortExpression="STUDENT_INTERFACE.FIRST_NAME" UniqueName="FIRST_NAME"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="175px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="BIRTH_DATE" DataType="System.DateTime" FilterControlAltText="Filter BIRTH_DATE column"
                            HeaderText="Birth Date" SortExpression="BIRTH_DATE" UniqueName="BIRTH_DATE" DataFormatString="{0:MM-dd-yyyy}"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="60px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="GENDER" FilterControlAltText="Filter GENDER column"
                            HeaderText="Gender" SortExpression="GENDER" UniqueName="GENDER" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="60px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="MARITAL_STATUS" FilterControlAltText="Filter MARITAL_STATUS column"
                            HeaderText="Marital Status" SortExpression="MARITAL_STATUS" UniqueName="MARITAL_STATUS"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="100px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ENROLLMENT_DATE" DataType="System.DateTime" FilterControlAltText="Filter ENROLLMENT_DATE column"
                            HeaderText="Enrollment Date" SortExpression="ENROLLMENT_DATE" UniqueName="ENROLLMENT_DATE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="60px"
                            DataFormatString="{0:MM-dd-yyyy}">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ENROLLMENT_TYPE" FilterControlAltText="Filter ENROLLMENT_TYPE column"
                            HeaderText="Enrollment Type" SortExpression="ENROLLMENT_TYPE" UniqueName="ENROLLMENT_TYPE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="100px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="SSN" FilterControlAltText="Filter SSN column"
                            HeaderText="SSN" SortExpression="SSN" UniqueName="SSN" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="130px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" Width="200px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="EMAIL" FilterControlAltText="Filter EMAIL column"
                            HeaderText="Email" SortExpression="EMAIL" UniqueName="EMAIL" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="185px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="300px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="CELL" FilterControlAltText="Filter CELL column"
                            HeaderText="Cell" SortExpression="CELL" UniqueName="CELL" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="175px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="175px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PHONE" FilterControlAltText="Filter PHONE column"
                            HeaderText="Phone" SortExpression="PHONE" UniqueName="PHONE" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="175px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="175px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="CLASS" FilterControlAltText="Filter CLASS column"
                            HeaderText="Class" SortExpression="CLASS" UniqueName="CLASS" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="175px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="SCHOOL_OF_STUDY" FilterControlAltText="Filter SCHOOL_OF_STUDY column"
                            HeaderText="School Of Study" SortExpression="SCHOOL_OF_STUDY" UniqueName="SCHOOL_OF_STUDY"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="185px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="300px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ON_CAMPUS_HOUSING" FilterControlAltText="Filter ON_CAMPUS_HOUSING column"
                            HeaderText="On Campus Housing" SortExpression="ON_CAMPUS_HOUSING" UniqueName="ON_CAMPUS_HOUSING"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="185px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="SPORT" FilterControlAltText="Filter SPORT column"
                            HeaderText="Sport" SortExpression="SPORT" UniqueName="SPORT" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="200px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="SPORT_POSITION" FilterControlAltText="Filter SPORT_POSITION column"
                            HeaderText="Sport Position" SortExpression="SPORT_POSITION" UniqueName="SPORT_POSITION"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="145px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="200px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="INTERNATIONAL_STUDENT_FLAG" FilterControlAltText="Filter INTERNATIONAL_STUDENT_FLAG column"
                            HeaderText="Int Student?" SortExpression="INTERNATIONAL_STUDENT_FLAG" UniqueName="INTERNATIONAL_STUDENT_FLAG"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ADDRESS1" FilterControlAltText="Filter ADDRESS1 column"
                            HeaderText="Address 1" SortExpression="ADDRESS1" UniqueName="ADDRESS1" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="185px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="300px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ADDRESS2" FilterControlAltText="Filter ADDRESS2 column"
                            HeaderText="Address 2" SortExpression="ADDRESS2" UniqueName="ADDRESS2" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="185px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="300px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                            HeaderText="City" SortExpression="CITY" UniqueName="CITY" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="185px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                            HeaderText="State/Province" SortExpression="STATE" UniqueName="STATE" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="85px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                            HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="100px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PRI_EMERGENCY_CONTACT" FilterControlAltText="Filter PRI_EMERGENCY_CONTACT column"
                            HeaderText="Pri Emergency Contact" SortExpression="PRI_EMERGENCY_CONTACT" UniqueName="PRI_EMERGENCY_CONTACT"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PRI_CONTACT_RELATIONSHIP" FilterControlAltText="Filter PRI_CONTACT_RELATIONSHIP column"
                            HeaderText="Pri Contact Relationship" SortExpression="PRI_CONTACT_RELATIONSHIP"
                            UniqueName="PRI_CONTACT_RELATIONSHIP" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                            FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PRI_CONTACT_CELL_PHONE" FilterControlAltText="Filter PRI_CONTACT_CELL_PHONE column"
                            HeaderText="Pri Contact Cell Phone" SortExpression="PRI_CONTACT_CELL_PHONE" UniqueName="PRI_CONTACT_CELL_PHONE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PRI_CONTACT_WORK_PHONE" FilterControlAltText="Filter PRI_CONTACT_WORK_PHONE column"
                            HeaderText="Pri Contact Work Phone" SortExpression="PRI_CONTACT_WORK_PHONE" UniqueName="PRI_CONTACT_WORK_PHONE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PRI_CONTACT_HOME_PHONE" FilterControlAltText="Filter PRI_CONTACT_HOME_PHONE column"
                            HeaderText="Pri Contact Home Phone" SortExpression="PRI_CONTACT_HOME_PHONE" UniqueName="PRI_CONTACT_HOME_PHONE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PAR_GUARD_FIRST_NAME" FilterControlAltText="Filter PAR_GUARD_FIRST_NAME column"
                            HeaderText="Parent/Guardian F Name" SortExpression="PAR_GUARD_FIRST_NAME" UniqueName="PAR_GUARD_FIRST_NAME"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PAR_GUARD_LAST_NAME" FilterControlAltText="Filter PAR_GUARD_LAST_NAME column"
                            HeaderText="Parent/Guardian L Name" SortExpression="PAR_GUARD_LAST_NAME" UniqueName="PAR_GUARD_LAST_NAME"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PAR_GUARD_RELATIONSHIP" FilterControlAltText="Filter PAR_GUARD_RELATIONSHIP column"
                            HeaderText="Relation" SortExpression="PAR_GUARD_RELATIONSHIP" UniqueName="PAR_GUARD_RELATIONSHIP"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PAR_GUARD_GENDER" FilterControlAltText="Filter PAR_GUARD_GENDER column"
                            HeaderText="Par Guard Gender" SortExpression="PAR_GUARD_GENDER" UniqueName="PAR_GUARD_GENDER"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="100px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PAR_GUARD_MARITAL_STATUS" FilterControlAltText="Filter PAR_GUARD_MARITAL_STATUS column"
                            HeaderText="Par Guard Marital Status" SortExpression="PAR_GUARD_MARITAL_STATUS"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="125px"
                            UniqueName="PAR_GUARD_MARITAL_STATUS">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PERMANENT_ADDRESS1" FilterControlAltText="Filter PERMANENT_ADDRESS1 column"
                            HeaderText="Address 1" SortExpression="PERMANENT_ADDRESS1" UniqueName="PERMANENT_ADDRESS1"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="200px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="300px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PERMANENT_ADDRESS2" FilterControlAltText="Filter PERMANENT_ADDRESS2 column"
                            HeaderText="Address 2" SortExpression="PERMANENT_ADDRESS2" UniqueName="PERMANENT_ADDRESS2"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="200px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="300px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PERMANENT_CITY" FilterControlAltText="Filter PERMANENT_CITY column"
                            HeaderText="City" SortExpression="PERMANENT_CITY" UniqueName="PERMANENT_CITY"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PERMANENT_STATE" FilterControlAltText="Filter PERMANENT_STATE column"
                            HeaderText="State/Province" SortExpression="PERMANENT_STATE" UniqueName="PERMANENT_STATE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="90px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PERMANENT_ZIP" FilterControlAltText="Filter PERMANENT_ZIP column"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="100px"
                            HeaderText="Zip" SortExpression="PERMANENT_ZIP" UniqueName="PERMANENT_ZIP">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="PERMANENT_COUNTRY" FilterControlAltText="Filter PERMANENT_COUNTRY column"
                            HeaderText="Country" SortExpression="PERMANENT_COUNTRY" UniqueName="PERMANENT_COUNTRY"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="125px">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridBoundColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsStuIntError" runat="server" ConnectionString="name=PMGroupDownloadEntities"
                DefaultContainerName="PMGroupDownloadEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="STUDENT_INTERFACE">
            </asp:EntityDataSource>
        </td>
    </tr>
    <tr>
        <td align="right">
            <telerik:RadButton ID="rbExpErrRecords" runat="server" Text="Export Error Records">
            </telerik:RadButton>
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgBatchErrors" runat="server" DataSourceID="edsStuBatchErrors"
                Width="640px" HeaderStyle-Font-Bold="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                <ClientSettings>
                    <ClientEvents OnGridCreated="rgBatchErrors_OnGridCreated" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" ScrollHeight="53.8px" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="STU_ERR_ID" DataSourceID="edsStuBatchErrors">
                    <Columns>
                        <telerik:GridBoundColumn DataField="SYSTEM_ERROR_FLAG" FilterControlAltText="Filter SYSTEM_ERROR_FLAG column"
                            HeaderText="Sys Err?" SortExpression="SYSTEM_ERROR_FLAG" UniqueName="SYSTEM_ERROR_FLAG">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="60px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                            HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="550px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="550px" />
                        </telerik:GridBoundColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsStuBatchErrors" runat="server" ConnectionString="name=PMGroupDownloadEntities"
                DefaultContainerName="PMGroupDownloadEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="STUDENT_BATCH_ERRORS">
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
