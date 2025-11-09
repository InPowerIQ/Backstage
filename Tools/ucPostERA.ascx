<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPostERA.ascx.vb" Inherits="Tools_ucPostERA" %>
<telerik:RadAjaxLoadingPanel ID="ralpPostERA" runat="server" Skin="Vista">
</telerik:RadAjaxLoadingPanel>
<telerik:RadAjaxManagerProxy ID="ramPostERA" runat="server">
    <AjaxSettings>
        <telerik:AjaxSetting AjaxControlID="tblPostERA">
            <UpdatedControls>
                <telerik:AjaxUpdatedControl ControlID="tblPostERA" LoadingPanelID="ralpPostERA" />
            </UpdatedControls>
        </telerik:AjaxSetting>
    </AjaxSettings>
</telerik:RadAjaxManagerProxy>
<telerik:RadScriptBlock ID="rsbPostERA" runat="server">
    <script type="text/javascript">
        function rbPostERA_OnClientClicking(sender, args) {
            var rgERAClaims = $find('<%=rgERAClaims.ClientID %>').get_masterTableView();
            if (rgERAClaims.get_selectedItems().length == 0) {
                alert("Please select atleast one Claim");
                args.set_cancel(true);
            }
            else {
                sender.click();
                sender.set_enabled(false);
            }
        }

        function rgERAClaims_OnGridCreated(sender, args) {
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

            if (document.getElementById("<%= hfERAFiltering.ClientID %>").value == "No")
                var rgERAClaimsGridHt = (browserWinHeight * 0.6) - 20;
            else
                var rgERAClaimsGridHt = (browserWinHeight * 0.5) - 5;

            var rgERAClaimsScrollArea = $find("<%= rgERAClaims.ClientID %>").GridDataDiv;
            var rgERAClaimsdataHeight = $find("<%= rgERAClaims.ClientID %>").get_masterTableView().get_element().clientHeight;
            if (rgERAClaimsScrollArea != null) {
                if (rgERAClaimsGridHt > rgERAClaimsdataHeight) {
                    rgERAClaimsScrollArea.style.height = rgERAClaimsdataHeight + "px";
                }
                else {
                    rgERAClaimsScrollArea.style.height = rgERAClaimsGridHt + "px";
                }
            }
        }

        function lnkReaDesc_OnClientClick(sender, reaDesc) {
            wsPMSystem.GetReaCodeDesc(sender.innerHTML,
            function GetReaCodeDescSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= lblNotes.ClientID %>").innerHTML = result.split("|")[1];
                    $find("<%= rwReaCodeDesc.ClientID %>").show();
                } else {
                    alert(result.split("|")[1]);
                }

            },
            function GetReaCodeDescFailure(result) {
                alert(result.get_message());
            });
            return false;
        }

        function rbReaCodeDescOk_OnClientClicked(sender, args) {
            $find("<%= rwReaCodeDesc.ClientID %>").close();
        }

        function lnkERAClmPostedAmt_OnClientClick(sender) {          
            BindERAJournalGrid(document.getElementById(sender.id.replace("lnkERAClmPostedAmt", "hfERAClmHdrID")).value);
            return false;
        }

        function BindERAJournalGrid(ERAClmHdrID) {
            $find("<%= ralpPostERA.ClientID %>").show($find("<%= rgERAJournal.ClientID %>"));
            wsPMSystem.GetERAJournalList(ERAClmHdrID, GetERAJournalSuccess, GetERAJournalFailure);
            return false;
        }

        function GetERAJournalSuccess(ERAjournalList) {
            var masterTableView = $find("<%= rgERAJournal.ClientID %>").get_masterTableView();
            if (ERAjournalList.length > 0) {
                if (ERAjournalList[0].ErrMsg == "SUCCESS") {
                    masterTableView.set_dataSource(ERAjournalList);
                    masterTableView.dataBind();
                }
                else {
                    alert(ERAjournalList[0].ErrMsg);
                }
            }
            else {
                EmptyERAJournalGrid();
            }
          
            rgERAJournal_OnGridCreated($find("<%= rgERAJournal.ClientID %>"), '');
            $find("<%= rwERAJournal.ClientID %>").show();
            $find("<%= ralpPostERA.ClientID %>").hide($find("<%= rgERAJournal.ClientID %>"));
            return false;
        }

        function GetERAJournalFailure(result) {
            alert(result.get_message());
        }

        function EmptyERAJournalGrid() {
            $find("<%= rgERAJournal.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgERAJournal.ClientID %>").get_masterTableView().dataBind();
        }


        function rgERAJournal_OnGridCreated(sender, args) {          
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



            var JournalGridHt = browserWinHeight * 0.5;
            var JournalScrollArea = sender.GridDataDiv;
            var JournaldataHeight = 125;  

            if (JournalScrollArea != null) {
                if (JournalGridHt > JournaldataHeight) {
                    JournalScrollArea.style.height = JournaldataHeight + 20 + "px";
                    $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    JournalScrollArea.style.height = JournalGridHt + "px";
                    $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }

            if ($find("rwChargePosting_C_ucChargePost_ctl12_rwERAJournal") != null)
                $find("<%= rwERAJournal.ClientID %>").set_height(JournalScrollArea.style.height + 100);
        }      

    </script>
</telerik:RadScriptBlock>
<table id="tblPostERA" runat="server" width="100%">
    <tr>
        <td>
            <telerik:RadGrid ID="rgERAClaims" runat="server" CellSpacing="0" GridLines="None"
                AllowFilteringByColumn="false" AllowSorting="true" Width="100%" AllowMultiRowSelection="true">
                <ClientSettings>
                    <ClientEvents OnGridCreated="rgERAClaims_OnGridCreated" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <GroupingSettings CaseSensitive="false" />
                <MasterTableView AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center"
                    Width="100%" CommandItemDisplay="Top" ExpandCollapseColumn-Display="false" DataKeyNames="edi_era_clm_hdr_id,claimNo">
                    <CommandItemSettings ShowAddNewRecordButton="false" />
                    <CommandItemTemplate>
                        <table id="tblCmItmTmplte" runat="server" width="100%">
                            <tr>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="lnkExpandCollapse" runat="server" Text="Expand All" OnClick="lnkExpandCollapse_Click"></asp:LinkButton>
                                </td>
                                <td align="right" width="95%" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="80%" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                </td>
                                <td align="right" width="95%" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <NoRecordsTemplate>
                        <center>
                            No records to display
                        </center>
                    </NoRecordsTemplate>
                    <Columns>
                        <telerik:GridExpandColumn UniqueName="ExpandColumn" HeaderStyle-Width="2%" ItemStyle-VerticalAlign="Top"
                            ItemStyle-Width="2%">
                        </telerik:GridExpandColumn>
                        <telerik:GridClientSelectColumn UniqueName="ERAClaims">
                            <HeaderStyle Width="5%" HorizontalAlign="Center" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                        </telerik:GridClientSelectColumn>
                        <telerik:GridTemplateColumn HeaderText="Auto Post" HeaderStyle-Font-Bold="true" AllowFiltering="true"
                            FilterControlWidth="65%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                            UniqueName="status">
                            <ItemTemplate>
                                <asp:Label ID="lblAutoPost" runat="server" Text='<%#Eval("status") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Wrap="true" Width="10%" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridBoundColumn HeaderText="Claim #" DataField="claimNo" SortExpression="claimNo"
                            UniqueName="claimNo" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                            ItemStyle-Wrap="false" HeaderStyle-Width="10%" ItemStyle-Width="10%" FilterControlWidth="65%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Date of Service" DataField="dos" SortExpression="dos"
                            UniqueName="dos" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}"
                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                            HeaderStyle-Width="10%" ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Center"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Amount Billed" DataField="amtCharge" SortExpression="amtCharge"
                            DataFormatString="{0:n}" UniqueName="amtCharge" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                            ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" FilterControlWidth="65%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="ERA Payment" DataField="payment_amount" SortExpression="payment_amount"
                            DataFormatString="{0:n}" UniqueName="payment_amount" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                            ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" FilterControlWidth="65%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridTemplateColumn HeaderText="Posted Amount" DataField="clmPostedAmt" SortExpression="clmPostedAmt"
                            UniqueName="clmPostedAmt" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                            ItemStyle-Wrap="false" HeaderStyle-Width="10%" ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right"
                            FilterControlWidth="65%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                            HeaderStyle-Wrap="true">
                            <ItemTemplate>
                                <asp:Label ID="lblERAClmPostedAmt" runat="server" Text='<%# String.Format("{0:n2}",Eval("clmPostedAmt")) %>'
                                    SkinID="NoBold"></asp:Label>
                                <asp:LinkButton ID="lnkERAClmPostedAmt" runat="server" Text='<%# String.Format("{0:n2}",Eval("clmPostedAmt")) %>'
                                    OnClientClick="return lnkERAClmPostedAmt_OnClientClick(this)" Style="vertical-align: bottom"
                                    ForeColor="#0000ff"></asp:LinkButton>
                                <asp:HiddenField ID="hfERAClmHdrID" runat="server" Value='<%# Eval("amd_clm_hdr_id") %>' />
                            </ItemTemplate>
                        </telerik:GridTemplateColumn>                     
                        <telerik:GridBoundColumn HeaderText="PR Total" DataField="pr_amount" SortExpression="pr_amount"
                            DataFormatString="{0:n}" UniqueName="pr_amount" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                            ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" FilterControlWidth="65%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Posted Date" DataField="allocDate" SortExpression="allocDate"
                            DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy hh:mm tt}" UniqueName="allocDate"
                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                            HeaderStyle-Width="17%" ItemStyle-Width="17%" ItemStyle-HorizontalAlign="Center"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                            HeaderStyle-Wrap="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Provider Name" DataField="provName" SortExpression="provName"
                            UniqueName="provName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                            HeaderStyle-Width="20%" ItemStyle-Width="20%" ItemStyle-Wrap="true" HeaderStyle-Wrap="true"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Student Name" DataField="studName" SortExpression="studName"
                            UniqueName="studName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                            HeaderStyle-Width="20%" ItemStyle-Width="20%" ItemStyle-Wrap="true" HeaderStyle-Wrap="true"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                        </telerik:GridBoundColumn>
                    </Columns>
                    <NestedViewSettings DataSourceID="sdsERAClaimDetails">
                        <ParentTableRelation>
                            <telerik:GridRelationFields DetailKeyField="edi_era_clm_hdr_id" MasterKeyField="edi_era_clm_hdr_id" />
                        </ParentTableRelation>
                    </NestedViewSettings>
                    <NestedViewTemplate>
                        <telerik:RadGrid ID="rgERAClaimDetails" runat="server" CellSpacing="0" GridLines="None"
                            OnItemDataBound="rgERAClaimDetails_OnItemDataBound" Width="80%" OnItemCommand="rgERAClaimDetails_ItemCommand">
                            <MasterTableView AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center"
                                ExpandCollapseColumn-Display="false" DataKeyNames="edi_era_clm_hdr_id,edi_era_clm_det_id"
                                DataSourceID="sdsERAClaimDetails">
                                <NoRecordsTemplate>
                                    <center>
                                        No records to display
                                    </center>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridExpandColumn UniqueName="ExpandColumn" HeaderStyle-Width="2%" ItemStyle-Width="2%"
                                        ItemStyle-VerticalAlign="Top">
                                    </telerik:GridExpandColumn>
                                    <telerik:GridBoundColumn HeaderText="Procedure Code" DataField="proc_code" SortExpression="proc_code"
                                        UniqueName="proc_code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="10%" ItemStyle-Width="10%" CurrentFilterFunction="EqualTo"
                                        AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Date of Service" DataField="dos" SortExpression="dos"
                                        UniqueName="dos" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}"
                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                        HeaderStyle-Width="10%" ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Center"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Amount Billed" DataField="amtcharge" SortExpression="amtcharge"
                                        DataFormatString="{0:n}" UniqueName="amtcharge" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                                        ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" CurrentFilterFunction="EqualTo"
                                        AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Payment Amount" DataField="payamt" SortExpression="payamt"
                                        DataFormatString="{0:n}" UniqueName="payamt" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="10%" ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Allowed Amount" DataField="allowedamt" SortExpression="allowedamt"
                                        DataFormatString="{0:n}" UniqueName="allowedamt" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                                        ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" CurrentFilterFunction="EqualTo"
                                        AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                </Columns>
                                <NestedViewSettings DataSourceID="sdsERAClmDetAdj">
                                    <ParentTableRelation>
                                        <telerik:GridRelationFields DetailKeyField="edi_era_clm_det_id" MasterKeyField="edi_era_clm_det_id" />
                                    </ParentTableRelation>
                                </NestedViewSettings>
                                <NestedViewTemplate>
                                    <telerik:RadGrid ID="rgERAClmDetAdj" runat="server" CellSpacing="0" GridLines="None"
                                        Width="80%">
                                        <MasterTableView AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center"
                                            ExpandCollapseColumn-Display="false" DataSourceID="sdsERAClmDetAdj" DataKeyNames="edi_era_clm_det_id">
                                            <NoRecordsTemplate>
                                                <center>
                                                    No records to display
                                                </center>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridBoundColumn HeaderText="Group Code" DataField="adj_grp_code" SortExpression="adj_grp_code"
                                                    UniqueName="adj_grp_code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                    ItemStyle-Wrap="false" HeaderStyle-Width="10%" ItemStyle-Width="10%" CurrentFilterFunction="EqualTo"
                                                    AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn HeaderText="Reason Code" DataField="adj_reason_code"
                                                    SortExpression="adj_reason_code" UniqueName="adj_reason_code" HeaderStyle-Font-Bold="true"
                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                                                    ItemStyle-Width="10%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                    HeaderStyle-Wrap="false">
                                                    <ItemTemplate>
                                                        <asp:LinkButton ID="lnkReaDesc" runat="server" Text='<%#Eval("adj_reason_code") %>'
                                                            ForeColor="#0000ff" OnClientClick="return lnkReaDesc_OnClientClick(this)" Style="vertical-align: bottom"></asp:LinkButton>
                                                    </ItemTemplate>
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn HeaderText="Adjustment Amount" DataField="adj_amount" SortExpression="adj_amount"
                                                    DataFormatString="{0:n}" UniqueName="adj_amount" HeaderStyle-Font-Bold="true"
                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                                                    ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" CurrentFilterFunction="EqualTo"
                                                    AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:SqlDataSource ID="sdsERAClmDetAdj" runat="server" ProviderName="System.Data.OracleClient">
                                    </asp:SqlDataSource>
                                </NestedViewTemplate>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:SqlDataSource ID="sdsERAClaimDetails" runat="server" ProviderName="System.Data.OracleClient">
                        </asp:SqlDataSource>
                    </NestedViewTemplate>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr align="center">
        <td>
            <telerik:RadButton ID="rbPostERA" runat="server" Text="Post ERA" ToolTip="Post ERA"
                SingleClick="true" OnClientClicking="rbPostERA_OnClientClicking">
            </telerik:RadButton>
        </td>
    </tr>
    <tr>
        <td>
            <asp:HiddenField ID="hfERARecpID" runat="server" />
            <asp:HiddenField ID="hfERAGrpID" runat="server" />
            <asp:HiddenField ID="hfERAEdiEraID" runat="server" />
            <asp:HiddenField ID="hfERAFiltering" runat="server" />
        </td>
    </tr>
</table>
<asp:SqlDataSource ID="sdsERAClaims" runat="server" ProviderName="System.Data.OracleClient">
</asp:SqlDataSource>
<telerik:RadWindow ID="rwReaCodeDesc" runat="server" VisibleStatusbar="false" Title="Reason Description"
    AutoSize="true" Behaviors="Move" KeepInScreenBounds="true" Modal="true">
    <ContentTemplate>
        <table width="500px">
            <tr>
                <td style="vertical-align: top;">
                    <asp:Label ID="lblNotes" runat="server" SkinID="NoBold">
                    </asp:Label>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbReaCodeDescOk" runat="server" Text="Ok" OnClientClicked="rbReaCodeDescOk_OnClientClicked"
                        AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<telerik:RadWindow ID="rwERAJournal" runat="server" VisibleStatusbar="false" Title="Journal"
    AutoSize="true" Behaviors="Close,Move" KeepInScreenBounds="true" Modal="true">
    <ContentTemplate>
        <telerik:RadGrid ID="rgERAJournal" runat="server" Width="1100px" AllowSorting="false"
            CellSpacing="0" GridLines="None" AllowFilteringByColumn="false">
            <ClientSettings EnablePostBackOnRowClick="false">
                <ClientEvents OnGridCreated="rgERAJournal_OnGridCreated" />
                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
            </ClientSettings>
            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" ClientDataKeyNames="AmdRecClmDetID">
                <Columns>
                    <telerik:GridBoundColumn DataField="ProcCode" HeaderText="Procedure Code" UniqueName="ProcCode"
                        SortExpression="ProcCode">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="False" />
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn DataField="AllocCode" HeaderText="Code" UniqueName="AllocCode"
                        SortExpression="AllocCode">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" Wrap="False" />
                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" Wrap="False" />
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn DataField="AllocType" HeaderText="Type" UniqueName="AllocType"
                        SortExpression="AllocType">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="False" />
                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" Wrap="False" />
                    </telerik:GridBoundColumn>
                    <telerik:GridTemplateColumn HeaderText="Amount" UniqueName="Amount" DataField="Amount">
                        <ClientItemTemplate>      
                                                                                                    <div Style="text-align: right;" >
                                                                                                                #= Amount #        
                                                                                                                </div>                                                                                                                                                                                            
                        </ClientItemTemplate>
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="false" />
                        <ItemStyle VerticalAlign="Top" Wrap="false" Width="70px" />
                    </telerik:GridTemplateColumn>
                    <telerik:GridBoundColumn DataField="DocNum" HeaderText="Doc #" UniqueName="DocNum"
                        SortExpression="DocNum">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="False" />
                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" Wrap="False" />
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn DataField="AllocDate" HeaderText="Date" UniqueName="AllocDate"
                        DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}" SortExpression="AllocDate">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" Wrap="False" />
                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="False" />
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn DataField="TxnType" HeaderText="Transaction Type" UniqueName="TxnType"
                        SortExpression="TxnType">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="65px" Wrap="true" />
                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="65px" Wrap="False" />
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn DataField="Memo" HeaderText="Memo" UniqueName="Memo" SortExpression="Memo">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" Wrap="False" />
                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="true" />
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn DataField="LastUpdatedBy" HeaderText="User" UniqueName="LastUpdatedBy"
                        SortExpression="LastUpdatedBy">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="true" />
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn DataField="AmdRecClmDetID" HeaderText="Alloc #" UniqueName="AmdRecClmDetID"
                        SortExpression="AmdRecClmDetID">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" Wrap="False" />
                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" Wrap="False" />
                    </telerik:GridBoundColumn>
                    <telerik:GridBoundColumn DataField="OrigAmdRecClmDetID" HeaderText="Origin Alloc #"
                        UniqueName="OrigAmdRecClmDetID" SortExpression="OrigAmdRecClmDetID">
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" Wrap="true" />
                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" Wrap="False" />
                    </telerik:GridBoundColumn>
                </Columns>
            </MasterTableView>
        </telerik:RadGrid>
    </ContentTemplate>
</telerik:RadWindow>
