<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EodSetup.aspx.vb" Inherits="Admin_EodSetup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmEodSetup" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmEODSetup" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpEODSetup" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampEODSetup" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEodSetup">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgEodSetup" LoadingPanelID="ralpEODSetup" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbEODSetup" runat="server">
            <script language="javascript" type="text/javascript">

                function pageload() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }


                function rgEodSetup_GridCreated(sender, args) {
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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = browserWinHeight;
                    if (compareHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (compareHt - 155) + "px";
                    }
                    if ($find("rgEodSetup").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgEodSetup").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblEodSetup" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgEodSetup" runat="server" DataSourceID="edsEODSETUP" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowAutomaticDeletes="True" AllowFilteringByColumn="False"
                        Width="60%" AllowSorting="True" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="ValEodSetup" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgEodSetup_GridCreated" />
                            <Scrolling AllowScroll="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="JOB_ID" DataSourceID="edsEODSETUP"
                            AllowAutomaticDeletes="True" AllowMultiColumnSorting="True" CommandItemDisplay="Top"
                            EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add EOD Setup" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkFeeType" runat="server" Text="Add EOD Setup" CommandName="InitInsert"
                                                SkinID="NoBold"></asp:LinkButton>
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
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EodSetupEdit">
                                    <HeaderStyle Width="3%" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="3%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="JOB_CODE" FilterControlAltText="Filter JOB_CODE column"
                                    HeaderText="Job" SortExpression="JOB_CODE" UniqueName="JOB_CODE" FilterControlWidth="40%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction=" StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbJob" runat="server" Text='<%# Bind("JOB_CODE") %>' Width="80%"
                                            MaxLength="20" TabIndex="1" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblValJob" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:Label ID="lblEODErrMsg" runat="server" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvJob" runat="server" ControlToValidate="rtbJob"
                                            ForeColor="Red" ValidationGroup="ValEodSetup" ErrorMessage="Please enter Job"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblJob" runat="server" Text='<%# Eval("JOB_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                                    <ItemStyle Wrap="true" VerticalAlign="Top" HorizontalAlign="Left" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Resize="None" MaxLength="60"
                                            TabIndex="2" Text='<%# Bind("DESCRIPTION") %>' Width="70%" Style="text-transform: uppercase"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblValDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            ForeColor="Red" ErrorMessage="Please enter Description" Display="Dynamic" ValidationGroup="ValEodSetup"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="30%" />
                                    <ItemStyle Wrap="true" VerticalAlign="Top" HorizontalAlign="Left" Width="30%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="RUN_SEQUENCE" DataType="System.Int16" HeaderText="Run Seq"
                                    SortExpression="RUN_SEQUENCE" UniqueName="RUN_SEQUENCE" AllowFiltering="false">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rtbSequence" runat="server" MaxLength="3" TabIndex="3"
                                            MinValue="0" NumberFormat-DecimalDigits="0" Text='<%# Bind("RUN_SEQUENCE") %>'
                                            Width="85%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSequence" runat="server" Text='<%# Eval("RUN_SEQUENCE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="4%" />
                                    <ItemStyle Wrap="true" VerticalAlign="Top" HorizontalAlign="Right" Width="4%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="STATUS_FLAG" HeaderText="Status" SortExpression="STATUS_FLAG"
                                    UniqueName="STATUS_FLAG" AllowFiltering="false">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbStatusFlag" runat="server" TabIndex="4" Checked='<%# IIF(Eval("STATUS_FLAG")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbStatusFlag" Checked="true" runat="server" TabIndex="4" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbStatusFlag" runat="server" Checked='<%# IIF(Eval("STATUS_FLAG")="Y","True","False") %>'
                                            Enabled="false" TabIndex="4" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="5%" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="ColumnDeleteJob" ConfirmTextFormatString="Are you sure you want to delete the Job - {0}?"
                                    ConfirmTextFields="JOB_CODE">
                                    <HeaderStyle Width="3%" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="3%" Wrap="true" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                        <EditItemStyle Height="20px"></EditItemStyle>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:EntityDataSource ID="edsEODSETUP" runat="server" ConnectionString="name=AdminScheduleEntities"
                        DefaultContainerName="AdminScheduleEntities" EnableDelete="True" EnableFlattening="False"
                        OrderBy="it.RUN_SEQUENCE,it.JOB_CODE" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="EOD_JOBS">
                        <InsertParameters>
                            <asp:Parameter Name="STATUS_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="STATUS_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
