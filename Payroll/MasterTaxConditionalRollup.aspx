<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MasterTaxConditionalRollup.aspx.vb"
    Inherits="Payroll_MasterTaxConditionalRoll_up" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />    
</head>
<body>
    <form id="frmMasterTaxConditionalRollup" runat="server">
    <telerik:RadScriptManager ID="rsmMasterTaxConditionalRollupTable" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpMasterTaxCondRollupTable" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramMasterTaxCondRollupTable" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblMasterTaxCondRollupTable">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblMasterTaxCondRollupTable" LoadingPanelID="ralpMasterTaxCondRollupTable" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbMasterTaxCode" runat="server">
        <script type="text/javascript" language="javascript">

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            // Redirect to WelcomeScreen.aspx
            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            var alertFlag = "YES";

            function rcbComboBox_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbComboBox_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        sender.commitChanges();
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                            return false;
                        }
                    }
                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbMasterTaxCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfMastertaxid.ClientID %>").value = sender.get_value();
                }
            }

            function rcbInvoice_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfInvoicemastertaxid.ClientID %>").value = sender.get_value();
                }
            }

            function rcbAccumulator_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfAccumulatormastertaxid.ClientID %>").value = sender.get_value();
                }
            }

            function rcbAccumulator_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfAccumulatormastertaxid.ClientID %>").value = sender.get_value();
                }
            }

            function rgMasterTaxConditionalRollupTable_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 190;
                var decideHt = browserWinHeight - otherCtrlHt;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + "px";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                }

                if ($find("rgMasterTaxConditionalRollupTable").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("rgMasterTaxConditionalRollupTable").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            window.onresize = function () {
                rgMasterTaxConditionalRollupTable_OnGridCreated($find("<%= rgMasterTaxConditionalRollupTable.ClientID%>"), ' ');
            }

            function rcbComboBox_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }
            
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblMasterTaxCondRollupTable" runat="server" width="80%">
            <tr>
                <td>
                    <asp:HiddenField ID="hfMastertaxid" runat="server" />
                    <asp:HiddenField ID="hfInvoicemastertaxid" runat="server" />
                    <asp:HiddenField ID="hfAccumulatormastertaxid" runat="server" />
                    <telerik:RadGrid ID="rgMasterTaxConditionalRollupTable" runat="server" DataSourceID="edsMasterTaxConditionalRollupTable"
                        AllowSorting="True" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowFilteringByColumn="false" Width="100%" AllowAutomaticUpdates="True" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic" GridLines="None">
                        <ValidationSettings ValidationGroup="valMasterTaxCode" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgMasterTaxConditionalRollupTable_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="CONDITIONAL_ROLLUP_ID, MASTER_TAX_ID, INVOICE_MASTER_TAX_ID, ACCUMULATOR_MASTER_TAX_ID"
                            DataSourceID="edsMasterTaxConditionalRollupTable" CommandItemDisplay="Top" EditMode="InPlace"
                            AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add MasterTax Conditional Roll-up Table" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add MasterTax Conditional Roll-up Table" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkMasterTax" runat="server" Text="Add MasterTax Conditional Roll-up Table"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="70px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="63px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="20px">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter MasterTaxConditionalRollupTablecolumn"
                                    UniqueName="EditMasterTaxConditionalRollupTable" InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" DataField="MASTER_TAX_CODES1.TAX_CODE"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter MASTER_TAX_CODES1.TAX_CODE column"
                                    HeaderText="Master Tax Code" SortExpression="MASTER_TAX_CODES1.TAX_CODE" UniqueName="MASTER_TAX_CODES1.TAX_CODE"
                                    FilterControlWidth="70%">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbMasterTaxCode" runat="server" EnableLoadOnDemand="true"
                                            DropDownWidth="400px" DataTextField="TAX_CODE" EmptyMessage="Select" AppendDataBoundItems="true"
                                            Filter="StartsWith" MarkFirstMatch="true" OnClientItemsRequesting="rcbComboBox_OnClientItemsRequesting"
                                            OnClientSelectedIndexChanged="rcbMasterTaxCode_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" EnableItemCaching="true"
                                            HighlightTemplatedItems="true" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                            TabIndex="1" ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" Width="80%">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px;">
                                                            <asp:Label ID="lblTaxcode" runat="server" Text="Tax Code">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblShortDescription" runat="server" Text="Short Desc">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px;" >
                                                            #= Text #     
                                                        </td>
                                                        <td align="left">
                                                            #= Attributes.short_desc #
                                                        </td>                                                                   
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetMasterTaxCode">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandMasterTaxCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvMasterTaxCode" runat="server" ControlToValidate="rcbMasterTaxCode"
                                            Display="Dynamic" ErrorMessage="Please select Master Tax Code" ForeColor="red"
                                            ValidationGroup="valMasterTaxCode"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbMasterTaxCode" runat="server" EnableLoadOnDemand="true"
                                            DropDownWidth="400px" DataTextField="TAX_CODE" EmptyMessage="Select" AppendDataBoundItems="true"
                                            MarkFirstMatch="true" OnClientItemsRequesting="rcbComboBox_OnClientItemsRequesting"
                                            OnClientSelectedIndexChanged="rcbMasterTaxCode_OnClientSelectedIndexChanged"
                                            HighlightTemplatedItems="true" Filter="StartsWith" EnableItemCaching="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                            OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" TabIndex="1" Text='<%# Eval("MASTER_TAX_CODES1.TAX_CODE") %>'
                                            ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" Width="80%">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px;">
                                                            <asp:Label ID="lblTaxcode" runat="server" Text="Tax Code">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblShortDescription" runat="server" Text="Short Desc">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px;" >
                                                            #= Text #     
                                                        </td>
                                                        <td align="left">
                                                            #= Attributes.short_desc #
                                                        </td>                                                                   
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetMasterTaxCode">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandMasterTaxCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvMasterTaxCode" runat="server" ControlToValidate="rcbMasterTaxCode"
                                            Display="Dynamic" ErrorMessage="Please select Master Tax Code" ForeColor="red"
                                            InitialValue="" ValidationGroup="valMasterTaxCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMasterTax" runat="server" SkinID="NoBold" Text='<%# Eval("MASTER_TAX_CODES1.TAX_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25%" Font-Bold="True" />
                                    <ItemStyle Width="25%" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" DataField="MASTER_TAX_CODES2.TAX_CODE"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter MASTER_TAX_CODES2.TAX_CODE column"
                                    HeaderText="Invoice" SortExpression="MASTER_TAX_CODES2.TAX_CODE" UniqueName="MASTER_TAX_CODES2.TAX_CODE"
                                    FilterControlWidth="70%">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbInvoice" runat="server" EnableLoadOnDemand="true" DataTextField="TAX_CODE"
                                            MarkFirstMatch="true" DropDownWidth="400px" EmptyMessage="Select" AppendDataBoundItems="true"
                                            EnableItemCaching="true" ResolvedRenderMode="Classic" OnClientItemsRequesting="rcbComboBox_OnClientItemsRequesting"
                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Filter="StartsWith" OnClientSelectedIndexChanged="rcbInvoice_OnClientSelectedIndexChanged"
                                            OnClientItemsRequested="rcbComboBox_OnClientItemsRequested" ChangeTextOnKeyBoardNavigation="true"
                                            HighlightTemplatedItems="true" AutoPostBack="false" TabIndex="2" Width="80%">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px;">
                                                            <asp:Label ID="lblTaxcode" runat="server" Text="Tax Code">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblShortDescription" runat="server" Text="Short Desc">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;" >
                                                                    #= Text #     
                                                            </td>
                                                            <td align="left">
                                                                    #= Attributes.short_desc #
                                                            </td>                                                                        
                                                        </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetMasterTaxCode">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lbleInvoice" runat="server" Text='<%# Eval("MASTER_TAX_CODES2.TAX_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblInvoice" runat="server" Text='<%# Eval("MASTER_TAX_CODES2.TAX_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25%" Font-Bold="True" />
                                    <ItemStyle Width="25%" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" DataField="MASTER_TAX_CODES.TAX_CODE"
                                    FilterControlAltText="Filter MASTER_TAX_CODES.TAX_CODE column" HeaderText="Accumulator"
                                    CurrentFilterFunction="StartsWith" SortExpression="MASTER_TAX_CODES.TAX_CODE"
                                    UniqueName="MASTER_TAX_CODES.TAX_CODE" FilterControlWidth="70%">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbAccumulator" runat="server" EnableLoadOnDemand="true"
                                            DataTextField="TAX_CODE" MarkFirstMatch="true" DropDownWidth="400px" EmptyMessage="Select"
                                            AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbAccumulator_OnClientSelectedIndexChanged"
                                            ResolvedRenderMode="Classic" Filter="StartsWith" OnClientItemsRequesting="rcbComboBox_OnClientItemsRequesting"
                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                            TabIndex="3" ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" Width="80%"
                                            HighlightTemplatedItems="true">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px;">
                                                            <asp:Label ID="lblTaxcode" runat="server" Text="Tax Code">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblShortDescription" runat="server" Text="Short Desc">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;"  >
                                                                    #= Text #     
                                                            </td>
                                                            <td align="left">
                                                                    #= Attributes.short_desc #
                                                            </td>                                                                        
                                                        </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="../wsPayroll.asmx" Method="GetMasterTaxCode">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbAccumulator" runat="server" EnableLoadOnDemand="true"
                                            DataTextField="TAX_CODE" MarkFirstMatch="true" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                            Filter="StartsWith" DropDownWidth="400px" EmptyMessage="Select" AppendDataBoundItems="true"
                                            OnClientSelectedIndexChanged="rcbAccumulator_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbAccumulator_OnClientDropDownClosed"
                                            ResolvedRenderMode="Classic" OnClientItemsRequesting="rcbComboBox_OnClientItemsRequesting"
                                            HighlightTemplatedItems="true" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                                            TabIndex="3" ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" Width="80%"
                                            Text='<%# Eval("MASTER_TAX_CODES.TAX_CODE") %>'>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px;">
                                                            <asp:Label ID="lblTaxcode" runat="server" Text="Tax Code">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblShortDescription" runat="server" Text="Short Desc">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;"  >
                                                                    #= Text #     
                                                            </td>
                                                            <td align="left">
                                                                    #= Attributes.short_desc #
                                                            </td>                                                                        
                                                        </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="../wsPayroll.asmx" Method="GetMasterTaxCode">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAccumulator" runat="server" Text='<%# Eval("MASTER_TAX_CODES.TAX_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25%" Font-Bold="True" />
                                    <ItemStyle Width="25%" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteMasterTaxConditionalRollupTable"
                                    ConfirmTextFormatString="Are you sure you want to delete the MasterTax Conditional Roll-up Table -{0}?"
                                    ConfirmTextFields="MASTER_TAX_CODES1.TAX_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsMasterTaxConditionalRollupTable" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="MASTER_TAX_CONDL_ROLL_UP" Include="MASTER_TAX_CODES1,MASTER_TAX_CODES2,MASTER_TAX_CODES"
                        OrderBy="it.MASTER_TAX_CODES1.TAX_CODE ASC, it.MASTER_TAX_CODES2.TAX_CODE ASC">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="hfmastertaxid" DbType="Int32" Name="MASTER_TAX_ID"
                                PropertyName="Value" />
                            <asp:ControlParameter ControlID="hfInvoicemastertaxid" DbType="Int32" Name="INVOICE_MASTER_TAX_ID"
                                PropertyName="Value" />
                            <asp:ControlParameter ControlID="hfAccumulatormastertaxid" DbType="Int32" Name="ACCUMULATOR_MASTER_TAX_ID"
                                PropertyName="Value" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:ControlParameter ControlID="hfmastertaxid" DbType="Int32" Name="MASTER_TAX_ID"
                                PropertyName="Value" />
                            <asp:ControlParameter ControlID="hfAccumulatormastertaxid" DbType="Int32" Name="ACCUMULATOR_MASTER_TAX_ID"
                                PropertyName="Value" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
