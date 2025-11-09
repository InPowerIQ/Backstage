<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucClaimNetwork.ascx.vb"
    Inherits="Tools_ucClaimNetwork" %>
<telerik:RadWindow ID="rwNetwork" runat="server" Modal="true" ReloadOnShow="true"
    OnClientClose="rwNetwork_OnClientClose" VisibleStatusbar="false" Behaviors="Move,Close"
    Width="510px" OnClientShow="rwNetwork_OnClientShow" EnableShadow="true">
    <Shortcuts>
        <telerik:WindowShortcut CommandName="Close" Shortcut="Esc" />
    </Shortcuts>
    <ContentTemplate>
        <table id="tblClmNetwork" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgNetwork" runat="server" Width="100%" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic">
                        <ClientSettings ClientEvents-OnCommand="function(){}" ClientEvents-OnGridCreated="rgNetwork_GridCreated">
                            <Scrolling AllowScroll="true" UseStaticHeaders="True" ScrollHeight="250px" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true">
                            <Columns>
                                <telerik:GridBoundColumn DataField="netwrk" HeaderText="Network" UniqueName="netwrk"
                                    HeaderStyle-Width="100px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Left">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="effective_date" HeaderText="Eff Date" UniqueName="effective_date"
                                    HeaderStyle-Width="100px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Center">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="termination_date" HeaderText="Term Date" UniqueName="termination_date"
                                    HeaderStyle-Width="100px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Center">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadAjaxLoadingPanel ID="ralpClaimNetwork" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbProvider" runat="server">
    <script type="text/javascript">
        function rgNetwork_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 150;
            var rwNetwork = $find("<%= rwNetwork.ClientID%>");

            if (sender.get_masterTableView() != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            }

            if (scrollArea != null && dataHeight != null) {
                if (gridMaxHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = gridMaxHt + "px";
                }
            }

            if (rwNetwork != null) {
                rwNetwork.set_height(document.getElementById("<%= tblClmNetwork.ClientID %>").clientHeight + 55 + "px");
            }
        }

        function rwNetwork_OnClientShow(sender, args) {
            if (NetworkTitle == "REF") { sender.set_title("Ref Physician Networks"); }
            else if (NetworkTitle == "PROV") { sender.set_title("Provider Networks"); }
            rgNetwork_GridCreated($find("<%= rgNetwork.ClientID %>"), '');
        }

        function ucClmNetwork(PtyID, Title) {
            NetworkTitle = Title;
            wsClaims.GetClmNetwork(PtyID, GetClmNetworkSuccess, GetClmNetworkFailure);
        }

        function GetClmNetworkSuccess(NetworkList) {
            var rgNetwork = $find("<%= rgNetwork.ClientID %>").get_masterTableView();

            if (NetworkList.length > 0) {
                if (NetworkList[0].ErrMsg == "SUCCESS") {
                    rgNetwork.set_dataSource(NetworkList)
                    rgNetwork.dataBind();
                }
                else {
                    alert(NetworkList[0].ErrMsg);
                }
                $find("<%= rwNetwork.ClientID%>").show();
            }
            else {
                rgNetwork.set_virtualItemCount(0);
                rgNetwork.set_dataSource(new Array());
                rgNetwork.dataBind();
                rgNetwork.get_element().style.height = "17" + "px";
                $find("<%= rgNetwork.ClientID %>").repaint();
                $find("<%= rwNetwork.ClientID%>").show();
            }
        }

        function GetClmNetworkFailure(result) {
            alert(result.get_message());
        }

        function rwNetwork_OnClientClose(sender, args) {
            if (typeof ucClaimNetworkClose == 'function')
                ucClaimNetworkClose();
        }

    </script>
</telerik:RadScriptBlock>
