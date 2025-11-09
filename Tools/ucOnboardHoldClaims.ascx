<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucOnboardHoldClaims.ascx.vb"
    Inherits="Tools_ucOnboardHoldClaims" %>
<table>
    <tr>
        <td>
            <telerik:RadWindow ID="rwHoldClaims" runat="server" Modal="true" CenterIfModal="true"
                VisibleStatusbar="false" DestroyOnClose="true" Width="1100px" EnableShadow="true"
                Height="700px" Opacity="100" Behaviors="Close" KeepInScreenBounds="true" OnClientShow="rwHoldClaims_OnClientShow">
                <ContentTemplate>
                    <table id="tblHoldClaims" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgHoldClaims" runat="server" AllowSorting="true" AllowFilteringByColumn="false"
                                    Width="100%" GridLines="None">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnCommand="rgHoldClaims_OnCommand" OnGridCreated="rgHoldClaims_OnGridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                        <NoRecordsTemplate>
                                            No records to display
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table runat="server" width="100%">
                                                <tr>
                                                    <td align="right" valign="top" style="white-space: nowrap; height: 12px">
                                                        <asp:CheckBox ID="cbShowAll" runat="server" OnClick="return cbShowAll_onclick(this);" />
                                                    </td>
                                                    <td align="right" width="40px" style="white-space: nowrap; padding-right: 10px;">
                                                        <asp:Label ID="lblShowAll"  runat="server" Text="Show All?" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgHoldClaimsRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgHoldClaimsRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="application_name" HeaderText="Application Name"
                                                SortExpression="application_name" UniqueName="application_name" FilterControlAltText="Filter application_name column"
                                                FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Font-Bold="True" Wrap="True" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top"  Width="20%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="memo" HeaderText="MEMO" SortExpression="MEMO"
                                                UniqueName="MEMO" FilterControlAltText="Filter MEMO column" FilterControlWidth="75%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50%" Font-Bold="True" Wrap="False" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top"  Width="50%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="l_creation_date" HeaderText="Creation Date" SortExpression="l_creation_date"
                                                UniqueName="l_creation_date" FilterControlAltText="Filter l_creation_date column"
                                                FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"  Width="15%" Wrap="False" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top"  Width="15%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="created_by" HeaderText="Created By" SortExpression="CREATED_BY"
                                                UniqueName="CREATED_BY" FilterControlAltText="Filter CREATED_BY column" FilterControlWidth="75%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"  Width="20%" Wrap="False" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top"  Width="20%"/>
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="l_last_update_date" HeaderText="Released Date"
                                                SortExpression="l_last_update_date" UniqueName="status" FilterControlAltText="Filter l_last_update_date column"
                                                FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"  Width="15%" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top"  Width="15%" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="last_updated_by" HeaderText="Released By" SortExpression="last_updated_by"
                                                UniqueName="last_updated_by" FilterControlAltText="Filter last_updated_by column"
                                                FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"  Width="20%" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true"  Width="20%" />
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
    <tr>
        <asp:HiddenField ID="hfHoldClaimGrpId" runat="server" />  
        <asp:HiddenField ID="hfHoldHcId" runat="server" />      
    </tr>
</table>
<telerik:RadAjaxLoadingPanel ID="ralpHoldClaims" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbHoldClaims" runat="server">
    <script type="text/javascript">
        function rwHoldClaims_OnClientShow(sender, args) {
            $telerik.findElement($find("<%= rgHoldClaims.ClientID %>").get_element(), "cbShowAll").checked = false;
            BindHoldClaims();
        }

        function BindHoldClaims() {
            var cbShowAll;
            $find("<%= ralpHoldClaims.ClientID %>").show("<% =tblHoldClaims.ClientID %>");
            if ($telerik.findElement($find("<%= rgHoldClaims.ClientID %>").get_element(), "cbShowAll").checked == true) {
                cbShowAll = 'Y';
            }
            else {
                cbShowAll = 'N';
            }
            wsOnboarding.GetHoldClaims(document.getElementById("<%= hfHoldClaimGrpId.ClientID%>").value, document.getElementById("<%= hfHoldHcId.ClientID%>").value, cbShowAll, $find("<%= rgHoldClaims.ClientID %>").get_masterTableView().get_sortExpressions().toString(), GetHoldClaimsSuccess, GetHoldClaimsFailure);
         }

        function GetHoldClaimsSuccess(result) {
            var rgHoldClaims = $find("<%= rgHoldClaims.ClientID %>").get_masterTableView();
            if (result.length > 0) {
                if (result[0].Err_Msg == "SUCCESS") {
                    rgHoldClaims.clearSelectedItems();
                    rgHoldClaims.set_dataSource(result);
                    rgHoldClaims.dataBind();
                    rgHoldClaims_OnGridCreated($find("<%= rgHoldClaims.ClientID %>"), '');
                    if (rgHoldClaims.get_selectedItems().length == 0)
                        rgHoldClaims.selectItem(rgHoldClaims.get_dataItems()[0].get_element());
                    $find("<%= ralpHoldClaims.ClientID %>").hide("<% =tblHoldClaims.ClientID %>");
                }
                else {
                    $find("<%= ralpHoldClaims.ClientID %>").hide("<% =tblHoldClaims.ClientID %>");
                    alert(result[0].Err_Msg);
                }
            }
            else {
                BindEmptyHoldClaims();
            }
            $find("<%= rwHoldClaims.ClientID %>").set_height(document.getElementById("<%= tblHoldClaims.ClientID %>").clientHeight + 70 + "px");
            $find("<%= ralpHoldClaims.ClientID %>").hide("<% =tblHoldClaims.ClientID %>");
            return false;
        }

        function GetHoldClaimsFailure(result) {
            $find("<%= ralpHoldClaims.ClientID %>").hide("<% =tblHoldClaims.ClientID %>");
            alert(result.get_message());
        }

        function rgHoldClaims_OnGridCreated(sender, args) {
            var browserWinHeight;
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

            var otherCtrlHt = 170;
            var usableHt = browserWinHeight - otherCtrlHt;
            var decideHt = usableHt * 0.9;

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (decideHt > dataHeight) {
                scrollArea.style.height = dataHeight + "px";
                $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = decideHt + "px";
                $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
        }

        function rgHoldClaims_OnCommand(sender, args) {
            args.set_cancel(true);
            if (args.get_commandName() == "Sort") {
                BindHoldClaims();
            }
        }

        function BindEmptyHoldClaims() {
            var rgHoldClaims = $find("<%= rgHoldClaims.ClientID %>").get_masterTableView();
            rgHoldClaims.clearSelectedItems();
            rgHoldClaims.set_dataSource(new Array());
            rgHoldClaims.dataBind();
            rgHoldClaims_OnGridCreated($find("<%= rgHoldClaims.ClientID %>"), '');
            $find("<%= ralpHoldClaims.ClientID %>").hide("<% =tblHoldClaims.ClientID %>");
        }

        function imgHoldClaimsRefresh_OnClientClick(sender) {
            BindHoldClaims();
            return false;
        }

        function cbShowAll_onclick(sender) {
            BindHoldClaims();
        }
    </script>
</telerik:RadScriptBlock>
