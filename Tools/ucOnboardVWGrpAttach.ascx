<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucOnboardVWGrpAttach.ascx.vb" Inherits="Tools_ucOnboardVWGrpAttach" %>

<table>
    <tr>
        <td>
            <telerik:RadWindow ID="rwGrpAttach" runat="server" Behaviors="Close" Modal="true"
                DestroyOnClose="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
                Width="1140px" CenterIfModal="true" Title="Group level attachments for Entity: " OnClientShow="rwGrpAttach_OnClientShow">
                <ContentTemplate>
                    <table id="tblGrpAttach" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td align="center">
                                <telerik:RadGrid ID="rgGrpAttach" runat="server" AllowFilteringByColumn="true"
                                    AllowMultiRowSelection="false" AllowSorting="true" Width="100%" PageSize="50" AllowPaging="true" GridLines="None"
                                    PagerStyle-AlwaysVisible="true">
                                    <ClientSettings Selecting-AllowRowSelect="true">                                        
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="4" ScrollHeight="100px" />
                                        <ClientEvents OnCommand="rgGrpAttach_OnCommand" OnGridCreated="rgGrpAttach_OnGridCreated"
                                            OnRowDataBound="rgGrpAttach_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" Width="100%" CommandItemDisplay="Top"
                                        ClientDataKeyNames="att_id">
                                        <NoRecordsTemplate>
                                            <div style="text-align: left">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table id="tblCmdItmAttach" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                            <asp:LinkButton ID="lnkVWGrpAttachClearFilter" runat="server" Text="Clear Filter"
                                                                CommandName="ClearFilter" OnClientClick="return lnkVWGrpAttachClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                            <asp:LinkButton ID="lnkVWGrpAttachShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkVWGrpAttachShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                            <asp:ImageButton ID="imgVWGrpAttachRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                OnClientClick="return imgVWGrpAttachRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="for_desc" FilterControlAltText="Filter for_desc column" FilterControlWidth="70%"
                                                HeaderText="For" SortExpression="for_desc" UniqueName="for_desc" AutoPostBackOnFilter="true" AllowFiltering ="false">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                <ItemStyle Width="250px" HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="att_typ_code" FilterControlAltText="Filter att_typ_code column" FilterControlWidth="70%"
                                                HeaderText="Type" SortExpression="att_typ_code" UniqueName="att_typ_code" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="190px" />
                                                <ItemStyle Width="190px" HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column" FilterControlWidth="70%"
                                                HeaderText="Description" SortExpression="description" UniqueName="description" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="190px" />
                                                <ItemStyle Width="190px" HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                AllowFiltering="false" AllowSorting="false" UniqueName="imgGrpViewIcon">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgGrpViewIcon" runat="server" ToolTip="View Workflow Chart" ImageUrl="~/Picture/ViewIcon.png"
                                                        OnClientClick="return imgGrpViewIcon_OnClientClick(this);" Width="18px" Style="cursor: pointer"
                                                        Height="18px" />
                                                </ItemTemplate>
                                                <HeaderStyle Width="50px" HorizontalAlign="Center"></HeaderStyle>
                                                <ItemStyle Width="50px" HorizontalAlign="Center" />
                                            </telerik:GridTemplateColumn>                                           
                                            <telerik:GridDateTimeColumn DataField="creation_date" HeaderText="Creation Date"
                                                DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none"
                                                SortExpression="creation_date" FilterDateFormat="MM-dd-yyyy" UniqueName="creation_date"
                                                AutoPostBackOnFilter="true" FilterControlWidth="75%" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle Width="150px" HorizontalAlign="center" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="hc_name" FilterControlAltText="Filter hc_name column" FilterControlWidth="70%"
                                                HeaderText="Facility" SortExpression="hc_name" UniqueName="hc_name" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"/>
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="pm_res_name" FilterControlAltText="Filter pm_res_name column" FilterControlWidth="70%"
                                                HeaderText="Provider" SortExpression="pm_res_name" UniqueName="pm_res_name" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ath_tra_name" FilterControlAltText="Filter ath_tra_name column" FilterControlWidth="70%"
                                                HeaderText="Trainer" SortExpression="ath_tra_name" UniqueName="ath_tra_name" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"/>
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="wf_carr_name" FilterControlAltText="Filter wf_carr_name column" FilterControlWidth="70%"
                                                HeaderText="Carrier" SortExpression="wf_carr_name" UniqueName="wf_carr_name" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"/>
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="entity_type" FilterControlAltText="Filter entity_type column" FilterControlWidth="70%"
                                                HeaderText="Entity" SortExpression="entity_type" UniqueName="entity_type" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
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
        <td>
            <asp:HiddenField ID="hfGrpId" runat="server" />
            <asp:HiddenField ID="hfTaskTxnId" runat="server" />            
            <asp:HiddenField ID="hfViewAttId" runat="server" />
            <asp:Button ID="btnViewAttach" runat="server" Style="display: none" />
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadAjaxLoadingPanel ID="ralpVWGrpAttach" runat="server">
            </telerik:RadAjaxLoadingPanel>
        </td>
    </tr>
</table>
<telerik:RadScriptBlock ID="rsbVWGrpAttach" runat="server">
    <script type="text/javascript" lang="javascript">        

        function rwGrpAttach_OnClientShow(sender, args) {           
            $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            $find("<%= rgGrpAttach.ClientID %>").get_masterTableView().hideFilterItem();
            $telerik.findElement($find("<%= rgGrpAttach.ClientID %>").get_element(), "lnkVWGrpAttachClearFilter").style.display = "none";
            $telerik.findElement($find("<%= rgGrpAttach.ClientID %>").get_element(), "lnkVWGrpAttachShowFilter").innerHTML = "Show Filter";            
            BindGrpAttach();
        }

        function lnkVWGrpAttachShowFilter_OnClientClick(sender, args) {                        
            if (sender.innerHTML == "Show Filter") {
                $find("<%= rgGrpAttach.ClientID%>").get_masterTableView().showFilterItem();
                sender.innerHTML = "Hide Filter";
                $telerik.findElement($find("<%= rgGrpAttach.ClientID%>").get_element(), "lnkVWGrpAttachClearFilter").style.display = "";
                $find("<%= rwGrpAttach.ClientID %>").set_height(document.getElementById("<%= tblGrpAttach.ClientID %>").clientHeight + 70 + "px");
            }
            else {
                $find("<%= rgGrpAttach.ClientID%>").get_masterTableView().hideFilterItem();
                sender.innerHTML = "Show Filter";
                $telerik.findElement($find("<%= rgGrpAttach.ClientID%>").get_element(), "lnkVWGrpAttachClearFilter").style.display = "none";
                ClearGrpAttach();
            }
            return false;
        }

        function lnkVWGrpAttachClearFilter_OnClientClick(sender, args) {
            ClearGrpAttach();
            return false;
        }

        function ClearGrpAttach() {
            var rgGrpAttach = $find("<%= rgGrpAttach.ClientID%>");
            var filterRow = $telerik.$(rgGrpAttach.get_element()).find(".rgFilterRow");            
            $telerik.findElement(filterRow[0], "att_typ_code").value = "";
            $telerik.findElement(filterRow[0], "description").value = "";
            $telerik.findElement(filterRow[0], "creation_date").value = "";
            $telerik.findElement(filterRow[0], "hc_name").value = "";
            $telerik.findElement(filterRow[0], "pm_res_name").value = "";
            $telerik.findElement(filterRow[0], "ath_tra_name").value = "";
            $telerik.findElement(filterRow[0], "wf_carr_name").value = "";
            $telerik.findElement(filterRow[0], "entity_type").value = "";            
            rgGrpAttach.get_masterTableView().get_filterExpressions().clear();
            BindGrpAttach();
        }

        function imgVWGrpAttachRefresh_OnClientClick(sender, args) {
            BindGrpAttach();
            return false;
        }

        function rgGrpAttach_OnGridCreated(sender, args) {
            var browserWinHeight = document.body.clientHeight;
            var provdecidedHt;
            if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                //Non-IE                  
                browserWinHeight = window.innerHeight;
            } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                //IE 6+ in 'standards compliant Notesmode'                   
                browserWinHeight = document.documentElement.clientHeight;
            } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                //IE 4 compatible                  
                browserWinHeight = document.body.clientHeight;
            }
            var scrollArea = sender.GridDataDiv;

            if ($telerik.findElement(sender.get_element(), "lnkVWGrpAttachShowFilter").innerHTML == "Show Filter") {
                provdecidedHt = browserWinHeight * 0.37;
            }
            else {
                provdecidedHt = browserWinHeight * 0.25;
            }
            if (provdecidedHt < 50)
                provdecidedHt = 50;
            if (scrollArea != null) {
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (provdecidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    sender.GridHeaderDiv.style.marginRight = "0px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = provdecidedHt + "px";
                    sender.GridHeaderDiv.style.marginRight = "17px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }
        }

        function rgGrpAttach_OnCommand(sender, args) {
            args.set_cancel(true);
            if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                BindGrpAttach();
                return false;
            }
        }

        function BindEmptyGrpAttach() {
            var rgGrpAttach = $find("<%= rgGrpAttach.ClientID %>").get_masterTableView();
            rgGrpAttach.clearSelectedItems();
            rgGrpAttach.set_virtualItemCount(0);
            rgGrpAttach.set_dataSource(new Array());
            rgGrpAttach.dataBind();
            rgGrpAttach_OnGridCreated($find("<%= rgGrpAttach.ClientID%>"), '');
            $find("<%= rwGrpAttach.ClientID %>").set_height(document.getElementById("<%= tblGrpAttach.ClientID %>").clientHeight + 70 + "px");
        }

        function BindGrpAttach() {
            $find("<%=ralpVWGrpAttach.ClientID %>").show("<%= rgGrpAttach.ClientID %>");
            var rgGrpAttach = $find("<%= rgGrpAttach.ClientID %>").get_masterTableView();
            var grp_id = document.getElementById("<%= hfGrpId.ClientID %>").value;
            var task_txn_id = document.getElementById("<%= hfTaskTxnId.ClientID %>").value;

            if (grp_id != "") {
                wsOnboarding.GetCredentialGrpAttach(grp_id, rgGrpAttach.get_currentPageIndex().toString(),
                rgGrpAttach.get_pageSize().toString(), rgGrpAttach.get_sortExpressions().toString(), rgGrpAttach.get_filterExpressions().toList(),
                GetGrpAttachSuccess, GetGrpAttachFailure);
            }
            else {
                wsOnboarding.GetTxnDetailGrpAttach(task_txn_id, rgGrpAttach.get_currentPageIndex().toString(),
                rgGrpAttach.get_pageSize().toString(), rgGrpAttach.get_sortExpressions().toString(), rgGrpAttach.get_filterExpressions().toList(),
                GetGrpAttachSuccess, GetGrpAttachFailure);
            }

        }

        function GetGrpAttachSuccess(result) {
            var rgGrpAttach = $find("<%= rgGrpAttach.ClientID %>").get_masterTableView();
            if (result.length > 0) {
                if (result[0].ErrMsg == "SUCCESS") {
                    rgGrpAttach.set_virtualItemCount(result[0].RowCount);
                    rgGrpAttach.set_dataSource(result);
                    rgGrpAttach.clearSelectedItems();
                    rgGrpAttach.dataBind();
                    rgGrpAttach_OnGridCreated($find("<%= rgGrpAttach.ClientID %>"), '');
                    if (rgGrpAttach.get_selectedItems().length == 0)
                        rgGrpAttach.selectItem(rgGrpAttach.get_dataItems()[0].get_element());
                }
                else {                    
                    $find("<%=ralpVWGrpAttach.ClientID %>").hide("<%= rgGrpAttach.ClientID %>");
                    alert(result[0].ErrMsg);
                }
                $find("<%= rwGrpAttach.ClientID %>").set_height(document.getElementById("<%= tblGrpAttach.ClientID %>").clientHeight + 70 + "px");
            }
            else {
                BindEmptyGrpAttach();                 
                $find("<%=ralpVWGrpAttach.ClientID %>").hide("<%= rgGrpAttach.ClientID %>");
                return false;
            }
            $find("<%=ralpVWGrpAttach.ClientID %>").hide("<%= rgGrpAttach.ClientID %>");
        }

        function GetGrpAttachFailure(result) {
            alert(result.get_message());
        }

        function imgGrpViewIcon_OnClientClick(sender) {
            var rgGrpAttach = $find("<%= rgGrpAttach.ClientID %>");
            var ItemIndex = sender.getAttribute("RowIndex");
            rgGrpAttach.get_masterTableView().clearSelectedItems();
            rgGrpAttach.get_masterTableView().get_dataItems()[ItemIndex].set_selected(true);
            wsBackStage.GetAttachmentImage(rgGrpAttach.get_masterTableView().get_dataItems()[ItemIndex].getDataKeyValue("att_id"), RunAttachmentViewSuccess, RunAttachmentViewFailure);
            return false;
        }

        function RunAttachmentViewSuccess(retval) {
            if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfViewAttId.ClientID %>").value = retval.split("|")[1];
                document.getElementById("<%= btnViewAttach.ClientID %>").click();
            }
            else {
                alert(retval.split("|")[0]);
            }
        }

        function RunAttachmentViewFailure(retval) {
            alert(retval.get_message());
        }

        function rgGrpAttach_OnRowDataBound(sender, args) {
            if (args.get_item().findElement("imgGrpViewIcon") != null) {
                args.get_item().findElement("imgGrpViewIcon").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
            }
        }

    </script>
</telerik:RadScriptBlock>
