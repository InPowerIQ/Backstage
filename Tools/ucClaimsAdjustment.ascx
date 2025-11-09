<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucClaimsAdjustment.ascx.vb" Inherits="Tools_ucClaimsAdjustment" %>

<telerik:RadScriptBlock ID="rsbClaimsAdjustment" runat="server">
    <script type="text/javascript">       

        var ucClmAdjFormTypId;

        function ucClaimsAdjustment(form_typ_id) {
            ucClmAdjFormTypId = form_typ_id;

            $find("<%= rtbClaimNum.ClientID %>").set_value("");
            $find("<%= rgClaimsAdjustment.ClientID %>").get_masterTableView().clearSelectedItems();
            $find("<%= rgClaimsAdjustment.ClientID %>").get_masterTableView().set_currentPageIndex(0, true);
            $find("<%= rwClaimsAdjustment.ClientID %>").show();
            EmptyClaimsGrid();

        }


        function rgClaimsAdjustment_OnCommand(sender, args) {
            if (args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize") {
                BindClaimGrid();
                args.set_cancel(true);
            }
        }


        function SelectedAdjustment(sender, args) {
            $find("<%= rwClaimsAdjustment.ClientID %>").close();
            if (typeof ReturnSelectedUnAdjustedClaim == 'function')
                ReturnSelectedUnAdjustedClaim(args.get_item().get_dataItem()["ClaimRef"]);
        }

        function rbFindAdjustment_OnClientClicking(sender, args) {
            BindClaimGrid();
        }

        function BindClaimGrid() {

            $find("<%= ralpClaimsAdjustment.ClientID %>").show("<%= rgClaimsAdjustment.ClientID %>");
                    
            wsClaims.GetClaimsAdjustment(ucClmAdjFormTypId, $find("<%= rtbClaimNum.ClientID %>").get_value(), GetAdjustmentSuccess, GetAdjustmentFailure);
        }

        function GetAdjustmentSuccess(ClaimsAdjustList) {
            var rgClaimsAdjustment = $find("<%= rgClaimsAdjustment.ClientID %>").get_masterTableView();
            if (ClaimsAdjustList.length > 0) {
                if (ClaimsAdjustList[0].ErrMsg == "SUCCESS") {
                    rgClaimsAdjustment.set_virtualItemCount(ClaimsAdjustList[0].RowCount);
                    rgClaimsAdjustment.set_dataSource(ClaimsAdjustList);
                    rgClaimsAdjustment.dataBind();
                }
                else {
                    alert(ClaimsAdjustList[0].ErrMsg);
                }
            }
            else {
                EmptyClaimsGrid();
            }
            $find("<%= rwClaimsAdjustment.ClientID %>").set_height(document.getElementById("<%= tblClaimsAdjustment.ClientID %>").clientHeight + 50);
            $find("<%= rtbClaimNum.ClientID %>").focus();
            $find("<%= ralpClaimsAdjustment.ClientID %>").hide("<%= rgClaimsAdjustment.ClientID %>");
            return false;
        }

        function GetAdjustmentFailure(result) {
            $find("<%= ralpClaimsAdjustment.ClientID %>").hide("<%= rgClaimsAdjustment.ClientID %>");
            alert(result.get_message());
        }

        function EmptyClaimsGrid() {
            $find("<%= rgClaimsAdjustment.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgClaimsAdjustment.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgClaimsAdjustment.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwClaimsAdjustment.ClientID %>").set_height(document.getElementById("<%= tblClaimsAdjustment.ClientID %>").clientHeight + 50);
            $find("<%= rtbClaimNum.ClientID %>").focus();
        }


        function rwClaimsAdjustment_OnClientClose(sender, args) {
            $find("<%= rgClaimsAdjustment.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgClaimsAdjustment.ClientID %>").get_masterTableView().dataBind();
            if (typeof ucClaimsAdjustmentRWClose == 'function')
                ucClaimsAdjustmentRWClose();
        }

    </script>
</telerik:RadScriptBlock>
<telerik:RadAjaxLoadingPanel ID="ralpClaimsAdjustment" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwClaimsAdjustment" runat="server" Title="Claims for Adjustment"
    VisibleStatusbar="false" Width="850px" Height="180px" Modal="true" EnableShadow="true"
    Opacity="100" Behaviors="Move,Close" KeepInScreenBounds="true" OnClientClose="rwClaimsAdjustment_OnClientClose">
    <Shortcuts>
        <telerik:WindowShortcut CommandName="Close" Shortcut="Esc" />
    </Shortcuts>
    <ContentTemplate>
        <table id="tblClaimsAdjustment" runat="server">
            <tr>
                <td style="width:60px">
                    <asp:Label ID="lblClaimNum" runat="server" Text="Claim #"></asp:Label>
                </td>
                <td style="width:170px">
                    <telerik:RadTextBox ID="rtbClaimNum" runat="server" Width="145px" TabIndex="1">
                    </telerik:RadTextBox>
                </td>
                <td align="left">
                     <telerik:RadButton ID="rbFindAdjustment" runat="server" Text="Find" AutoPostBack="false"
                        OnClientClicking="rbFindAdjustment_OnClientClicking" TabIndex="2">
                    </telerik:RadButton>
                </td>
            </tr> 
            <tr>
                <td colspan="3">
                    <telerik:RadGrid ID="rgClaimsAdjustment" runat="server" AllowSorting="false" AllowPaging="false"
                        Width="100%" Font-Size="8pt" EnableViewState="false" Height="110px">
                        <ClientSettings ClientEvents-OnCommand="rgClaimsAdjustment_OnCommand" Scrolling-AllowScroll="true"
                            Selecting-AllowRowSelect="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnRowSelected="SelectedAdjustment">
                        </ClientSettings>
                        <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                            HeaderStyle-VerticalAlign="Top" AllowMultiColumnSorting="false" CommandItemDisplay="None">
                            <NoRecordsTemplate>
                                <center>
                                    No records to display.</center>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-VerticalAlign="Top">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn HeaderText="Claim #" DataField="ClaimRef" 
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                    HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Patient SSN" DataField="PatientSSN" 
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                    HeaderStyle-Width="120px" ItemStyle-Width="120px" HeaderStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Patient Member ID" DataField="PatientMemberId" 
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                    HeaderStyle-Width="150px" ItemStyle-Width="150px" HeaderStyle-Wrap="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Patient Name" DataField="PatientLastName" 
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Received Date" DataField="ReceivedDate" 
                                    UniqueName="ReceivedDate" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" DataFormatString="{0:d}"
                                    HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Provider TIN" UniqueName="ProviderSSN" DataField="ProviderSSN"
                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Provider Name" UniqueName="ProviderLastName"
                                    DataField="ProviderLastName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
