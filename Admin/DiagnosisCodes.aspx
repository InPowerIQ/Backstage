<%@ Page Language="VB" AutoEventWireup="false" CodeFile="DiagnosisCodes.aspx.vb"
    Inherits="Admin_DiagnosisCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmDiagnosisCode" runat="server">
    <telerik:RadScriptManager ID="rsmDiagnosisCode" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpDiagnosisCodes" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampDiagnosisCodes" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblDiagnosisCodes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblDiagnosisCodes" LoadingPanelID="ralpDiagnosisCodes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbDiagnosisCodes" runat="server">
        <script type="text/javascript" language="javascript">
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

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rgDiagnosisCode_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 165;
                var decideHt = browserWinHeight - otherCtrlHt;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                }

            }
            window.onresize = function () {
                rgDiagnosisCode_OnGridCreated($find("<%= rgDiagnosisCode.ClientID%>"), ' ');
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }

            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblDiagnosisCodes" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadGrid ID="rgDiagnosisCode" runat="server" AllowAutomaticDeletes="True"
                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                    AllowSorting="True" CellSpacing="0" DataSourceID="edsDiagnosisCodes" GridLines="None"
                    Width="100%" AllowPaging="true" PageSize="10">
                    <ValidationSettings ValidationGroup="valDiagnosisCode" />
                    <ClientSettings>
                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        <ClientEvents OnGridCreated="rgDiagnosisCode_OnGridCreated" />
                    </ClientSettings>
                    <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                        DataKeyNames="DX_ID" DataSourceID="edsDiagnosisCodes" EditMode="InPlace" InsertItemPageIndexAction="ShowItemOnCurrentPage">
                        <CommandItemSettings AddNewRecordText="Add Diagnosis Code" RefreshText="" />
                        <RowIndicatorColumn Visible="False">
                        </RowIndicatorColumn>
                        <ExpandCollapseColumn Created="True">
                        </ExpandCollapseColumn>
                        <CommandItemTemplate>
                            <table width="100%" runat="server" id="tblCmdItemTemplate">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" ToolTip="Add Diagnosis Code" />
                                    </td>
                                    <td style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkAddButton" runat="server" Text="Add Diagnosis Code" CommandName="InitInsert"
                                            SkinID="NoBold"></asp:LinkButton>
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
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="DiagnosisEdit"
                                InsertText="Save" UpdateText="Update">
                                <HeaderStyle HorizontalAlign="Center" Width="60px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="ICD_TYPE" HeaderText="Icd Type" FilterControlAltText="Filter ICD_TYPE column"
                                AutoPostBackOnFilter="true" FilterControlWidth="70%" SortExpression="ICD_TYPE"
                                UniqueName="ICD_TYPE">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbIcdType" runat="server" MarkFirstMatch="true" AllowCustomText="true"
                                        Filter="StartsWith" HighlightTemplatedItems="true" DataValueField="ID" DataTextField="Name"
                                        OnClientKeyPressing="OnClientKeyPressing" Width="80%" SelectedValue='<%# Bind("ICD_TYPE") %>'
                                        TabIndex="1">
                                        <Items>
                                            <telerik:RadComboBoxItem Value="ICD09" Text="ICD09" Selected="true" />
                                            <telerik:RadComboBoxItem Value="ICD10" Text="ICD10" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblICDTypeErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvICDType" runat="server" ControlToValidate="rcbIcdType"
                                        Display="Dynamic" ErrorMessage="Please select ICD Type" ForeColor="Red" ValidationGroup="valDiagnosisCode"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblIcdType" runat="server" Text='<%# Eval("ICD_TYPE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                <ItemStyle VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DX_CODE" FilterControlAltText="Filter DX_CODE column"
                                AutoPostBackOnFilter="true" FilterControlWidth="70%" HeaderText="Code" SortExpression="DX_CODE"
                                UniqueName="DX_CODE">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbDXCode" runat="server" MaxLength="10" Width="80%" Style="text-transform: uppercase"
                                        Text='<%#Bind("DX_CODE") %>' TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblCodeErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvDXCode" runat="server" ControlToValidate="rtbDXCode"
                                        Display="Dynamic" ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="valDiagnosisCode"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblDXCode" runat="server" Text='<%# Eval("DX_CODE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                                <ItemStyle VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                AutoPostBackOnFilter="true" FilterControlWidth="70%" HeaderText="Description"
                                SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="255" TextMode="MultiLine"
                                        Width="80%" Style="text-transform: uppercase" Text='<%#Bind("DESCRIPTION") %>'
                                        TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblDescErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                        Display="Dynamic" ErrorMessage=" Please enter Description" ForeColor="Red" ValidationGroup="valDiagnosisCode"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="40%" />
                                <ItemStyle VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="LONG_DESCRIPTION" FilterControlAltText="Filter LONG_DESCRIPTION column"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                HeaderText="Long Description" SortExpression="LONG_DESCRIPTION" UniqueName="LONG_DESCRIPTION">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbLgDescription" runat="server" MaxLength="1024" TextMode="MultiLine"
                                        Text='<%#Bind("LONG_DESCRIPTION") %>' TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        Width="80%">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblLgErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvLgDescription" runat="server" ControlToValidate="rtbLgDescription"
                                        Display="Dynamic" ErrorMessage="Please enter Long Description" ForeColor="Red"
                                        ValidationGroup="valDiagnosisCode"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblLgDesc" runat="server" Text='<%# Eval("LONG_DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50%" />
                                <ItemStyle VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="CHECK_PRE_EX" FilterControlAltText="Filter CHECK_PRE_EX column"
                                AutoPostBackOnFilter="true" HeaderText="Check Pre-Ex?" SortExpression="CHECK_PRE_EX"
                                UniqueName="CHECK_PRE_EX">
                                <FilterTemplate>
                                    <telerik:RadComboBox ID="rcbCheckPreEx" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CHECK_PRE_EX").CurrentFilterValue %>'
                                        OnClientSelectedIndexChanged="rcbCheckPreEx_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                        Width="80%">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <telerik:RadScriptBlock ID="rsbCheckPreExFlag" runat="server">
                                        <script type="text/javascript">
                                            function rcbCheckPreEx_OnClientSelectedIndexChanged(sender, args) {
                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                if (args.get_item().get_value() == "All")
                                                    tableView.filter("CHECK_PRE_EX", args.get_item().get_value(), "NoFilter");
                                                else
                                                    tableView.filter("CHECK_PRE_EX", args.get_item().get_value(), "EqualTo");

                                            }
                                        </script>
                                    </telerik:RadScriptBlock>
                                </FilterTemplate>
                                <EditItemTemplate>
                                    <asp:CheckBox ID="cbChkPreEx" runat="server" TabIndex="5" Checked='<%# IIF(Eval("CHECK_PRE_EX")="Y","True","False") %>' />
                                </EditItemTemplate>
                                <InsertItemTemplate>
                                    <asp:CheckBox ID="cbChkPreEx" runat="server" TabIndex="5" />
                                </InsertItemTemplate>
                                <ItemTemplate>
                                    <asp:CheckBox ID="cbChkPreEx" runat="server" Checked='<%# IIF(Eval("CHECK_PRE_EX")="Y","TRUE","FALSE") %>'
                                        Enabled="False" />
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="10%" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                UniqueName="DiagnosisDeletecolumn" ConfirmTextFields="DX_CODE" ConfirmTextFormatString="Are you sure you want to delete this Diagnosis Code - {0}?">
                                <HeaderStyle HorizontalAlign="Center" Width="50px" />
                                <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsDiagnosisCodes" runat="server" DefaultContainerName="ClaimCodesEntities"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="DIAGNOSIS_CODES">
                    <InsertParameters>
                        <asp:Parameter Name="CHECK_PRE_EX" DbType="String" />
                        <asp:Parameter Name="ICD_TYPE" DbType="String" DefaultValue="ICD09" />
                    </InsertParameters>
                    <UpdateParameters>
                        <asp:Parameter Name="CHECK_PRE_EX" DbType="String" />
                    </UpdateParameters>
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
