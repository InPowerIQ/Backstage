<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucJournal.ascx.vb" Inherits="Tools_ucJournal" %>
<telerik:RadAjaxLoadingPanel ID="ralpJournal" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbJournal" runat="server">
    <script type="text/javascript">

        function ucProviderJournal() {

            if (document.getElementById("<%= hfprovider.ClientID %>").value == "provider") {
                wsClaims.GetProviderJournal(document.getElementById("<%= hfptyjournal.ClientID %>").value, GetJournalSuccess, GetJournalFailure);
            }
            else if (document.getElementById("<%= hfaddress.ClientID %>").value == "address") {
                wsClaims.GetAddressJournal(document.getElementById("<%= hfaddjournal.ClientID %>").value, GetAddressSuccess, GetAddressFailure);
            }

            else if (document.getElementById("<%= hfnetwork.ClientID %>").value == "network") {
                wsClaims.GetNetworkJournal(document.getElementById("<%= hfnetjournal.ClientID %>").value, GetNetworkSuccess, GetNetworkFailure);
            }

        }

        function JournalEmptyGrid(sender) {
            sender.get_masterTableView().set_virtualItemCount(0);
            sender.get_masterTableView().set_dataSource(new Array());
            sender.get_masterTableView().dataBind();
        }

        //PROVIDER JOURNAL
        function GetJournalSuccess(Providerlist) {
            var rgProviderJournal = $find("<%= rgProviderJournal.ClientID %>").get_masterTableView();
            if (Providerlist.length > 0) {
                if (Providerlist[0].ErrMsg == "SUCCESS") {
                    rgProviderJournal.set_dataSource(Providerlist)
                    rgProviderJournal.dataBind();
                    Journal_GridCreated($find("<%= rgProviderJournal.ClientID %>"), '');
                }
                else {
                    alert(Providerlist[0].ErrMsg);
                }
            }

            else {
                JournalEmptyGrid($find("<%= rgProviderJournal.ClientID %>"));
            }
            $find("<%= rwJournal.ClientID %>").show();
        }

        function GetJournalFailure(result) {
            alert(result.get_message());
        }

        function rgProviderJournal_OnCommand(sender, args) {
            ucProviderJournal();
            args.set_cancel(true);
        }

        //ADDRESS JOURNAL

        function GetAddressSuccess(Addresslist) {
            var rgAddressJournal = $find("<%= rgAddressJournal.ClientID %>").get_masterTableView();
            if (Addresslist.length > 0) {
                if (Addresslist[0].ErrMsg == "SUCCESS") {
                    rgAddressJournal.set_dataSource(Addresslist)
                    rgAddressJournal.dataBind();
                    Journal_GridCreated($find("<%= rgAddressJournal.ClientID %>"), '');
                }
                else {
                    alert(Addresslist[0].ErrMsg);
                }
            }
            else {
                JournalEmptyGrid($find("<%= rgAddressJournal.ClientID %>"));
            }
            $find("<%= rwAddressJournal.ClientID %>").show();
        }



        function GetAddressFailure(result) {
            alert(result.get_message());
        }

        function rgAddressJournal_OnCommand(sender, args) {
            ucProviderJournal();
            args.set_cancel(true);
        }


        //NETWORK JOURNAL

        function GetNetworkSuccess(Networklist) {
            var rgNetworkJournal = $find("<%= rgNetworkJournal.ClientID %>").get_masterTableView();
            if (Networklist.length > 0) {
                if (Networklist[0].ErrMsg == "SUCCESS") {
                    rgNetworkJournal.set_dataSource(Networklist)
                    rgNetworkJournal.dataBind();
                    Journal_GridCreated($find("<%= rgNetworkJournal.ClientID %>"), '');
                }
                else {
                    alert(Networklist[0].ErrMsg);
                }
            }
            else {
                JournalEmptyGrid($find("<%= rgNetworkJournal.ClientID %>"));
            }

            $find("<%= rwNetworkJournal.ClientID %>").show();

        }



        function GetNetworkFailure(result) {
            alert(result.get_message());
        }

        function rgNetworkJournal_OnCommand(sender, args) {
            ucProviderJournal();
            args.set_cancel(true);
        }
        function Journal_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (270 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = 300 + "px";
            }
        }
        function rwJournal_OnClientShow(sender, args) {
            Journal_GridCreated($find("<%= rgProviderJournal.ClientID %>"), '');
        }
        function rwAddressJournal_OnClientShow(sender, args) {
            Journal_GridCreated($find("<%= rgAddressJournal.ClientID %>"), '');
        }
        function rwNetworkJournal_OnClientShow(sender, args) {
            Journal_GridCreated($find("<%= rgNetworkJournal.ClientID %>"), '');
        }
    </script>
</telerik:RadScriptBlock>
<asp:HiddenField ID="hfptyjournal" runat="server" />
<asp:HiddenField ID="hfprovider" runat="server" />
<asp:HiddenField ID="hfaddjournal" runat="server" />
<asp:HiddenField ID="hfaddress" runat="server" />
<asp:HiddenField ID="hfnetjournal" runat="server" />
<asp:HiddenField ID="hfnetwork" runat="server" />
<telerik:RadWindow ID="rwJournal" EnableShadow="true" Behaviors="Move, Close,Resize"
    Height="350px" Opacity="100" VisibleStatusbar="false" runat="server" Width="750px"
    DestroyOnClose="true" Modal="true" KeepInScreenBounds="true" Title="Provider Journal"
    OnClientShow="rwJournal_OnClientShow">
    <ContentTemplate>
        <telerik:RadGrid ID="rgProviderJournal" runat="server" AutoGenerateColumns="False"
            Width="700px" AllowPaging="false" EnableViewState="false">
            <ClientSettings>
                <ClientEvents OnCommand="rgProviderJournal_OnCommand" OnGridCreated="Journal_GridCreated" />
                <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
            </ClientSettings>
            <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                AllowMultiColumnSorting="true" CommandItemDisplay="None">
                <NoRecordsTemplate>
                    <center>
                        No records to display.</center>
                </NoRecordsTemplate>
                <Columns>
                    <telerik:GridBoundColumn HeaderText="Action" UniqueName="JN_OPERATION" DataField="JN_OPERATION"
                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                        HeaderStyle-Width="70px" ItemStyle-Width="70px">
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn HeaderText="ID" UniqueName="PTY_ID" DataField="PTY_ID" HeaderStyle-HorizontalAlign="Center"
                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px"
                        ItemStyle-Width="120px">
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn HeaderText="TIN" UniqueName="FID_SSN" DataField="FID_SSN"
                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                        HeaderStyle-Width="300px" ItemStyle-Width="300px">
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn HeaderText="Name" UniqueName="NAME" DataField="NAME" HeaderStyle-HorizontalAlign="Center"
                        ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="400px"
                        ItemStyle-Width="400px" ItemStyle-Wrap="false">
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn HeaderText="MI" UniqueName="MIDDLE_INITIAL" DataField="MIDDLE_INITIAL"
                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                        HeaderStyle-Width="50px" ItemStyle-Width="50px" ItemStyle-Wrap="false">
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn HeaderText="First Name" UniqueName="FIRST_NAME" DataField="FIRST_NAME"
                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                        HeaderStyle-Width="400px" ItemStyle-Width="400px" HeaderStyle-Wrap="false" ItemStyle-Wrap="false">
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn HeaderText="Modified Datetime" UniqueName="JN_DATETIME"
                        DataField="JN_DATETIME" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                        HeaderStyle-Font-Bold="true" HeaderStyle-Width="450px" ItemStyle-Width="450px"
                        ItemStyle-Wrap="false" HeaderStyle-Wrap="false">
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn HeaderText="Modified By" UniqueName="JN_ORACLE_USER" DataField="JN_ORACLE_USER"
                        HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                        HeaderStyle-Width="150px" ItemStyle-Width="250px " HeaderStyle-Wrap="false" ItemStyle-Wrap="false">
                    </telerik:GridBoundColumn>
                </Columns>
            </MasterTableView>
        </telerik:RadGrid>
    </ContentTemplate>
</telerik:RadWindow>
<table id="tblADDRESSJOURNAL" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadWindow ID="rwAddressJournal" EnableShadow="true" Behaviors="Move, Close,Resize"
                Height="400px" Opacity="100" VisibleStatusbar="false" runat="server" Width="750px"
                DestroyOnClose="true" Modal="true" KeepInScreenBounds="true" Title="Provider Address Journal"
                OnClientShow="rwAddressJournal_OnClientShow">
                <ContentTemplate>
                    <table id="tblAddressJou" runat="server" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgAddressJournal" runat="server" AutoGenerateColumns="False"
                                    Width="700px" AllowPaging="false" EnableViewState="false">
                                    <ClientSettings>
                                        <ClientEvents OnCommand="rgAddressJournal_OnCommand" OnGridCreated="Journal_GridCreated" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="None">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Action" UniqueName="JN_OPERATION" DataField="JN_OPERATION"
                                                HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="70px" ItemStyle-Width="70px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Type" UniqueName="ADD_TYPE_CODE" DataField="ADD_TYPE_CODE"
                                                HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Addres Line 1" UniqueName="ADDRESS_1" DataField="ADDRESS_1"
                                                HeaderStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px" ItemStyle-Width="200px"
                                                ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Addres Line 2" UniqueName="ADDRESS_2" DataField="ADDRESS_2"
                                                HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="200px" ItemStyle-Width="200px" HeaderStyle-Wrap="false" ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="City" UniqueName="City" DataField="CITY" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px"
                                                ItemStyle-Width="200px" ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="State" UniqueName="State" DataField="STATE"
                                                HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="200px" ItemStyle-Width="200px" ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Active Flag" UniqueName="ACTIVE_FLAG" DataField="ACTIVE_FLAG"
                                                HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="90px" ItemStyle-Width="90px" HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Effective Date" UniqueName="EFFECTIVE_DATE"
                                                HeaderStyle-Wrap="false" DataField="EFFECTIVE_DATE" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px"
                                                ItemStyle-Width="200px" ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Termination Date" UniqueName="TERMINATION_DATE"
                                                HeaderStyle-Wrap="false" DataField="TERMINATION_DATE" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px"
                                                ItemStyle-Width="200px" ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Modified Datetime" UniqueName="JN_DATETIME"
                                                DataField="JN_DATETIME" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                                HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px" ItemStyle-Width="200px"
                                                ItemStyle-Wrap="false" HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Modified By" UniqueName="JN_ORACLE_USER" DataField="JN_ORACLE_USER"
                                                HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="150px" ItemStyle-Width="150px " HeaderStyle-Wrap="false" ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
<telerik:RadWindow ID="rwNetworkJournal" EnableShadow="true" Behaviors="Move, Close,Resize"
    Height="400px" Opacity="100" VisibleStatusbar="false" runat="server" Width="770px"
    DestroyOnClose="true" Modal="true" KeepInScreenBounds="true" Title="Provider Networks Journal"
    OnClientShow="rwNetworkJournal_OnClientShow">
    <ContentTemplate>
        <table id="tblNetworkJour" runat="server" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgNetworkJournal" runat="server" AutoGenerateColumns="False"
                        Width="700px" AllowPaging="false" EnableViewState="false">
                        <ClientSettings>
                            <ClientEvents OnCommand="rgNetworkJournal_OnCommand" OnGridCreated="Journal_GridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            AllowMultiColumnSorting="true" CommandItemDisplay="None">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridBoundColumn HeaderText="Action" UniqueName="JN_OPERATION" DataField="JN_OPERATION"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                    HeaderStyle-Width="70px" ItemStyle-Width="70px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Network" UniqueName="PTY_ID_PROVIDER" DataField="PTY_ID_NETWORK"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Effective Date" UniqueName="EFFECTIVE_DATE"
                                    HeaderStyle-Wrap="false" DataField="EFFECTIVE_DATE" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="300px"
                                    ItemStyle-Width="300px" ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Termination Date" UniqueName="TERMINATION_DATE"
                                    HeaderStyle-Wrap="false" DataField="TERMINATION_DATE" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="300px"
                                    ItemStyle-Width="300px" ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Modified Datetime" UniqueName="JN_DATETIME"
                                    DataField="JN_DATETIME" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="450px" ItemStyle-Width="450px"
                                    ItemStyle-Wrap="false" HeaderStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Modified By" UniqueName="JN_ORACLE_USER" DataField="JN_ORACLE_USER"
                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                    HeaderStyle-Width="150px" ItemStyle-Width="250px " HeaderStyle-Wrap="false" ItemStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<%--<asp:SqlDataSource ID="sdsProviderJournal" runat="server" ConnectionString="<%$ ConnectionStrings:MyConnStr %>"
    ProviderName="<%$ ConnectionStrings:MyConnStr.ProviderName %>" SelectCommand="SELECT
                     DECODE(jn_operation ,'INS','ADD','UPD','MOD') jn_operation
                    ,pjv.pty_id                      pty_id
                    ,pjv.fid_ssn                     fid_ssn
                    ,pjv.name                        name
                    ,pjv.middle_initial              middle_initial
                    ,pjv.first_name                  first_name
                    ,TO_CHAR(pjv.jn_datetime,'MM-DD-YYYY HH24:MI:SS AM')    jn_datetime
                    ,pjv.jn_oracle_user               jn_oracle_user
            FROM
                     parties_journal_view pjv
            WHERE
	                 pjv.pty_id = :P_PTY_ID">
    <SelectParameters>
        <asp:ControlParameter ControlID="hfptyjournal" Name="P_PTY_ID" PropertyName="Value" />
    </SelectParameters>
</asp:SqlDataSource>--%>
