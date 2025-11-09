<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucIRSAssignedProvider.ascx.vb"
    Inherits="Tools_ucIRSAssignedProvider" %>
<telerik:RadAjaxLoadingPanel ID="ralpAssignedPayee" runat="server">
</telerik:RadAjaxLoadingPanel>
<asp:HiddenField ID="hfSelectedTin" runat="server" />
<table id="tblrwAssignedPayee" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadWindow ID="rwAssignedPayee" runat="server" Title="Assign Providers to Payees"
                EnableShadow="true" VisibleStatusbar="false" Width="660px" Height="300px" Modal="true"
                Behaviors="Move,Close,Resize" KeepInScreenBounds="true" OnClientShow="rwAssignedPayee_OnClientShow">
                <ContentTemplate>
                    <table id="tblAssignedPayee" runat="server">
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgAssignedPayee" runat="server" AllowPaging="false" AutoGenerateColumns="false"
                                    Width="620px" Font-Size="8pt" EnableViewState="false" TabIndex="6" AllowMultiRowSelection="true">
                                    <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnCommand="rgAssignedPayee_OnCommand"
                                        Selecting-AllowRowSelect="true" ClientEvents-OnGridCreated="rgAssignedPayee_OnGridCreated"
                                        ClientEvents-OnRowSelected="rgAssignedPayee_OnRowSelected">
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="None" ClientDataKeyNames="fid_ssn,NAME">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn HeaderText="Name" DataField="NAME" SortExpression="NAME"
                                                UniqueName="NAME" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="120px" ItemStyle-Width="120px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="First Name" DataField="FIRST_NAME" SortExpression="FIRST_NAME"
                                                UniqueName="FIRST_NAME" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="120px" ItemStyle-Width="120px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Pty ID" DataField="PTY_ID" UniqueName="PTY_ID"
                                                SortExpression="PtyID" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td style="padding-left: 230px">
                                <telerik:RadButton ID="rbAssignedProvOK" runat="server" Text="OK" OnClientClicked="rbAssignedProvOK_OnClientClicked" Width="90px"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbAssignedProvCancel" runat="server" Text="Cancel" OnClientClicked="rbAssignedProvCancel_OnClientClicked" Width="90px"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
<asp:HiddenField ID="hfRowIndex" runat="server" />
<telerik:RadScriptBlock ID="rsbAssignedProvider" runat="server">
    <script type="text/javascript">

        function ucAssignedProviderSearch() {
            ProviderBindGrid()
        }

        function rgAssignedPayee_OnCommand(sender, args) {
            ProviderBindGrid()
            args.set_cancel(true);
        }

        function ProviderBindGrid() {
            var tin = document.getElementById("<%=hfSelectedTin.ClientID%>").value;
            $find("<%= rgAssignedPayee.ClientID %>").get_masterTableView().clearSelectedItems();
            $telerik.findElement(document, "columnSelectCheckBox").checked = false;
            wsClaims.GetAssignedProviderList(tin, GetPayeeListSuccess, GetPayeeListFailure);
        }

        function rgAssignedPayee_OnRowSelected(sender, args) {
            document.getElementById("<%= hfRowIndex.ClientID%>").value = args.get_itemIndexHierarchical();
        }

        function rbAssignedProvOK_OnClientClicked(sender, args) {
            var count = $find("<%= rgAssignedPayee.ClientID %>").get_masterTableView().get_dataItems().length;
            ReturnSelectedProvider(count, document.getElementById("<%= hfRowIndex.ClientID%>").value);
            $find("<%= rwAssignedPayee.ClientID %>").close();
        }

        function rbAssignedProvCancel_OnClientClicked(sender, args) {
            $find("<%= rwAssignedPayee.ClientID %>").close();
        }


        function GetPayeeListSuccess(PayeeList) {
            var rgAssignedPayee = $find("<%= rgAssignedPayee.ClientID %>").get_masterTableView();
            if (PayeeList.length > 0) {
                if (PayeeList[0].ErrMsg == "SUCCESS") {
                    rgAssignedPayee.set_dataSource(PayeeList);
                    rgAssignedPayee.dataBind();
                }
                else {
                    alert(PayeeList[0].ErrMsg);
                }
            }
            else {
                EmptyIRSAssignedProvider();
            }
            rgAssignedPayee_OnGridCreated($find("<%= rgAssignedPayee.ClientID %>"), '');
            $find("<%= rwAssignedPayee.ClientID %>").show();
            $find("<%= rwAssignedPayee.ClientID %>").set_height(document.getElementById("<%= tblAssignedPayee.ClientID %>").clientHeight + 50);
        }

        function EmptyIRSAssignedProvider() {
            $find("<%= rgAssignedPayee.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgAssignedPayee.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgAssignedPayee.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwAssignedPayee.ClientID %>").set_height(300);
        }

        function GetPayeeListFailure(result) {
            $find("<%= ralpAssignedPayee.ClientID %>").hide("<%= rgAssignedPayee.ClientID %>");
            alert(result.get_message());
        }

        function rgAssignedPayee_OnGridCreated(sender, args) {
            var decidedHt = 300;
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (scrollArea != null) {

                if (decidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 30 + "px";
                    $find("<%= rgAssignedPayee.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgAssignedPayee.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decidedHt + "px";
                    $find("<%= rgAssignedPayee.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgAssignedPayee.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }
            if ($find("<%= rwAssignedPayee.ClientID %>") != null) {
                $find("<%= rwAssignedPayee.ClientID %>").set_height(document.getElementById("<%= tblAssignedPayee.ClientID %>").clientHeight + 60 + "px");
            }
        }

        function rwAssignedPayee_OnClientShow(sender, args) {
            rgAssignedPayee_OnGridCreated($find("<%= rgAssignedPayee.ClientID %>"), '');
        }
  
  
    </script>
</telerik:RadScriptBlock>
