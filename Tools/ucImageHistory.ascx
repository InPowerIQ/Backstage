<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucImageHistory.ascx.vb"
    Inherits="Tools_ucImageHistory" %>
<telerik:RadScriptBlock ID="rsbTemplates" runat="server">
    <script type="text/javascript">
        function ucLoadImageHistory(att_id) {
            wsBackStage.GetAttachmentHistory(att_id, GetAttachmentHistoryData, GetAttachmentHistoryFailure);
        }

        function rwImgHistory_OnClientShow(sender, args) {
            rgImgHistory_GridCreated($find("<%= rgImgHistory.ClientID %>"), '');
        }


        function rgImgHistory_GridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var gridMaxHt = 250;
            var rwImgHistory = $find("<%=rwImgHistory.ClientID%>");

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

            if (rwImgHistory != null) {
                rwImgHistory.set_height(document.getElementById("<%= tblImgHistory.ClientID %>").clientHeight + 100 + "px");
            }
        }
        // Function to assign the retrived values to the Providers List radgrid
        function GetAttachmentHistoryData(dataValues) {
            if ($find("<%= rgImgHistory.ClientID %>") != null) {
                var tableView = $find("<%= rgImgHistory.ClientID %>").get_masterTableView();
                tableView.set_dataSource(new Array());
                tableView.dataBind();

                if (dataValues[0] != undefined) {
                    if (dataValues[0].ErrMsg == "SUCCESS") {
                        tableView.set_dataSource(dataValues);
                        tableView.dataBind();
                        $find("<%= rwImgHistory.ClientID %>").show();
                    }
                    else if (dataValues[0].ErrMsg != "NO RECORD") {
                        alert(dataValues[0].ErrMsg);
                    }
                }
                else {
                    alert("Problem in Retrieving Image History Details. Please Contact Administrator");
                }

            }
        }

        //Function to show ErroMessage
        function GetAttachmentHistoryFailure(result) {
            alert("Problem in Retrieving  Image History Details. Please Contact Administrator");
        }
    </script>
</telerik:RadScriptBlock>
<div>
    <table id="tblImgHistry" runat="server" cellpadding="0" cellspacing="0">
        <tr>
            <td>
                <telerik:RadWindow EnableShadow="true" Skin="Web20" Behaviors="Move, Close"
                    Title="Image History" Modal="true" ID="rwImgHistory" Opacity="100" VisibleStatusbar="false"
                    DestroyOnClose="true" KeepInScreenBounds="true" runat="server" AutoSize="true"
                    Width="750px" OnClientShow="rwImgHistory_OnClientShow">
                    <ContentTemplate>
                        <table id="tblImgHistory" runat="server" cellpadding="0" cellspacing="0" width="100%">
                            <tr>
                                <td>
                                    <table id="tblImgHstryData" cellpadding="0" cellspacing="0" width="100%">
                                        <tr id="trImgHstryData" runat="server">
                                            <td colspan="2" style="padding-top: 5px; padding-bottom: 3px; padding-left: 5px;
                                                padding-right: 5px">
                                                <telerik:RadGrid ID="rgImgHistory" runat="server" GridLines="None" AllowSorting="true"
                                                    Width="700px" AllowPaging="false">
                                                    <ClientSettings>
                                                        <Scrolling AllowScroll="true" FrozenColumnsCount="3" UseStaticHeaders="true" />
                                                        <ClientEvents OnCommand="function(){}" />
                                                    </ClientSettings>
                                                    <MasterTableView CommandItemDisplay="None" ClientDataKeyNames="AttID,AttHisID" AutoGenerateColumns="false"
                                                        DataKeyNames="AttID,AttHisID" runat="server">
                                                        <Columns>
                                                            <telerik:GridBoundColumn UniqueName="Action" DataField="Action" HeaderText="Action">
                                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="60px" />
                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="false"
                                                                    Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn UniqueName="Status" DataField="Status" HeaderText="Status">
                                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="60px" />
                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="false"
                                                                    Width="60px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn UniqueName="User" DataField="User" HeaderText="User">
                                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true"
                                                                    Width="100px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn UniqueName="Date" DataField="TimeStamp" HeaderText="Date">
                                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                                                    Width="150px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn UniqueName="RejectCode" DataField="RejectCode" HeaderText="Reject Code">
                                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true"
                                                                    Width="100px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn UniqueName="GrpNum" DataField="GrpNum" HeaderText="Group">
                                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true"
                                                                    Width="100px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn UniqueName="GrpName" DataField="GrpName" HeaderText="Group Name">
                                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="false"
                                                                    Width="150px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn UniqueName="AttComment" DataField="AttComment" HeaderText="Comment">
                                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="250px" />
                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true"
                                                                    Width="250px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn UniqueName="ClaimRef" DataField="ClaimRef" HeaderText="Claim Ref">
                                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true"
                                                                    Width="100px" />
                                                            </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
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
</div>
