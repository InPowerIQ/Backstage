<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPostedClaims.ascx.vb"
    Inherits="Tools_ucPostedClaims" %>
<telerik:RadAjaxLoadingPanel ID="ralpPostedClaims" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbPostedClaims" runat="server">
    <script type="text/javascript">
        var btnReversePostingDtl = "";

        function imgPostedRevPostingDtl_OnClientClick(sender, ClmHdrID, stuName, procCode, allocationCode, allocNum, clmDetID, clmIndex) {
            btnReversePostingDtl = document.getElementById(sender.id.replace("imgPostedRevPostingDtl", "btnReversePostingDtls"));
            document.getElementById("<%=lblClaimValue.ClientID %>").innerHTML = ClmHdrID;
            document.getElementById("<%=lblStuNameValue.ClientID %>").innerHTML = stuName;
            document.getElementById("<%=lblProcCodeValue.ClientID %>").innerHTML = procCode;
            document.getElementById("<%=lblAllocCodeValue.ClientID %>").innerHTML = allocationCode;
            document.getElementById("<%=lblAllocNumValue.ClientID %>").innerHTML = allocNum;

            document.getElementById("<%=hfClmDetID.ClientID %>").value = clmDetID;
            document.getElementById("<%=hfClmIndex.ClientID %>").value = clmIndex;
            document.getElementById("<%=hfPostedClmHdrID.ClientID %>").value = ClmHdrID;

            $find("<%= rtbNotes.ClientID %>").set_value("");
            $find("<%= rwPostedRevClaim.ClientID %>").set_title("Void");
            $find("<%= rwPostedRevClaim.ClientID %>").show();
            return false;
        }

        function rbOK_OnClientClicked(sender, args) {
            if ($find("<%= rtbNotes.ClientID %>").get_value() != "") {
                $find("<%= rwPostedRevClaim.ClientID %>").close();

                if (btnReversePostingDtl != "") {
                    btnReversePostingDtl.click();
                }
            }
            else {
                alert("Please enter Notes");
            }
        }

        function rbCancel_OnClientClicked(sender, args) {
            btnReversePostingDtl = "";
            document.getElementById("<%=hfPostedClmHdrID.ClientID %>").value = "";
            $find("<%= rtbNotes.ClientID %>").set_value("");
            $find("<%= rwPostedRevClaim.ClientID %>").close();
        }

        function rgPostedClaims_OnGridCreated(sender, args) {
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

            if (document.getElementById("<%= hfPostFiltering.ClientID %>").value == "No") {
                var rgPostedClaimsGridHt = (browserWinHeight * 0.6) + 10;
            }
            else {
                var rgPostedClaimsGridHt = (browserWinHeight * 0.5) + 15;
            }

            var rgPostedClaimsScrollArea = $find("<%= rgPostedClaims.ClientID %>").GridDataDiv;
            var rgPostedClaimsdataHeight = $find("<%= rgPostedClaims.ClientID %>").get_masterTableView().get_element().clientHeight;
            if (rgPostedClaimsScrollArea != null) {
                if (rgPostedClaimsGridHt > rgPostedClaimsdataHeight) {
                    rgPostedClaimsScrollArea.style.height = rgPostedClaimsdataHeight + "px";
                }
                else {
                    rgPostedClaimsScrollArea.style.height = rgPostedClaimsGridHt + "px";
                }
            }
        }


        function lnkAllocCode_OnClientClick(sender) {
            wsPMSystem.GetReaCodeDesc(sender.innerHTML,
            function GetAllocCodeDescSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= lblAllocCodeDesc.ClientID %>").innerHTML = result.split("|")[1];
                    $find("<%= rwAllocCodeDesc.ClientID %>").show();
                } else {
                    alert(result.split("|")[1]);
                }

            },
            function GetAllocCodeDescFailure(result) {
                alert(result.get_message());
            });
            return false;
        }

        function rbAllocCodeDescOk_OnClientClicked(sender, args) {
            $find("<%= rwAllocCodeDesc.ClientID %>").close();
        }            

    </script>
</telerik:RadScriptBlock>
<table id="tblPostedClaims" runat="server" width="100%">
    <tr>
        <td>
            <telerik:RadGrid ID="rgPostedClaims" runat="server" GridLines="None" AllowFilteringByColumn="false"
                AllowSorting="True" AutoGenerateColumns="false" Width="100%">
                <ClientSettings>
                    <ClientEvents OnGridCreated="rgPostedClaims_OnGridCreated" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                </ClientSettings>
                <GroupingSettings CaseSensitive="false" />
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" ExpandCollapseColumn-Display="false"
                    ExpandCollapseColumn-ItemStyle-BackColor="Red" HeaderStyle-HorizontalAlign="Center"
                    DataKeyNames="claimNo,amtCharged,studName" Width="100%">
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
                        <telerik:GridExpandColumn UniqueName="ExpandColumn" HeaderStyle-Width="2%" ItemStyle-Width="2%"
                            ItemStyle-VerticalAlign="Top">
                        </telerik:GridExpandColumn>
                        <telerik:GridBoundColumn HeaderText="Claim #" DataField="claimNo" UniqueName="claimNo"
                            SortExpression="claimNo" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                            ItemStyle-Wrap="false" HeaderStyle-Width="8%" ItemStyle-Width="8%" FilterControlWidth="68%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Payer Ctrl #" DataField="payerCtrlNum" UniqueName="payerCtrlNum"
                            SortExpression="payerCtrlNum" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                            ItemStyle-Wrap="false" HeaderStyle-Width="8%" ItemStyle-Width="8%" FilterControlWidth="68%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="false">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="DOS" DataField="dos" SortExpression="dos" UniqueName="dos"
                            DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Wrap="false"
                            HeaderStyle-Width="9%" ItemStyle-Width="9%" ItemStyle-HorizontalAlign="Center"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Amount Charged" DataField="amtCharged" SortExpression="amtCharged"
                            DataFormatString="{0:n}" UniqueName="amtCharged" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                            ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" FilterControlWidth="70%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Amount Billed" DataField="amtBilled" SortExpression="amtBilled"
                            DataFormatString="{0:n}" UniqueName="amtBilled" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                            ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" FilterControlWidth="70%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Payments Posted" DataField="payment_posted"
                            SortExpression="payment_posted" DataFormatString="{0:n}" UniqueName="payment_posted"
                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                            HeaderStyle-Width="10%" ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                            HeaderStyle-Wrap="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Adjustments Posted" DataField="adjustment_posted"
                            SortExpression="adjustment_posted" DataFormatString="{0:n}" UniqueName="adjustment_posted"
                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                            HeaderStyle-Width="10%" ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                            HeaderStyle-Wrap="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Open Amount" DataField="clm_open_amt" SortExpression="clm_open_amt"
                            DataFormatString="{0:n}" UniqueName="clm_open_amt" HeaderStyle-Font-Bold="true"
                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="10%"
                            ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right" FilterControlWidth="68%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderStyle-Wrap="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Penalty/Interest Amount" DataField="excess_amount"
                            SortExpression="excess_amount" DataFormatString="{0:n}" UniqueName="excess_amount"
                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                            HeaderStyle-Width="10%" ItemStyle-Width="10%" ItemStyle-HorizontalAlign="Right"
                            FilterControlWidth="68%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                            HeaderStyle-Wrap="true">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Provider Name" DataField="provName" SortExpression="provName"
                            UniqueName="provName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                            HeaderStyle-Wrap="false" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" ItemStyle-Wrap="true" HeaderStyle-Width="11%" ItemStyle-Width="11%">
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn HeaderText="Student Name" DataField="studName" SortExpression="studName"
                            UniqueName="studName" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                            HeaderStyle-Wrap="false" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true" ItemStyle-Wrap="true" HeaderStyle-Width="12%" ItemStyle-Width="12%">
                        </telerik:GridBoundColumn>
                    </Columns>
                    <NestedViewSettings DataSourceID="sdsPostedClaimDetails">
                        <ParentTableRelation>
                            <telerik:GridRelationFields DetailKeyField="claimNo" MasterKeyField="claimNo" />
                        </ParentTableRelation>
                    </NestedViewSettings>
                    <NestedViewTemplate>
                        <telerik:RadGrid ID="rgPostedClaimDetails" runat="server" CellSpacing="0" GridLines="None"
                            AllowFilteringByColumn="false" Width="100%" AutoGenerateColumns="false" OnItemCommand="rgPostedClaimDetails_ItemCommand"
                            OnDataBound="rgPostedClaimDetails_DataBound">
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" ExpandCollapseColumn-Display="false"
                                ExpandCollapseColumn-ItemStyle-BackColor="Red" HeaderStyle-HorizontalAlign="Center"
                                DataKeyNames="claimdetno,procCode,amd_clm_hdr_id,billMethod">
                                <CommandItemSettings />
                                <Columns>
                                    <telerik:GridExpandColumn UniqueName="ExpandColumn" HeaderStyle-Width="30px" ItemStyle-VerticalAlign="Top">
                                    </telerik:GridExpandColumn>
                                    <telerik:GridBoundColumn HeaderText="CPT" DataField="procCode" SortExpression="procCode"
                                        UniqueName="procCode" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left"
                                        HeaderStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="DOS" DataField="dos" SortExpression="dos" UniqueName="dos"
                                        DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="100px"
                                        ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Center" HeaderStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Amount Charged" DataField="amtCharge" SortExpression="amtCharge"
                                        DataFormatString="{0:n}" UniqueName="amtCharge" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="100px"
                                        ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Right" HeaderStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Payment Posted" DataField="paid_amt" SortExpression="paid_amt"
                                        DataFormatString="{0:n}" UniqueName="paid_amt" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Right"
                                        HeaderStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Adjustments Posted" DataField="adj_amt" SortExpression="adj_amt"
                                        DataFormatString="{0:n}" UniqueName="adj_amt" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Right"
                                        HeaderStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Open Amount" DataField="clmDetOpenAmt" SortExpression="clmDetOpenAmt"
                                        DataFormatString="{0:n}" UniqueName="clmDetOpenAmt" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="100px"
                                        ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Right" HeaderStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                </Columns>
                                <NestedViewSettings DataSourceID="sdsPostingDetails">
                                    <ParentTableRelation>
                                        <telerik:GridRelationFields DetailKeyField="claimdetno" MasterKeyField="claimdedtno" />
                                    </ParentTableRelation>
                                </NestedViewSettings>
                                <NestedViewTemplate>
                                    <telerik:RadGrid ID="rgPostingDetails" runat="server" Width="100%" AllowSorting="false"
                                        CellSpacing="0" GridLines="None" AllowFilteringByColumn="false" OnItemDataBound="rgPostingDetails_ItemDataBound">
                                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="None" DataKeyNames="amd_rec_clm_det_id,showVoidBtn,allocation_code,amd_clm_det_id">
                                            <NoRecordsTemplate>
                                                <div>
                                                    No records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridTemplateColumn HeaderText="Allocation Code" DataField="allocation_code"
                                                    SortExpression="allocation_code">
                                                    <ItemTemplate>
                                                        <asp:LinkButton ID="lnkAllocCode" runat="server" Text='<%#Eval("allocation_code") %>'
                                                            OnClientClick="return lnkAllocCode_OnClientClick(this)" Style="vertical-align: bottom"></asp:LinkButton>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="False" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn HeaderText="Allocation Date" UniqueName="allocation_date"
                                                    DataField="allocation_date" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="False" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="False" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Amount" UniqueName="amount" HeaderStyle-Font-Bold="true"
                                                    DataField="amount" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Right"
                                                    HeaderStyle-HorizontalAlign="Center" DataFormatString="{0:n}" ItemStyle-Wrap="false"
                                                    HeaderStyle-Width="100px" ItemStyle-Width="100px" HeaderStyle-Wrap="false">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Transaction Type" UniqueName="TxnType" HeaderStyle-Font-Bold="true"
                                                    DataField="txn_type" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left"
                                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false" HeaderStyle-Width="100px"
                                                    ItemStyle-Width="100px" HeaderStyle-Wrap="false">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Allocation Type" UniqueName="allocation_type"
                                                    HeaderStyle-Font-Bold="true" DataField="allocation_type" ItemStyle-VerticalAlign="Top"
                                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                    HeaderStyle-Width="100px" ItemStyle-Width="100px" HeaderStyle-Wrap="false" Display="false">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Alloc #" DataField="amd_rec_clm_det_id" UniqueName="amd_rec_clm_det_id"
                                                    SortExpression="amd_rec_clm_det_id" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                    ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" HeaderStyle-Wrap="false"
                                                    HeaderStyle-HorizontalAlign="Center">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Origin Alloc #" DataField="orig_amd_rec_clm_det_id"
                                                    UniqueName="orig_amd_rec_clm_det_id" SortExpression="orig_amd_rec_clm_det_id"
                                                    HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                    HeaderStyle-Width="70px" ItemStyle-Width="70px" HeaderStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" HeaderStyle-Wrap="false"
                                                    UniqueName="reversePostingDtl" ItemStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                    ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="20px"
                                                    ItemStyle-Width="20px">
                                                    <ItemTemplate>
                                                        <asp:ImageButton ID="imgPostedRevPostingDtl" runat="server" ImageUrl="~/Picture/VoidClaim.png"
                                                            Width="50px" Height="15px" ToolTip="Void this post" />
                                                        <asp:Button ID="btnReversePostingDtls" runat="server" OnClick="btnReversePostingDtls_Click"
                                                            Style="display: none;" />
                                                        <asp:HiddenField ID="hfAMDRecClmDetID" runat="server" Value='<%# Eval("amd_rec_clm_det_id") %>' />
                                                    </ItemTemplate>
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn HeaderText="User" UniqueName="User" HeaderStyle-Font-Bold="true"
                                                    DataField="last_updated_by" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left"
                                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="true" HeaderStyle-Wrap="false">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Memo" UniqueName="memo" HeaderStyle-Font-Bold="true"
                                                    DataField="memo" ItemStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Left"
                                                    HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="true" HeaderStyle-Wrap="false">
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:SqlDataSource ID="sdsPostingDetails" runat="server" ProviderName="System.Data.OracleClient">
                                    </asp:SqlDataSource>
                                </NestedViewTemplate>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:SqlDataSource ID="sdsPostedClaimDetails" runat="server" ProviderName="System.Data.OracleClient">
                        </asp:SqlDataSource>
                    </NestedViewTemplate>
                    <FilterItemStyle HorizontalAlign="Left" VerticalAlign="Top" BorderWidth="100px" />
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr>
        <td align="center">
            <asp:Label ID="lblPostedErrorMsg" runat="server" ForeColor="Red"></asp:Label>
            <asp:HiddenField ID="hfPostedReceiptID" runat="server" />
            <asp:HiddenField ID="hfPostedClmHdrID" runat="server" />
            <asp:HiddenField ID="hfPostedExpClaimIndex" runat="server" />
            <asp:HiddenField ID="hfPostFiltering" runat="server" />
            <asp:HiddenField ID="hfStuName" runat="server" />
            <asp:HiddenField ID="hfProcCode" runat="server" />
            <asp:HiddenField ID="hfAllowVoid" runat="server" />
            <asp:HiddenField ID="hfCallingProgram" runat="server" />
            <asp:HiddenField ID="hfClmDetID" runat="server" />
            <asp:HiddenField ID="hfClmIndex" runat="server" />
            <asp:HiddenField ID="hfGrpID" runat="server" />
        </td>
    </tr>
</table>
<telerik:RadWindow ID="rwPostedRevClaim" runat="server" VisibleStatusbar="false"
    AutoSize="true" Behaviors="Move" KeepInScreenBounds="true" Modal="true">
    <ContentTemplate>
        <table width="100%">
            <tr>
                <td colspan="3" style="white-space: nowrap;">
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblClaimNo" runat="server" Text="Claim #:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblClaimValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblStuName" runat="server" Text="Student Name:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblStuNameValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblProcCode" runat="server" Text="Procedure Code:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblProcCodeValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblAllocCode" runat="server" Text="Allocation Code:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblAllocCodeValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblAllocNum" runat="server" Text="Alloc #: "></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblAllocNumValue" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="vertical-align: top;">
                    <asp:Label ID="lblNotes" runat="server" Text="Notes:">
                    </asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbNotes" runat="server" TextMode="MultiLine" Width="600px"
                        Height="70px" MaxLength="255">
                    </telerik:RadTextBox>
                </td>
                <td valign="top">
                    <asp:Label ID="ManNotes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="3" align="center">
                    <telerik:RadButton ID="rbOK" runat="server" Text="Void" Width="70px" OnClientClicked="rbOK_OnClientClicked"
                        AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" AutoPostBack="false"
                        Width="70px" OnClientClicked="rbCancel_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
<asp:SqlDataSource ID="sdsPostedClaims" runat="server" ProviderName="System.Data.OracleClient">
</asp:SqlDataSource>
<telerik:RadWindow ID="rwAllocCodeDesc" runat="server" VisibleStatusbar="false" Title="Allocation Description"
    AutoSize="true" Behaviors="Move" KeepInScreenBounds="true" Modal="true">
    <ContentTemplate>
        <table width="500px">
            <tr>
                <td style="vertical-align: top;">
                    <asp:Label ID="lblAllocCodeDesc" runat="server" SkinID="NoBold">
                    </asp:Label>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbAllocCodeDescOk" runat="server" Text="Ok" OnClientClicked="rbAllocCodeDescOk_OnClientClicked"
                        AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
