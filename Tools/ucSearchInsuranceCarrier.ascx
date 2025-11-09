<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucSearchInsuranceCarrier.ascx.vb"
    Inherits="Tools_ucInsuranceCarrier" %>
<asp:HiddenField ID="hfStuGrpID" runat="server" />
<asp:HiddenField ID="hfBillThroughAMD" runat="server" />

<telerik:RadAjaxLoadingPanel ID="ralpSearchCarrier" runat="server" Skin="Vista">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbSelectStudent" runat="server">
    <script type="text/javascript">
        var selButtonText = "";
        var alertFlag = "YES";
        function ucSelectCarrier() {
            document.getElementById("<%= chkInscarrier.ClientID %>").checked = false;
            document.getElementById("<%= chkInscarrier.ClientID %>").style.visibility = "hidden";
            document.getElementById("<%= chkInscarrier.ClientID %>").style.display = "none";
            document.getElementById("<%= lblInsCarrierMsg.ClientID %>").style.display = "none";
            document.getElementById("<%= lblInsCarrierMsg.ClientID %>").style.visibility = "hidden";
            $find("<%= rwSearchInsuranceResult.ClientID %>").show();

            if (document.getElementById("<%= hfBillThroughAMD.ClientID %>").value == "Y") {

                document.getElementById("<%= lblCarrierMsg.ClientID %>").innerHTML = "Enter first few letters of Insurance Carrier Name and at least the first number of Zip Code to Select Carrier";
                document.getElementById("<%= lblZip.ClientID %>").innerHTML = "Zip";
            }
            else {
                document.getElementById("<%= lblCarrierMsg.ClientID %>").innerHTML = "Enter first few letters of Insurance Carrier Name and at least the first letter of State to Select Carrier";
                document.getElementById("<%= lblZip.ClientID %>").innerHTML = "State";
            }

            EmptyCarrierGrid();
            document.getElementById("<%= txtSearchCarrierName.ClientID %>").value = "";

        }

        function EmptyCarrierGrid() {
            $find("<%= rgInsSearchResults.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            $find("<%= rgInsSearchResults.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgInsSearchResults.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwSearchInsuranceResult.ClientID %>").set_height(200);

            var scrollArea = $find("<%= rgInsSearchResults.ClientID %>").GridDataDiv;
            scrollArea.style.height = "50px";
        }

        function txtSearch_onkeydown(sender, args) {
            if (args.keyCode == 13) {
                document.getElementById("<%= btnInsSearch.ClientID %>").click();
                return false;
            }
        }

        function btnInsSearch_OnClientClicked(sender, args) {
            document.getElementById("<%= chkInscarrier.ClientID %>").checked = false;
            document.getElementById("<%= chkInscarrier.ClientID %>").style.visibility = "visible";
            document.getElementById("<%= chkInscarrier.ClientID %>").style.display = "";
            document.getElementById("<%= lblInsCarrierMsg.ClientID %>").style.display = "";
            document.getElementById("<%= lblInsCarrierMsg.ClientID %>").style.visibility = "visible";
         
            $find("<%= rgInsSearchResults.ClientID %>").clearSelectedItems();
            var txtSearchCarrierName = document.getElementById("<%= txtSearchCarrierName.ClientID %>").value;
            var txtSearchZip = document.getElementById("<%= txtSearchZip.ClientID %>").value;
            if (document.getElementById("<%= hfBillThroughAMD.ClientID %>").value == "Y") {
                document.getElementById("<%= lblZip.ClientID %>").innerHTML = "Zip";

            }
            else

                document.getElementById("<%= lblZip.ClientID %>").innerHTML = "State";

            if (txtSearchCarrierName.trim() == "") {
                EmptyCarrierGrid();
                document.getElementById("<%= chkInscarrier.ClientID %>").style.visibility = "hidden";
                document.getElementById("<%= chkInscarrier.ClientID %>").style.display = "none";
                document.getElementById("<%= lblInsCarrierMsg.ClientID %>").style.display = "none";
                document.getElementById("<%= lblInsCarrierMsg.ClientID %>").style.visibility = "hidden";
                var ErrMsg = "";
                if (txtSearchCarrierName.trim() == "") {
                    ErrMsg = "Please enter some character for Carrier Name";
                }
                alert(ErrMsg);
                sender.set_autoPostBack(false);
            }
            else {

                BindCarrierGrid();

            }
        }

        function BindCarrierGrid() {

            var filterCond = "";
            var masterTableView = $find("<%= rgInsSearchResults.ClientID %>").get_masterTableView();
            $find("<%= ralpSearchCarrier.ClientID %>").show("<%= rgInsSearchResults.ClientID %>");

            wsBackStage.GetCarriersList(masterTableView.get_sortExpressions().toString(), document.getElementById("<%= txtSearchCarrierName.ClientID %>").value, document.getElementById("<%= txtSearchZip.ClientID %>").value, document.getElementById("<%= hfStuGrpID.ClientID %>").value
            , document.getElementById("<%= hfBillThroughAMD.ClientID %>").value, GetCarrierListSuccess);
            return false;
        }


        function rgInsSearchResults_onCommand(sender, args) {
            BindCarrierGrid();
            args.set_cancel(true);
        }

        function GetCarrierListSuccess(CarrierList) {
            var masterTableView = $find("<%= rgInsSearchResults.ClientID %>").get_masterTableView();

            if (CarrierList.length > 0) {
                if (CarrierList[0].ErrMsg == "SUCCESS") {

                    masterTableView.set_dataSource(CarrierList)

                    masterTableView.dataBind();
                }
                else {
                    alert(CarrierList[0].ErrMsg);
                }
            }
            else {
                EmptyCarrierGrid();


            }

            ResizeCarrierGrid();
            $find("<%= ralpSearchCarrier.ClientID %>").hide("<%= rgInsSearchResults.ClientID %>");
        }

        function txtSearch_onblur(txtID) {
            if (document.getElementById(txtID).value == "") {


            }
        }
        function rgSearchResults_OnRowSelected(sender, args) {
            var grid = sender;
            var MasterTable = grid.get_masterTableView();
            var row = MasterTable.get_dataItems()[args.get_itemIndexHierarchical()];
            var carrierName = MasterTable.get_selectedItems()[0].getDataKeyValue("carrier_name");
            var carrierAddress1 = MasterTable.getCellByColumnUniqueName(row, "Address1").innerHTML;
            var carrierAddress2 = MasterTable.getCellByColumnUniqueName(row, "Address2").innerHTML;
            var carrierCity = MasterTable.getCellByColumnUniqueName(row, "City").innerHTML;
            var careerState = MasterTable.getCellByColumnUniqueName(row, "State").innerHTML;
            var carrierZip = MasterTable.getCellByColumnUniqueName(row, "ZipCode").innerHTML;
            var ins_car_id = (MasterTable.get_selectedItems()[0].getDataKeyValue("ins_car_id") == null) ? "" : MasterTable.get_selectedItems()[0].getDataKeyValue("ins_car_id");
             var amd_car_id = MasterTable.get_selectedItems()[0].getDataKeyValue("amd_car_id");
             var pm_ins_car_id = (MasterTable.get_selectedItems()[0].getDataKeyValue("pm_ins_car_id") == null) ? "" : MasterTable.get_selectedItems()[0].getDataKeyValue("pm_ins_car_id");
            var amd_ext_car_look_id = (MasterTable.get_selectedItems()[0].getDataKeyValue("amd_ext_car_look_id") == null) ? "" : MasterTable.get_selectedItems()[0].getDataKeyValue("amd_ext_car_look_id");
            var AMD = document.getElementById("<%= hfBillThroughAMD.ClientID %>").value;
            ucSelectedCarrInfoDetails(carrierName, carrierAddress1, carrierAddress2, carrierCity, careerState, carrierZip, ins_car_id, pm_ins_car_id, amd_ext_car_look_id, AMD);
            document.getElementById("<%= txtSearchCarrierName.ClientID %>").value = "";
            document.getElementById("<%= txtSearchZip.ClientID %>").value = "";
            $find("<%= rwSearchInsuranceResult.ClientID %>").close();
        }


        function ResizeCarrierGrid() {
            var scrollArea = $find("<%= rgInsSearchResults.ClientID %>").GridDataDiv;
            var dataHeight = $find("<%= rgInsSearchResults.ClientID %>").get_masterTableView().get_element().clientHeight;

            if ($find("<%= rgInsSearchResults.ClientID %>").get_masterTableView().get_dataItems().length == 0) {

                scrollArea.style.height = "50px";

            }

            else
                scrollArea.style.height = dataHeight + "px";

           if (dataHeight > 200)
                scrollArea.style.height = "200px";

            else if (dataHeight > 350)
                scrollArea.style.height = "350px";
             $find("<%= rwSearchInsuranceResult.ClientID %>").set_height($find("<%= rgInsSearchResults.ClientID %>").clientHeight + 60);

        }
        function rwSearchInsurance_Close(sender, args) {
           document.getElementById("<%= txtSearchCarrierName.ClientID %>").value = "";
            document.getElementById("<%= txtSearchZip.ClientID %>").value = "";
        }

        function chkInscarrier_onClick() {
            if (document.getElementById("<%= chkInscarrier.ClientID %>").checked) {
                $find("<%= rwSearchInsuranceResult.ClientID %>").close();
                ucNotFindCarrier()
                return false;
            }
            return false;
        }

    </script>
</telerik:RadScriptBlock>
<telerik:RadWindow EnableShadow="true" Skin="Web20" Behaviors="Move, Close, Resize"
    OnClientClose="rwSearchInsurance_Close" KeepInScreenBounds="true" ID="rwSearchInsuranceResult"
    Title="Carrier Search Results" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
    Width="800px" Height="470px" runat="server" Modal="true">
    <ContentTemplate>
        <table runat="server" cellpadding="0" cellspacing="0" id="tblInsuranceSearch">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td colspan="5">
                                <asp:Label ID="lblCarrierMsg" runat="Server" SkinID="NoBold" Text=""></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblCarrierName" runat="Server" Text="Carrier Name"></asp:Label>
                            </td>
                            <td>
                                &nbsp;<asp:TextBox ID="txtSearchCarrierName" runat="server" TabIndex="1" onblur="txtSearch_onblur(this.id)" Width="230px"
                                    onkeydown="return txtSearch_onkeydown(this,event)"></asp:TextBox>
                                &nbsp;
                                <asp:Label ID="lblManSearchCarrierName" Text="*" runat="server" ForeColor="Red"></asp:Label>
                                <span style="color: Red"></span>
                            </td>
                            <td>
                                &nbsp;<asp:Label ID="lblZip" runat="Server" Text="Zip"></asp:Label>
                            </td>
                            <td>
                                &nbsp;<asp:TextBox ID="txtSearchZip" runat="server" TabIndex="2" onblur="txtSearch_onblur(this.id)"
                                    onkeydown="return txtSearch_onkeydown(this,event)"></asp:TextBox>
                                &nbsp;
                            </td>
                            <td>
                                &nbsp;<telerik:RadButton ID="btnInsSearch" runat="server" Text="Search" TabIndex="3"
                                    AutoPostBack="false" OnClientClicked="btnInsSearch_OnClientClicked" OnClick="btnInsSearch_Click"
                                    ValidationGroup="ValidateSearchIns" CausesValidation="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:UpdatePanel runat="server" ID="uPanel" UpdateMode="Conditional">
                        <ContentTemplate>
                            <table>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgInsSearchResults" runat="server" PageSize="100" AllowSorting="True"
                                            AutoGenerateColumns="False" GridLines="None" HeaderStyle-HorizontalAlign="Center"
                                            ShowStatusBar="True" Width="736px">
                                            <GroupingSettings CaseSensitive="False"></GroupingSettings>
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings ClientEvents-OnRowSelected="rgSearchResults_OnRowSelected" Scrolling-AllowScroll="true"
                                                Scrolling-UseStaticHeaders="true">
                                                <Selecting AllowRowSelect="True" EnableDragToSelectRows="False"></Selecting>
                                                <ClientEvents OnCommand="rgInsSearchResults_onCommand" />
                                            </ClientSettings>
                                            <MasterTableView AllowMultiColumnSorting="True" NoMasterRecordsText="No Records Found."
                                                UseAllDataFields="True" PagerStyle-AlwaysVisible="true" ClientDataKeyNames="ins_car_id, amd_ext_car_look_id, carrier_name,pm_ins_car_id"
                                                DataKeyNames="ins_car_id">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No records to display.</center>
                                                </NoRecordsTemplate>
                                                <CommandItemSettings ExportToPdfText="Export to Pdf"></CommandItemSettings>
                                                <RowIndicatorColumn FilterControlAltText="Filter RowIndicator column">
                                                </RowIndicatorColumn>
                                                <ExpandCollapseColumn FilterControlAltText="Filter ExpandColumn column">
                                                </ExpandCollapseColumn>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn Text="Sel?" UniqueName="selectRow">
                                                        <HeaderStyle Width="35px" />
                                                        <ItemStyle Width="35px" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="carrier_name" HeaderText="Carrier Name" UniqueName="default"
                                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="address_1" HeaderText="Address 1" UniqueName="Address1"
                                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="address_2" HeaderText="Address 2" Display="false"
                                                        UniqueName="Address2" AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True"
                                                        CurrentFilterFunction="StartsWith">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="city" HeaderText="City" UniqueName="City" AndCurrentFilterFunction="StartsWith"
                                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="state" HeaderText="State" UniqueName="State"
                                                        AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Zip" UniqueName="ZipCode" DataField="zip" AndCurrentFilterFunction="StartsWith"
                                                        AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                                <EditFormSettings>
                                                    <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                                    </EditColumn>
                                                </EditFormSettings>
                                                <PagerStyle AlwaysVisible="True" Mode="NextPrevNumericAndAdvanced"></PagerStyle>
                                            </MasterTableView>
                                            <HeaderStyle Font-Bold="True" Font-Italic="False" Font-Overline="False" Font-Strikeout="False"
                                                Font-Underline="False" HorizontalAlign="Center" Wrap="True" />
                                            <PagerStyle PagerTextFormat="Change page: {4} &amp;nbsp;Page &lt;strong&gt;{0}&lt;/strong&gt; of &lt;strong&gt;{1}&lt;/strong&gt;, Carrier Name &lt;strong&gt;{2}&lt;/strong&gt; to &lt;strong&gt;{3}&lt;/strong&gt; of &lt;strong&gt;{5}&lt;/strong&gt;." />
                                            <FilterMenu EnableImageSprites="False">
                                            </FilterMenu>
                                            <HeaderContextMenu EnableImageSprites="True" CssClass="GridContextMenu GridContextMenu_Default">
                                            </HeaderContextMenu>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <table>
                                            <tr>
                                                <td>
                                                    <input id="chkInscarrier" type="checkbox" runat="server" name="chkInscarrier"  onclick="if(this.checked){chkInscarrier_onClick()}" />
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblInsCarrierMsg" runat="server" Text="I did not find my Carrier Name in the existing list"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </td>
            </tr>
        </table>
    </ContentTemplate>
</telerik:RadWindow>
