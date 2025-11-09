<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClientDefaultGlCodes.aspx.vb"
    Inherits="Admin_ClientDefaultGlCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmClientDefaultGlCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmClientDefaultGlCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramClientDefaultGlCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgClientDefaultGlCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgClientDefaultGlCodes" LoadingPanelID="ralpClientDefaultGlCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadAjaxLoadingPanel ID="ralpClientDefaultGlCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbClientDefaultGlCodes" runat="server">
            <script language="javascript" type="text/javascript">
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

                function rcbGlCategory_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbGlCategory", "lblGlCategoryDesc")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblGlDescr").innerHTML;
                    }
                }

                function rcbERLiabilityGL_OnclientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbERLiabilityGL", "lblERLiabilityGLDesc")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblERLiabilityGlDescription").innerHTML;
                    }
                }

                function rcbERLiabilityGL_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbERLiabilityGL", "lblERLiabilityGLDesc")).innerHTML = "";
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }
                
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }
                function rgClientDefaultGlCodes_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 185;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgClientDefaultGlCodes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgClientDefaultGlCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }


                window.onresize = function () {
                    rgClientDefaultGlCodes_OnGridCreated($find("<%=  rgClientDefaultGlCodes.ClientID%>"), ' ');
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }                                                                          
            </script>
        </telerik:RadScriptBlock>
        <table id="tblClientDefaultGlCodes" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgClientDefaultGlCodes" runat="server" DataSourceID="edsClientDefaultGlCodes"
                        AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowSorting="true"
                        AllowFilteringByColumn="false" AllowAutomaticUpdates="true" Width="100%" AutoGenerateColumns="false">
                        <ValidationSettings ValidationGroup="ValClientDefaultGlCodes" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgClientDefaultGlCodes_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLI_DEF_PAY_GL_ID" AllowMultiColumnSorting="true"
                            DataSourceID="edsClientDefaultGlCodes" CommandItemDisplay="Top" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Client Default GL Code" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Client Default Gl Code" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClientDefaultCode" runat="server" Text="Add Client Default Gl Code"
                                                ToolTip="Add Client Default Gl Code" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="95%">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditClientDefaultGlCodes">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="GL_TYPE" FilterControlAltText="Filter GLTYPEcolumn"
                                    HeaderText="GL Type" SortExpression="GL_TYPE" UniqueName="GL_TYPE" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbGLTYPE" runat="server" Width="100px" EmptyMessage="Select"
                                            SelectedValue='<%# Bind("GL_TYPE") %>' MaxLength="10" TabIndex="1">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="EXPENSE" Value="EXPENSE" />
                                                <telerik:RadComboBoxItem runat="server" Text="LIABILITY" Value="LIABILITY" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandGLTYPE" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGLTYPE" runat="server" ControlToValidate="rcbGLTYPE"
                                            Display="Dynamic" ErrorMessage="Please select GL Type" ForeColor="Red" ValidationGroup="ValClientDefaultGlCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlType" runat="server" Text='<%# Eval("GL_TYPE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbGLType" runat="server" Width="70px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("GL_TYPE").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbGLType_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            DropDownWidth="70px" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="EXPENSE " Value="EXPENSE" />
                                                <telerik:RadComboBoxItem runat="server" Text="LIABILITY" Value="LIABILITY" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbTaxableFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbGLType_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("GL_TYPE", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("GL_TYPE", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GL_NUMBER" HeaderText="GL Number" SortExpression="GL_NUMBER"
                                    UniqueName="GL_NUMBER" AutoPostBackOnFilter="true" FilterControlAltText="Filter GL_NUMBER column"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbGLNUMBER" runat="server" Width="80%" Text='<%# Bind("GL_NUMBER") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2" MaxLength="20" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManGLNUMBER" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGLNUMBER" runat="server" ControlToValidate="rtbGLNUMBER"
                                            Display="Dynamic" ErrorMessage="Please enter GL Number" ForeColor="Red" ValidationGroup="ValClientDefaultGlCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlNumer" runat="server" Text='<%# Eval("GL_NUMBER") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter GLDESCRIPTIONcolumn"
                                    HeaderText="GL Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" MaxLength="60" Width="90%"
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGLDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter GLDescription" ForeColor="Red" ValidationGroup="ValClientDefaultGlCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="250px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CLIENT_GL_CATEGORY.CATEGORY_CODE" FilterControlAltText="Filter CLIENT_GL_CATEGORY.CATEGORY_CODE column"
                                    SortExpression="CLIENT_GL_CATEGORY.CATEGORY_CODE" HeaderText="GL Category" UniqueName="CLIENT_GL_CATEGORY.CATEGORY_CODE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbGlCategory" runat="server" Height="250px" DropDownWidth="360px"
                                            Width="190px" TabIndex="4" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                            AppendDataBoundItems="true" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                            AllowCustomText="true" DataSourceID="edsClientGlCategory" ChangeTextOnKeyBoardNavigation="true"
                                            DataValueField="GL_CATEGORY_ID" DataTextField="CATEGORY_CODE" SelectedValue='<%# Bind ("GL_CATEGORY_ID") %>'
                                            EmptyMessage="Select" OnClientSelectedIndexChanged="rcbGlCategory_OnClientSelectedIndexChanged">
                                            <HeaderTemplate>
                                                <table width="350px">
                                                    <tr>
                                                        <td style="width: 150px;" align="left">
                                                            <asp:Label ID="lblHdrGlCategory" runat="server" Text="Category Code"></asp:Label>
                                                        </td>
                                                        <td style="width: 200px;" align="left">
                                                            <asp:Label ID="lblHdrGlCategoryDescriptions" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table width="350px">
                                                    <tr>
                                                        <td style="width: 150px;">
                                                            <asp:Label ID="lblGlCategory" runat="server" SkinID="NoBold" Text='<%# Eval("CATEGORY_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 200px;">
                                                            <asp:Label ID="lblGlDescr" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandGLCategory" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGLCategory" runat="server" ControlToValidate="rcbGlCategory"
                                            Display="Dynamic" ErrorMessage="Please select GL Category" ForeColor="Red" ValidationGroup="ValClientDefaultGlCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlDescr" runat="server" Text='<%# Eval("CLIENT_GL_CATEGORY.CATEGORY_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="220px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CLIENT_GL_CATEGORY.DESCRIPTION" FilterControlAltText="Filter CLIENT_GL_CATEGORY.DESCRIPTION column"
                                    HeaderText="GL Category Description" SortExpression="CLIENT_GL_CATEGORY.DESCRIPTION"
                                    UniqueName="CLIENT_GL_CATEGORY.DESCRIPTION" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGlCategoryDesc" runat="server" Text='<%# Eval("CLIENT_GL_CATEGORY.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblGlCategoryDesc" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlCategoryDescription" runat="server" Text='<%# Eval("CLIENT_GL_CATEGORY.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CLIENT_DEFAULT_PAYROLL_GL2.GL_NUMBER" FilterControlAltText="Filter CLIENT_DEFAULT_PAYROLL_GL2.GL_NUMBER column"
                                    HeaderText="ER Liability GL" SortExpression="CLIENT_DEFAULT_PAYROLL_GL2.GL_NUMBER"
                                    AllowFiltering="false" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" UniqueName="CLIENT_DEFAULT_PAYROLL_GL2.GL_NUMBER">
                                    <ItemTemplate>
                                        <asp:Label ID="lblErliability" runat="server" Text='<%# Eval("CLIENT_DEFAULT_PAYROLL_GL2.GL_NUMBER") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbERLiabilityGL" runat="server" DataTextField="GL_NUMBER"
                                            DataValueField="CLI_DEF_PAY_GL_ID" DataSourceID="edsERLiabilityGL" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" AllowCustomText="true"
                                            Width="110px" MarkFirstMatch="true" Height="250px" SelectedValue='<%# Bind ("ER_LIABILITY_CLI_DEF_PAY_GL_ID") %>'
                                            TabIndex="5" DropDownWidth="380px" HighlightTemplatedItems="true" EmptyMessage="Select"
                                            OnClientSelectedIndexChanged="rcbERLiabilityGL_OnclientSelectedIndexChanged"
                                            OnClientDropDownClosed="rcbERLiabilityGL_OnClientDropDownClosed">
                                            <HeaderTemplate>
                                                <table width="350px">
                                                    <tr>
                                                        <td style="width: 120px;" align="left">
                                                            <asp:Label ID="lblHdrERLiabilityGL" runat="server" Text="GL_Number"></asp:Label>
                                                        </td>
                                                        <td style="width: 230px;" align="left">
                                                            <asp:Label ID="lblHdrERLiabilityGlDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table width="350px">
                                                    <tr>
                                                        <td style="width: 120px;">
                                                            <asp:Label ID="lblERLiabilityGL" runat="server" SkinID="NoBold" Text='<%# Eval("GL_NUMBER") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 230px;">
                                                            <asp:Label ID="lblERLiabilityGlDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CLIENT_DEFAULT_PAYROLL_GL2.DESCRIPTION" FilterControlAltText="Filter CLIENT_DEFAULT_PAYROLL_GL2.DESCRIPTION column"
                                    HeaderText="ER Liability GL Description" SortExpression="CLIENT_DEFAULT_PAYROLL_GL2.DESCRIPTION"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith"
                                    AllowFiltering="false" DataType="System.String" UniqueName="CLIENT_DEFAULT_PAYROLL_GL2.DESCRIPTION">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblERLiabilityGLDesc" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_DEFAULT_PAYROLL_GL2.DESCRIPTION") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblERLiabilityGLDesc" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblERLiabilityGLDescription" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_DEFAULT_PAYROLL_GL2.DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Client Default Gl Code - {0}?"
                                    ConfirmTextFields="GL_TYPE" FilterControlAltText="Filter Delete Gltype" UniqueName="DeleteClientDefaultGlCodes">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsClientDefaultGlCodes" runat="server" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="CLIENT_DEFAULT_PAYROLL_GL" Include="CLIENT_GL_CATEGORY" OrderBy="it.GL_TYPE, it.CLIENT_GL_CATEGORY.CATEGORY_CODE, it.GL_NUMBER">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsClientGlCategory" runat="server" EnableDelete="true"
                        EnableInsert="true" EnableUpdate="true" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableFlattening="False" EntitySetName="CLIENT_GL_CATEGORY">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsERLiabilityGL" runat="server" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="CLIENT_DEFAULT_PAYROLL_GL" Where="it.GL_TYPE='LIABILITY'" OrderBy="it.GL_NUMBER">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
