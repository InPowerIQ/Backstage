<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucClaimOtherRMI.ascx.vb"
    Inherits="Tools_ucClaimOtherRMI" %>
<telerik:RadWindow ID="rwOtherRMI" runat="server" Modal="true" Title="Other RMIs for this patient"
    KeepInScreenBounds="true" CenterIfModal="true" VisibleStatusbar="false" Behaviors="Resize,Move,Close"
    Height="500px" Width="950px" OnClientShow="rwOtherRMI_OnClientShow" OnClientClose="rwOtherRMI_OnClientClose">
    <Shortcuts>
        <telerik:WindowShortcut CommandName="Close" Shortcut="Esc" />
    </Shortcuts>
    <ContentTemplate>
        <table id="tblOthRMI" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:Label ID="lblOthHdr" runat="server" Text="Other RMIs for this patient"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgOtherRMI" runat="server" Width="100%" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic" AllowFilteringByColumn="true" AllowSorting="true">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="True" ScrollHeight="250px" FrozenColumnsCount="3" />
                            <ClientEvents OnGridCreated="rgOtherRMI_GridCreated" OnRowSelected="rgOtherRMI_OnRowSelected"
                                OnCommand="rgOtherRMI_OnCommand" OnDataBound="rgOtherRMI_OnDataBound" OnRowDataBound="rgOtherRMI_OnRowDataBound" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="RMINo" CommandItemDisplay="Top">
                            <NoRecordsTemplate>
                                No records to display.
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblCmdOtherRMI" runat="server" width="100%">
                                    <tr>
                                        <td align="right" style="white-space: nowrap; width: 100%;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 20px;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                OnClientClick="return imgRefresh_OnClientClick (this);" Width="18px" Height="18px"
                                                ToolTip="Refresh" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" UniqueName="View" AllowFiltering="false">
                                    <HeaderStyle VerticalAlign="Top" Wrap="false" Width="35px"></HeaderStyle>
                                    <ItemStyle HorizontalAlign="Center" Wrap="false" Width="35px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="comments" HeaderText="Examiner Comments" UniqueName="comments"
                                    CurrentFilterFunction="StartsWith" HeaderStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" SortExpression="comments" FilterControlAltText="Filter comments column"
                                    FilterControlWidth="72%" AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="RMINo" HeaderText="RMI Number" UniqueName="RMINo"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter RMINo column"
                                    FilterControlWidth="72%" AutoPostBackOnFilter="true" SortExpression="RMINo" HeaderStyle-Width="100px"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Right">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="claimRef" HeaderText="Claim Ref" UniqueName="claimRef"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter claimRef column"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" SortExpression="claimRef"
                                    HeaderStyle-Width="150px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="recipient" HeaderText="Recipient" UniqueName="Recipient"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter Recipient column"
                                    FilterControlWidth="72%" AutoPostBackOnFilter="true" SortExpression="Recipient"
                                    HeaderStyle-Width="130px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="true" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-HorizontalAlign="Left">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="status" HeaderText="Status" UniqueName="status"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter status column"
                                    FilterControlWidth="72%" AutoPostBackOnFilter="true" SortExpression="status"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="130px" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ssn" HeaderText="Other Prov SSN" UniqueName="ssn"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter ssn column" FilterControlWidth="72%"
                                    AutoPostBackOnFilter="true" SortExpression="ssn" ItemStyle-HorizontalAlign="Left"
                                    HeaderStyle-Width="120px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PtyName" HeaderText="Other Provider Name" UniqueName="PtyName"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter PtyName column"
                                    FilterControlWidth="72%" AutoPostBackOnFilter="true" SortExpression="PtyName"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Address" HeaderText="Other Provider Address"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter Address column"
                                    FilterControlWidth="72%" AutoPostBackOnFilter="true" SortExpression="Address"
                                    UniqueName="Address" ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="150px"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="rmiDate" HeaderText="RMI Date" DataFormatString="{0:MM-dd-yyyy}"
                                    FilterControlWidth="80%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                    SortExpression="rmiDate" FilterDateFormat="MM-dd-yyyy" UniqueName="rmiDate" ItemStyle-HorizontalAlign="Center"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="100px" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false"
                                    ReadOnly="true">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="requester" HeaderText="Requester" UniqueName="requester"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter requester column"
                                    FilterControlWidth="72%" AutoPostBackOnFilter="true" SortExpression="requester"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="PrintedDate" HeaderText="Printed Date" AutoPostBackOnFilter="true"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" PickerType="None"
                                    SortExpression="PrintedDate" FilterDateFormat="MM-dd-yyyy" UniqueName="PrintedDate"
                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="100px"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                    ItemStyle-Wrap="false" ReadOnly="true">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="RecComments" HeaderText="Receiver Comments" UniqueName="RecComments"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter RecComments column"
                                    AutoPostBackOnFilter="true" SortExpression="RecComments" FilterControlWidth="72%"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="ReceivedDate" HeaderText="Received Date" AutoPostBackOnFilter="true"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" PickerType="None"
                                    SortExpression="ReceivedDate" FilterDateFormat="MM-dd-yyyy" UniqueName="ReceivedDate"
                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="100px"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                    ItemStyle-Wrap="false" ReadOnly="true">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridBoundColumn DataField="receiver" HeaderText="Receiver" UniqueName="receiver"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter receiver column"
                                    FilterControlWidth="72%" AutoPostBackOnFilter="true" SortExpression="receiver"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="RouteDate" HeaderText="Route Date" AutoPostBackOnFilter="true"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" PickerType="None"
                                    SortExpression="RouteDate" FilterDateFormat="MM-dd-yyyy" UniqueName="RouteDate"
                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="100px"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                    ItemStyle-Wrap="false" ReadOnly="true">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="RoutedDate" HeaderText="Routed Date" AutoPostBackOnFilter="true"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" PickerType="None"
                                    SortExpression="RoutedDate" FilterDateFormat="MM-dd-yyyy" UniqueName="RoutedDate"
                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="100px"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                    ItemStyle-Wrap="false" ReadOnly="true">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="VoidDate" HeaderText="Void Date" AutoPostBackOnFilter="true"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" PickerType="None"
                                    SortExpression="VoidDate" FilterDateFormat="MM-dd-yyyy" UniqueName="VoidDate"
                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="100px"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                    ItemStyle-Wrap="false" ReadOnly="true">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="DenialDate" HeaderText="Denial Date" AutoPostBackOnFilter="true"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" PickerType="None"
                                    SortExpression="DenialDate" FilterDateFormat="MM-dd-yyyy" UniqueName="DenialDate"
                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="100px"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                    ItemStyle-Wrap="false" ReadOnly="true">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="DeniedDate" HeaderText="Denied Date" AutoPostBackOnFilter="true"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                    DataType="System.DateTime" CurrentFilterFunction="EqualTo" PickerType="None"
                                    SortExpression="DeniedDate" FilterDateFormat="MM-dd-yyyy" UniqueName="DeniedDate"
                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="100px"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                    ItemStyle-Wrap="false" ReadOnly="true">
                                </telerik:GridDateTimeColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblOthDet" runat="server" Text="Details">
                    </asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgOthRmiDet" runat="server" Width="100%" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic" AllowFilteringByColumn="true">
                        <ClientSettings ClientEvents-OnCommand="rgOthRmiDet_OnCommand" ClientEvents-OnGridCreated="rgOthRmiDet_GridCreated">
                            <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                            <ClientEvents />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top">
                            <NoRecordsTemplate>
                                No records to display.
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblCmdOtherRMIDet" runat="server" width="100%">
                                    <tr>
                                        <td align="right" style="white-space: nowrap; width: 100%;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkClearFilterRMIDet_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 20px;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                OnClientClick="return imgRefreshRMIDet_OnClientClick (this);" Width="18px" Height="18px"
                                                ToolTip="Refresh" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="rmi_sequence" HeaderText="Seq" UniqueName="rmi_sequence"
                                    FilterControlWidth="72%" HeaderStyle-Width="70px" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Right"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="rmi_code" HeaderText="RMI Code" UniqueName="rmi_code"
                                    FilterControlWidth="75%" HeaderStyle-Width="100px" HeaderStyle-HorizontalAlign="Center"
                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Left"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="examiner_comment" HeaderText="Additional RMI Info(Prints on the RMI)"
                                    UniqueName="examiner_comment" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    FilterControlWidth="80%" HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Left"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadAjaxLoadingPanel ID="ralpclmOtherRMI" runat="server">
</telerik:RadAjaxLoadingPanel>
<asp:HiddenField ID="hfRMIReportName" runat="server" />
<asp:Button ID="btnOtherRMI" runat="server" Style="display: none" />
<asp:HiddenField ID="hfClaimHdrId" runat="server" />
<asp:HiddenField ID="hfPatientPtyID" runat="server" />
<asp:HiddenField ID="hfRMIMemberName" runat="server" />
<asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
<telerik:RadScriptBlock ID="rsbOtherRMI" runat="server">
    <script type="text/javascript">
        function rgOtherRMI_OnCommand(sender, args) {
            args.set_cancel(true);
            if ((args.get_commandName() == "Filter") || (args.get_commandName() == "Sort")) {
                BindOtherRMI();
                return false;
            }
        }

        function imgRefresh_OnClientClick(sender) {
            BindOtherRMI();
            return false;
        }

        function BindOtherRMI() {
            $find("<%= ralpclmOtherRMI.ClientID %>").show("<%= tblOthRMI.ClientID %>");
            var filterExpressionsAsSQL = getRMIFilterExp($find("<%=rgOtherRMI.ClientID %>"));
            var sortExpressionsAsSQL = $find("<%= rgOtherRMI.ClientID %>").get_masterTableView().get_sortExpressions().toString();
            wsClaims.GetOtherRMIHdrs(filterExpressionsAsSQL, sortExpressionsAsSQL, document.getElementById("<%= hfClaimHdrId.ClientID%>").value, document.getElementById("<%= hfPatientPtyID.ClientID%>").value, GetRMIHdrSuccess, GetRMIHdrFailure);
        }

        function getRMIFilterExp(sender) {
            var FilterExpressionQuery = "";
            var l_filterExpression = "";
            var filterRow = $telerik.$($find("<%=rgOtherRMI.ClientID %>").get_element()).find(".rgFilterRow");
            var comments = $telerik.findElement(filterRow[0], "comments");
            var RMINo = $telerik.findElement(filterRow[0], "RMINo");
            var claimRef = $telerik.findElement(filterRow[0], "claimRef");
            var Recipient = $telerik.findElement(filterRow[0], "Recipient");
            var status = $telerik.findElement(filterRow[0], "status");
            var ssn = $telerik.findElement(filterRow[0], "ssn");
            var PtyName = $telerik.findElement(filterRow[0], "PtyName");
            var Address = $telerik.findElement(filterRow[0], "Address");
            var rmiDate = $telerik.findElement(filterRow[0], "rmiDate");
            var requester = $telerik.findElement(filterRow[0], "requester");
            var PrintedDate = $telerik.findElement(filterRow[0], "PrintedDate");
            var RecComments = $telerik.findElement(filterRow[0], "RecComments");
            var ReceivedDate = $telerik.findElement(filterRow[0], "ReceivedDate");
            var receiver = $telerik.findElement(filterRow[0], "receiver");
            var RouteDate = $telerik.findElement(filterRow[0], "RouteDate");
            var RoutedDate = $telerik.findElement(filterRow[0], "RoutedDate");
            var VoidDate = $telerik.findElement(filterRow[0], "VoidDate");
            var DenialDate = $telerik.findElement(filterRow[0], "DenialDate");
            var DeniedDate = $telerik.findElement(filterRow[0], "DeniedDate");

            if (comments.value != "") {
                FilterExpressionQuery = getFilterQuery("comments", comments.value, sender.get_masterTableView().getColumnByUniqueName("comments").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (RMINo.value != "") {
                FilterExpressionQuery = getFilterQuery("RMINo", RMINo.value, sender.get_masterTableView().getColumnByUniqueName("RMINo").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (claimRef.value != "") {
                FilterExpressionQuery = getFilterQuery("claimRef", claimRef.value, sender.get_masterTableView().getColumnByUniqueName("claimRef").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (Recipient.value != "") {
                FilterExpressionQuery = getFilterQuery("Recipient", Recipient.value, sender.get_masterTableView().getColumnByUniqueName("Recipient").get_filterFunction());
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
            if (ssn.value != "") {
                FilterExpressionQuery = getFilterQuery("ssn", ssn.value, sender.get_masterTableView().getColumnByUniqueName("ssn").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (PtyName.value != "") {
                FilterExpressionQuery = getFilterQuery("PtyName", PtyName.value, sender.get_masterTableView().getColumnByUniqueName("PtyName").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (Address.value != "") {
                FilterExpressionQuery = getFilterQuery("Address", Address.value, sender.get_masterTableView().getColumnByUniqueName("Address").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (rmiDate.value != "") {
                FilterExpressionQuery = getFilterQuery("rmiDate", new Date(rmiDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("rmiDate").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (requester.value != "") {
                FilterExpressionQuery = getFilterQuery("requester", requester.value, sender.get_masterTableView().getColumnByUniqueName("requester").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (PrintedDate.value != "") {
                FilterExpressionQuery = getFilterQuery("PrintedDate", new Date(PrintedDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("PrintedDate").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (RecComments.value != "") {
                FilterExpressionQuery = getFilterQuery("RecComments", RMINo.value, sender.get_masterTableView().getColumnByUniqueName("RecComments").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (ReceivedDate.value != "") {
                FilterExpressionQuery = getFilterQuery("ReceivedDate", new Date(ReceivedDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("ReceivedDate").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (receiver.value != "") {
                FilterExpressionQuery = getFilterQuery("receiver", receiver.value, sender.get_masterTableView().getColumnByUniqueName("receiver").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (RouteDate.value != "") {
                FilterExpressionQuery = getFilterQuery("RouteDate", new Date(RouteDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("RouteDate").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (RoutedDate.value != "") {
                FilterExpressionQuery = getFilterQuery("RoutedDate", new Date(RoutedDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("RoutedDate").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (RMINo.value != "") {
                FilterExpressionQuery = getFilterQuery("RMINo", RMINo.value, sender.get_masterTableView().getColumnByUniqueName("RMINo").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (VoidDate.value != "") {
                FilterExpressionQuery = getFilterQuery("VoidDate", new Date(VoidDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("VoidDate").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (DenialDate.value != "") {
                FilterExpressionQuery = getFilterQuery("DenialDate", new Date(DenialDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("DenialDate").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (DeniedDate.value != "") {
                FilterExpressionQuery = getFilterQuery("DeniedDate", new Date(DeniedDate.value).format("dd-MMM-yy"), sender.get_masterTableView().getColumnByUniqueName("DeniedDate").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            return l_filterExpression;
        }

        function lnkClearFilter_OnClientClick(sender) {
            var filterRow = $telerik.$($find("<%=rgOtherRMI.ClientID %>").get_element()).find(".rgFilterRow");

            $telerik.findElement(filterRow[0], "comments").value = "";
            $telerik.findElement(filterRow[0], "RMINo").value = "";
            $telerik.findElement(filterRow[0], "claimRef").value = "";
            $telerik.findElement(filterRow[0], "Recipient").value = "";
            $telerik.findElement(filterRow[0], "status").value = "";
            $telerik.findElement(filterRow[0], "ssn").value = "";
            $telerik.findElement(filterRow[0], "PtyName").value = "";
            $telerik.findElement(filterRow[0], "Address").value = "";
            $telerik.findElement(filterRow[0], "rmiDate").value = "";
            $telerik.findElement(filterRow[0], "requester").value = "";
            $telerik.findElement(filterRow[0], "PrintedDate").value = "";
            $telerik.findElement(filterRow[0], "RecComments").value = "";
            $telerik.findElement(filterRow[0], "ReceivedDate").value = "";
            $telerik.findElement(filterRow[0], "receiver").value = "";
            $telerik.findElement(filterRow[0], "RouteDate").value = "";
            $telerik.findElement(filterRow[0], "RoutedDate").value = "";
            $telerik.findElement(filterRow[0], "VoidDate").value = "";
            $telerik.findElement(filterRow[0], "DenialDate").value = "";
            $telerik.findElement(filterRow[0], "DeniedDate").value = "";
            BindOtherRMI();
            return false;
        }
        //OtherRMIDetail
        function lnkClearFilterRMIDet_OnClientClick() {
            var filterRow = $telerik.$($find("<%=rgOthRmiDet.ClientID %>").get_element()).find(".rgFilterRow");
            $telerik.findElement(filterRow[0], "rmi_sequence").value = "";
            $telerik.findElement(filterRow[0], "rmi_code").value = "";
            $telerik.findElement(filterRow[0], "examiner_comment").value = "";
            BindOtherRMIDet();
            return false;
        }

        function imgRefreshRMIDet_OnClientClick(sender) {
            BindOtherRMIDet();
            return false;
        }

        function rgOthRmiDet_OnCommand(sender, args) {
            args.set_cancel(true);
            if (args.get_commandName() == "Filter") {
                BindOtherRMIDet();
                return false;
            }
        }

        function BindOtherRMIDet() {
            $find("<%= ralpclmOtherRMI.ClientID %>").show("<%= tblOthRMI.ClientID %>");
            var filterExpRMIDet = getRMIFilterExpDet($find("<%=rgOthRmiDet.ClientID %>"));
            wsClaims.GetOtherRMIDetails(filterExpRMIDet, RMINo, GetRMISuccess, GetRMIFailure);
        }

        function getRMIFilterExpDet(sender) {
            var FilterExpressionQuery = "";
            var l_filterExpression = "";

            var filterRow = $telerik.$($find("<%=rgOthRmiDet.ClientID %>").get_element()).find(".rgFilterRow");
            var rmi_sequence = $telerik.findElement(filterRow[0], "rmi_sequence");
            var rmi_code = $telerik.findElement(filterRow[0], "rmi_code");
            var examiner_comment = $telerik.findElement(filterRow[0], "examiner_comment");

            if (rmi_sequence.value != "") {
                FilterExpressionQuery = getFilterQuery("rmi_sequence", rmi_sequence.value, sender.get_masterTableView().getColumnByUniqueName("rmi_sequence").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (rmi_code.value != "") {
                FilterExpressionQuery = getFilterQuery("rmi_code", rmi_code.value, sender.get_masterTableView().getColumnByUniqueName("rmi_code").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            if (examiner_comment.value != "") {
                FilterExpressionQuery = getFilterQuery("examiner_comment", examiner_comment.value, sender.get_masterTableView().getColumnByUniqueName("examiner_comment").get_filterFunction());
                if (FilterExpressionQuery != "") {
                    l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                }
            }
            return l_filterExpression;
        }

        function rwOtherRMI_OnClientShow(sender, args) {
            sender.set_title("Other RMIs- " + document.getElementById("<%= hfRMIMemberName.ClientID%>").value);
            rgOtherRMI_GridCreated($find("<%= rgOtherRMI.ClientID %>"), '');
            rgOthRmiDet_GridCreated($find("<%= rgOthRmiDet.ClientID %>"), '');
        }

        function rwOtherRMI_OnClientClose(sender, args) {
            //OtherRMI Hdr
            var filterRow = $telerik.$($find("<%=rgOtherRMI.ClientID %>").get_element()).find(".rgFilterRow");
            $telerik.findElement(filterRow[0], "comments").value = "";
            $telerik.findElement(filterRow[0], "RMINo").value = "";
            $telerik.findElement(filterRow[0], "claimRef").value = "";
            $telerik.findElement(filterRow[0], "Recipient").value = "";
            $telerik.findElement(filterRow[0], "status").value = "";
            $telerik.findElement(filterRow[0], "ssn").value = "";
            $telerik.findElement(filterRow[0], "PtyName").value = "";
            $telerik.findElement(filterRow[0], "Address").value = "";
            $telerik.findElement(filterRow[0], "rmiDate").value = "";
            $telerik.findElement(filterRow[0], "requester").value = "";
            $telerik.findElement(filterRow[0], "PrintedDate").value = "";
            $telerik.findElement(filterRow[0], "RecComments").value = "";
            $telerik.findElement(filterRow[0], "ReceivedDate").value = "";
            $telerik.findElement(filterRow[0], "receiver").value = "";
            $telerik.findElement(filterRow[0], "RouteDate").value = "";
            $telerik.findElement(filterRow[0], "RoutedDate").value = "";
            $telerik.findElement(filterRow[0], "VoidDate").value = "";
            $telerik.findElement(filterRow[0], "DenialDate").value = "";
            $telerik.findElement(filterRow[0], "DeniedDate").value = "";
            //OtherRMI Details
            var OthRmiDetfilterRow = $telerik.$($find("<%=rgOthRmiDet.ClientID %>").get_element()).find(".rgFilterRow");
            $telerik.findElement(OthRmiDetfilterRow[0], "rmi_sequence").value = "";
            $telerik.findElement(OthRmiDetfilterRow[0], "rmi_code").value = "";
            $telerik.findElement(OthRmiDetfilterRow[0], "examiner_comment").value = "";
            if (typeof ucClaimOtherRMIClose == 'function')
                ucClaimOtherRMIClose();
        }

        var RMINo = "";
        function rgOtherRMI_OnRowSelected(sender, args) {
            RMINo = args.getDataKeyValue("RMINo");
            var filterExpRMIDet = getRMIFilterExpDet($find("<%=rgOthRmiDet.ClientID %>"));
            wsClaims.GetOtherRMIDetails(filterExpRMIDet, args.getDataKeyValue("RMINo"), GetRMISuccess, GetRMIFailure);
        }

        function GetRMISuccess(RMIList) {
            var rgOthRmiDet = $find("<%= rgOthRmiDet.ClientID %>").get_masterTableView();
            if (RMIList.length > 0) {
                if (RMIList[0].ErrMsg == "SUCCESS") {
                    rgOthRmiDet.set_virtualItemCount(RMIList[0].RowCount);
                    rgOthRmiDet.set_dataSource(RMIList);
                    rgOthRmiDet.dataBind();
                }
                else {
                    alert(RMIList[0].ErrMsg);
                }
            }
            else {
                RMIEmptyGrid();
            }
            $find("<%= ralpclmOtherRMI.ClientID %>").hide("<%= tblOthRMI.ClientID %>");
            $find("<%= rwOtherRMI.ClientID%>").show();
        }

        function GetRMIFailure(result) {
            $find("<%= ralpclmOtherRMI.ClientID %>").hide("<%= tblOthRMI.ClientID %>");
            alert(result.get_message());
        }

        function RMIEmptyGrid() {
            var rgOthRmiDet = $find("<%= rgOthRmiDet.ClientID %>").get_masterTableView();
            rgOthRmiDet.set_virtualItemCount(0);
            rgOthRmiDet.set_dataSource(new Array());
            rgOthRmiDet.dataBind();
            $find("<%= rwOtherRMI.ClientID %>").set_height(document.getElementById("<%= tblOthRMI.ClientID %>").clientHeight + 60);
            $find("<%= rgOthRmiDet.ClientID %>").repaint();
        }

        function RMIHdrEmptyGrid() {
            var rgOtherRMI = $find("<%= rgOtherRMI.ClientID %>").get_masterTableView();
            rgOtherRMI.set_virtualItemCount(0);
            rgOtherRMI.set_dataSource(new Array());
            rgOtherRMI.dataBind();
            $find("<%= rwOtherRMI.ClientID %>").set_height(document.getElementById("<%= tblOthRMI.ClientID %>").clientHeight + 60);
            $find("<%= rgOtherRMI.ClientID %>").repaint();
        }

        function rgOtherRMI_GridCreated(sender, args) {
            var decideHeight = 250;
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (decideHeight > dataHeight)
                scrollArea.style.height = dataHeight + 17 + "px";
            else
                scrollArea.style.height = decideHeight + "px";
            if ($find("<%= rwOtherRMI.ClientID %>") != null) {
                $find("<%= rwOtherRMI.ClientID %>").set_height(document.getElementById("<%= tblOthRMI.ClientID %>").clientHeight + 60);
            }
        }

        function rgOthRmiDet_GridCreated(sender, args) {
            var decideHeight = 250;
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (decideHeight > dataHeight)
                scrollArea.style.height = dataHeight + 17 + "px";
            else
                scrollArea.style.height = decideHeight + "px";
            if ($find("<%= rwOtherRMI.ClientID %>") != null) {
                $find("<%= rwOtherRMI.ClientID %>").set_height(document.getElementById("<%= tblOthRMI.ClientID %>").clientHeight + 60);
            }
        }

        function ucOtherRMIDet() {
            BindOtherRMI();
        }

        function GetRMIHdrSuccess(RMIHdrsList) {
            var rgOtherRMI = $find("<%= rgOtherRMI.ClientID %>").get_masterTableView();
            if (RMIHdrsList.length > 0) {
                if (RMIHdrsList[0].ErrMsg == "SUCCESS") {
                    rgOtherRMI.set_virtualItemCount(RMIHdrsList[0].RowCount);
                    rgOtherRMI.set_dataSource(RMIHdrsList);
                    rgOtherRMI.dataBind();
                }
                else {
                    alert(RMIHdrsList[0].ErrMsg);
                }
            }
            else {
                RMIHdrEmptyGrid();
                RMIEmptyGrid();
                $find("<%= rwOtherRMI.ClientID%>").show();
            }
            $find("<%= ralpclmOtherRMI.ClientID %>").hide("<%= tblOthRMI.ClientID %>");
        }

        function GetRMIHdrFailure(result) {
            alert(result.get_message());
        }

        function rgOtherRMI_OnDataBound(sender, args) {
            if ($find("<%= rgOtherRMI.ClientID%>").get_masterTableView().get_dataItems().length > 0) {
                $find("<%= rgOtherRMI.ClientID%>").get_masterTableView().selectItem(0);
            }
        }

        function rgOtherRMI_OnRowDataBound(sender, args) {
            var attch = document.createElement("input");
            attch.src = "../Picture/ViewIcon.png";
            attch.type = "image";
            attch.style.height = '18px';
            attch.style.width = '18px';
            attch.title = "View";
            attch.setAttribute("onclick", "imgView_OnClientClick(this); return false;");
            if (args.get_item().get_cell("View").children.length >= 1) {
                args.get_item().get_cell("View").removeChild(args.get_item().get_cell("View").childNodes[1]);
            }
            args.get_item().get_cell("View").appendChild(attch);

        }

        function imgView_OnClientClick(sender) {
            var rowindex = sender.parentNode.parentNode.rowIndex;
            if ($find("<%= rgOtherRMI.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                $find("<%= rgOtherRMI.ClientID %>").get_masterTableView().selectItem(rowindex - 1);
            }
            $find("<%= ralpclmOtherRMI.ClientID %>").show("<%= tblOthRMI.ClientID %>");
            var paramList = "+P_RMI_HDR_ID=" + $find("<%= rgOtherRMI.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("RMINo");
            var trdxparamList = "+P_RMI_HDR_ID=" + $find("<%= rgOtherRMI.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("RMINo") +"+P_VIEW_ONLY=Y";
           
             //Report Conversion
             // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
             // If NewTechnolgy and rdf radio buttons are created
            if ($telerik.getElementByClassName(GetRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                var radioLength = $($telerik.getElementByClassName(GetRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                var i;
                for (i = 0; i < radioLength; i++) {
                    if ($($telerik.getElementByClassName(GetRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                        if ($($telerik.getElementByClassName(GetRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                            wsClaims.RunClaimsEntryReport(trdxparamList, "RmiLetter", OthRMIReportSuccess, OthRMIReportFailure);
                            break;
                        }
                        else if ($($telerik.getElementByClassName(GetRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                            wsBackStage.GetReportFileName("rmi_letter", "PDF", paramList, OthRMIReportSuccess, OthRMIReportFailure);
                            break;
                        }
                    }

                }
            }
            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
            else {
                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                    wsBackStage.GetReportFileName("rmi_letter", "PDF", paramList, OthRMIReportSuccess, OthRMIReportFailure);
                }
                else {
                    wsClaims.RunClaimsEntryReport(trdxparamList, "RmiLetter", OthRMIReportSuccess, OthRMIReportFailure);
                }
            }
            return false;
        }

        function OthRMIReportSuccess(retval) {
            if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfRMIReportName.ClientID %>").value = retval.split("|")[1];
                $find("<%= ralpclmOtherRMI.ClientID %>").hide("<%= tblOthRMI.ClientID %>");
                document.getElementById("<%= btnOtherRMI.ClientID %>").click();
            }
            else {
                $find("<%= ralpclmOtherRMI.ClientID %>").hide("<%= tblOthRMI.ClientID %>");
                alert(retval.split("|")[1]);
            }
        }

        function OthRMIReportFailure(retval) {
            $find("<%= ralpclmOtherRMI.ClientID %>").hide("<%= tblOthRMI.ClientID %>");
            alert(retval.get_message());
        }
          function GetRadWindow() {
            var authorizeWindow = null;
            if (window.radWindow)
                authorizeWindow = window.radWindow;
            else if (window.frameElement && window.frameElement.radWindow)
                authorizeWindow = window.frameElement.radWindow;
            return authorizeWindow;
        }
    </script>
</telerik:RadScriptBlock>
