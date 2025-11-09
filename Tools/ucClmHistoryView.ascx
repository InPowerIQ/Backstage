<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucClmHistoryView.ascx.vb"
    Inherits="Tools_ucClmHistoryView" %>
<asp:HiddenField ID="hfClmHdrId" runat="server" />
<telerik:RadAjaxLoadingPanel ID="ralpHistory" runat="server">
</telerik:RadAjaxLoadingPanel>
<table id="tblHistory" width="100%" runat="server" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadWindow ID="rwHistory" runat="server" Modal="true" Title="Claim History"
                ReloadOnShow="true" VisibleStatusbar="false" Behaviors="Move,Close" Height="100px"
                Width="710px" EnableShadow="true">
                <ContentTemplate>
                    <table id="tblClmHistory" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgHistory" runat="server" Width="100%" GroupPanelPosition="Top"
                                    PageSize="100" ResolvedRenderMode="Classic">
                                    <ClientSettings ClientEvents-OnCommand="function(){}" ClientEvents-OnGridCreated="rgHistory_GridCreated"
                                        Selecting-AllowRowSelect="true">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="True" ScrollHeight="250px" FrozenColumnsCount="1" />
                                        <ClientEvents OnRowDataBound="rgHistory_OnRowDataBound" OnDataBound="rgHistory_OnDataBound" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true">
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="display_action_date" FilterControlAltText="Filter DISPLAY_ACTION_DATE column"
                                                HeaderText="Action Date" UniqueName="display_action_date" HeaderStyle-Width="180px"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                ItemStyle-HorizontalAlign="Left">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="action" FilterControlAltText="Filter ACTION column"
                                                HeaderText="Action" UniqueName="action" HeaderStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="in_out_box" FilterControlAltText="Filter IN_OUT_BOX column"
                                                HeaderText="In/Out" UniqueName="in_out_box" HeaderStyle-Width="100px" HeaderStyle-HorizontalAlign="Center"
                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="username" FilterControlAltText="Filter USERNAME column"
                                                HeaderText="User" UniqueName="username" HeaderStyle-Width="140px" HeaderStyle-HorizontalAlign="Center"
                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="comments" FilterControlAltText="Filter COMMENTS column"
                                                HeaderText="Comments" UniqueName="comments" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Width="350px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                HeaderStyle-Font-Bold="true">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table align="right">
                                    <tr>
                                        <td style="width: 40px;">
                                            <asp:Label ID="lblAge" runat="server" Text="Age"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbAge" runat="server" Width="50px" ReadOnly="True" Style="text-align: right;"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
<telerik:RadScriptBlock ID="rcbHistory" runat="server">
    <script type="text/javascript">
        function rgHistory_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 150;
            var rwHistory = $find("<%= rwHistory.ClientID%>");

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

            if (rwHistory != null) {
                rwHistory.set_height(document.getElementById("<%= tblClmHistory.ClientID %>").clientHeight + 55 + "px");
            }
        }
        function HistoryEmptyGrid() {
            var rgHistory = $find("<%= rgHistory.ClientID %>");
            rgHistory.get_masterTableView().clearSelectedItems();
            rgHistory.get_masterTableView().set_virtualItemCount(0);
            rgHistory.get_masterTableView().set_dataSource(new Array());
            rgHistory.get_masterTableView().dataBind();
        }
       
        function PreventBackSpaceTemp(sender, e) {
            if (sender.readOnly) {
                var evt = e || window.event;
                if (evt) {
                    var keyCode = evt.charCode || evt.keyCode;
                    if (keyCode === 8) {
                        if (evt.preventDefault) {
                            evt.preventDefault();
                        } else {
                            evt.returnValue = false;
                        }
                    }
                }
            }
        }
        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }
        function ucClmHistory() {
            $find("<%= ralpHistory.ClientID %>").show("<%= rgHistory.ClientID %>");
            HistoryEmptyGrid()
            wsClaims.GetClmHistory(document.getElementById("<%= hfClmHdrId.ClientID %>").value, GetClmHistorySuccess, GetClmHistoryFailure);
        }


        function GetClmHistorySuccess(HistoryList) {
            var rgHistory = $find("<%= rgHistory.ClientID %>").get_masterTableView();

            if (HistoryList.length > 0) {
                if (HistoryList[0].ErrMsg == "SUCCESS") {
                    rgHistory.set_dataSource(HistoryList)
                    rgHistory.dataBind();
                }
                else {
                    alert(HistoryList[0].ErrMsg);
                }
            }
            rgHistory_GridCreated($find("<%= rgHistory.ClientID %>"), '');
            $find("<%= ralpHistory.ClientID %>").hide("<%= rgHistory.ClientID %>");
            if (typeof hideAjax == 'function')
                hideAjax();
        }
        
        function GetClmHistoryFailure(result) {
            $find("<%= ralpHistory.ClientID %>").hide("<%= rgHistory.ClientID %>");
            alert("Problem in getting details. Please contact administrator.");
        }
        function rgHistory_OnRowDataBound(sender, args) {
            var rtbAge = $find("<%= rtbAge.ClientID %>");
            var ClmAge = args.get_dataItem()["ClmAge"]
            rtbAge.set_value(ClmAge);
        }

        function rgHistory_OnDataBound(sender, args) {
            if ($find(sender.get_id()).get_masterTableView().get_dataItems().length > 0) {
                $find(sender.get_id()).get_masterTableView().selectItem(0);
            }
        }
    </script>
</telerik:RadScriptBlock>
