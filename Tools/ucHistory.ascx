<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucHistory.ascx.vb" Inherits="Tools_ucHistory" %>
<telerik:RadScriptBlock ID="rsbHistory" runat="server">
    <script type="text/javascript">
        function ucHistory(hfCustId) {
            wsBackStage.GetHistory(hfCustId, GetHistorySuccess, GetHistoryFailure);
        }

        function rgCustHistroy_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 250;
            var rwCustHistroy = $find("<%= rwCustHistroy.ClientID%>");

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

            if (rwCustHistroy != null) {
                rwCustHistroy.set_height(document.getElementById("<%= tblHistory.ClientID %>").clientHeight + 55 + "px");
            }
        }

        function GetHistorySuccess(History) {
            var rgCustHistroy = $find("<%=  rgCustHistroy.ClientID %>").get_masterTableView();
            if (History.length > 0) {
                if (History[0].ErrMsg == "SUCCESS") {
                    rgCustHistroy.set_virtualItemCount(History[0].RowCount);
                    rgCustHistroy.set_dataSource(History);
                    rgCustHistroy.dataBind();
                    $find("<%= rwCustHistroy.ClientID %>").show();
                }
                else {
                    alert(History[0].ErrMsg);
                }
            }
            else {
                alert(History[0].ErrMsg);
            }
            return false;
        }

        function GetHistoryFailure(result) {
            alert(result.get_message());
        }
        function rwCustHistroy_OnClientShow(sender, args) {
            rgCustHistroy_OnGridCreated($find("<%= rgCustHistroy.ClientID %>"), '');
        }
       
    </script>
</telerik:RadScriptBlock>
<telerik:RadAjaxLoadingPanel ID="ralpSelParty" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadWindow ID="rwCustHistroy" runat="server" Title="History" VisibleStatusbar="false"
    OnClientShow="rwCustHistroy_OnClientShow" Width="760px" Modal="true" EnableShadow="true"
    Behaviors="Move,Close" KeepInScreenBounds="true">
    <ContentTemplate>
        <table id="tblHistory" runat="server">
            <tr>
                <td>
                    <asp:HiddenField ID="hfCustHistoryID" runat="server" />
                    <telerik:RadGrid ID="rgCustHistroy" runat="server" AutoGenerateColumns="false" Width="720px">
                        <ClientSettings ClientEvents-OnCommand="function () {}" Selecting-AllowRowSelect="true"
                            Scrolling-AllowScroll="false" Scrolling-UseStaticHeaders="true" ClientEvents-OnGridCreated="rgCustHistroy_OnGridCreated">
                        </ClientSettings>
                        <MasterTableView EditMode="InPlace" AutoGenerateColumns="False" AllowMultiColumnSorting="true">
                            <Columns>
                                <telerik:GridBoundColumn DataField="Time" HeaderText="Time" SortExpression="Time"
                                    UniqueName="Time">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CstStatus" HeaderText="Cst Status" SortExpression="CstStatus"
                                    UniqueName="CstStatus">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CSRep" HeaderText="CS Rep" SortExpression="CSRep"
                                    UniqueName="CSRep">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Resolver" HeaderText="Resolver" SortExpression="Resolver"
                                    UniqueName="Resolver">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CreatedBy" HeaderText="Created By" SortExpression="CreatedBy"
                                    UniqueName="CreatedBy">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
