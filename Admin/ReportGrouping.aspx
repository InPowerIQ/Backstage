<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReportGrouping.aspx.vb"
    Inherits="Admin_ReportGrouping" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .label
        {
            text-transform :uppercase ;
        }
    </style>
</head>
<body>
    <form id="fmReportGrp" runat="server">
    <telerik:RadScriptManager ID="rsmReportGrp" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpRptGrp" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampRptGrp" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblRptGrp">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblRptGrp" LoadingPanelID="ralpRptGrp" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbRptGrp" runat="server">
        <script language="javascript" type="text/javascript">
            var SelectedIndex;
            var AllowRowSelect = "Y";
            var filterval = "Y";
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function rcbTreaties_OnClientSelectedIndexChanged(sender, eventArgs) {
                var lblTempEffdate = eventArgs.get_item().get_element().getElementsByTagName("span")[3].innerHTML;
                document.getElementById(sender.get_element().id.replace("rcbTreaties", "lblTreatiesEffDate")).innerHTML = lblTempEffdate;
                var lblTempTermdate = eventArgs.get_item().get_element().getElementsByTagName("span")[4].innerHTML;
                document.getElementById(sender.get_element().id.replace("rcbTreaties", "lblTreatiesTermDate")).innerHTML = lblTempTermdate;
            }

            function ResizeWindow() {
                browserWinHeight = document.body.clientHeight;
                if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }
            }

            function rgRptGrp_OnGridCreated(sender, args) {
                ResizeWindow();
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.50;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 0 + "px";
                else
                    scrollArea.style.height = (decideHeight*1.13) + "px";
            }

            function rgTreatyRptGrp_GridCreated(sender, args) {
                ResizeWindow();
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.40;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = (decideHeight*1.15) + "px";
            }

            function rgRptGrp_OnCommand(sender, args) {
                if (args.get_commandName() == "Sort") {
                    if (document.getElementById("<%=hfSaveChang.ClientID %>").value == "Treaty") {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                }
            }

            function rgTreatyRptGrp_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("vgTreaties")) {
                        args.set_cancel(true);
                    }
                }
             if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
              if (args.get_commandName() == "Sort") {
                    if (document.getElementById("<%=hfSaveChang.ClientID %>").value == "Treaty") {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                }
            }

            function rgRptGrp_OnRowClick(sender, args) {
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }
            }


            function rgRptGrp_OnRowSelecting(sender, args) {
                if (AllowRowSelect == "Y") {
                    if (document.getElementById("<%=hfSaveChang.ClientID %>").value == "Treaty") {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                        AllowRowSelect = "N";
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                        AllowRowSelect = "Y";
                    }
                }
                if (filterval == "N") {
                    args.set_cancel(true);
                    filterval = "Y";
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                }
            }

            function imgRefresh_OnClientClick(sender) {
                if (document.getElementById("<%=hfSaveChang.ClientID %>").value == "Treaty") {
                    alert("Please save or cancel the changes");
                    return false;
                }
            } 

            function rcbTreaties_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
    <table id="tblRptGrp" runat="server" width="800px">
     <tr>
      <td>
        <table id="tblReportGrouping" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgRptGrp" runat="server" DataSourceID="edsReportGrouping" GroupPanelPosition="Top" AllowSorting="true" AllowFilteringByColumn="false"
                        ResolvedRenderMode="Classic" Width="100%" >
                        <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="true">
                        <ClientEvents OnRowSelecting="rgRptGrp_OnRowSelecting" OnRowClick="rgRptGrp_OnRowClick"  OnCommand ="rgRptGrp_OnCommand"/>
                            <Selecting AllowRowSelect="True"></Selecting>
                            <Scrolling AllowScroll ="true" UseStaticHeaders ="true" />
                            <ClientEvents OnGridCreated ="rgRptGrp_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="REP_GRP_ID ,DESCRIPTION" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                            DataSourceID="edsReportGrouping">
                               <CommandItemTemplate>
                                <table id="tblCmItmTmplt" runat="server" width="100%">
                                    <tr>
                                        <td align="right" style="white-space: nowrap; width: 620px;">
                                            <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter" OnClientClick="return imgRefresh_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkRptShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter" OnClientClick="return imgRefresh_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid"  OnClientClick="return imgRefresh_OnClientClick(this);"/>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column" CurrentFilterFunction="StartsWith"  
                                AutoPostBackOnFilter="true" AndCurrentFilterFunction="StartsWith" FilterControlWidth ="70%"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <br />
                    <telerik:RadGrid ID="rgTreatyRptGrp" runat="server" DataSourceID="edsTreatyRptGrp" AllowSorting="true"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        AllowFilteringByColumn="false" Width="100%">
                        <ValidationSettings ValidationGroup="vgTreaties" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true"  UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgTreatyRptGrp_GridCreated" OnCommand="rgTreatyRptGrp_OnCommand"/>
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="TRY_REP_GRP_ID" DataSourceID="edsTreatyRptGrp" AllowMultiColumnSorting="true"
                            CommandItemDisplay="Top" EditMode="InPlace">
                            <CommandItemSettings RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif" 
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Treaties"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 90px;">
                                            <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid"  OnClientClick="return imgRefresh_OnClientClick(this);"/>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="TryRptEdit" HeaderStyle-Width="30px">
                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="TREATIES.DESCRIPTION" FilterControlAltText="Filter TREATIES.DESCRIPTION column" FilterControlWidth="70%"
                                    HeaderText="Description" SortExpression="TREATIES.DESCRIPTION" UniqueName="TREATIES.DESCRIPTION"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbTreaties" runat="server" DataSourceID="sdsTreaties" DataTextField="DESCRIPTION"
                                            DataValueField="TRY_ID" SelectedValue='<%# Bind("TRY_ID") %>' EmptyMessage="Select"
                                            DropDownWidth="500px" Width="200px" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                            OnClientSelectedIndexChanged="rcbTreaties_OnClientSelectedIndexChanged" TabIndex="1" 
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbTreaties_OnClientKeyPressing">
                                            <HeaderTemplate>
                                                <table width="420px">
                                                    <tr>
                                                        <td align="left" style="width: 220px;">
                                                            <asp:Label ID="lblHdDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 120px;">
                                                            <asp:Label ID="lblHdEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                        </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblHdTermDate" runat="server" Text="Term Date"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table width="420px">
                                                    <tr>
                                                        <td style="width: 220px;">
                                                            <asp:Label ID="lblItDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 120px;" align="left">
                                                           <asp:Label ID="lblItEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE","{0:dd-MMM-yy}") %>' CssClass ="label"></asp:Label>
                                                                    </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblItTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE","{0:dd-MMM-yy}") %>' CssClass="label"></asp:Label>
                                                        </td>
                                                        <td style="width: 0px; display: none">
                                                            <asp:Label ID="lblTempEffdate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>' 
                                                              Style="display: none;"></asp:Label>
                                                         </td>
                                                         <td style="width: 0px;display:none ">
                                                           <asp:Label ID="lblTempTermdate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                                             Style="display:none"></asp:Label>
                                                            </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblTryDesc" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvTryDesc" runat="server" ControlToValidate="rcbTreaties"
                                            ErrorMessage="Please select Description" ForeColor="Red" ValidationGroup="vgTreaties"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTreatiesDesc" runat="server" Text='<%# Eval("TREATIES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                  <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="220px" />
                                  <ItemStyle Width="220px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TREATIES.EFFECTIVE_DATE" DataType="System.DateTime"
                                    FilterControlAltText="Filter TREATIES.EFFECTIVE_DATE column" HeaderText="Eff Date"
                                    SortExpression="TREATIES.EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblTreatiesEffDate" runat="server" SkinID="NoBold" TabIndex="2"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTrtyEffDate" runat="server" Text='<%# Eval("TREATIES.EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold">  </asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px"/>
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TREATIES.TERMINATION_DATE" DataType="System.DateTime"
                                    FilterControlAltText="Filter TREATIES.TERMINATION_DATE column" HeaderText="Term Date"
                                    SortExpression="TREATIES.TERMINATION_DATE" UniqueName="TERMINATION_DATE" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblTreatiesTermDate" runat="server" SkinID="NoBold" TabIndex="3"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTrtyTermDate" runat="server" Text='<%# Eval("TREATIES.TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold">  </asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="True" Width="60px"/>
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px"/>
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="TryRptDelete" ConfirmTextFormatString="Are you sure you want to delete this Treaties- {0}?"
                                    ConfirmTextFields="TREATIES.DESCRIPTION">
                                    <HeaderStyle Width="20px" />
                                    <ItemStyle HorizontalAlign="Center" Width="20px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsReportGrouping" runat="server" DefaultContainerName="AdmGeneralEntities"
                        EnableDelete="false" EnableFlattening="False" EnableInsert="false" EnableUpdate="false"
                        EntitySetName="REPORT_GROUPINGS" OrderBy="it.DESCRIPTION">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsTreatyRptGrp" runat="server" DefaultContainerName="AdmGeneralEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="false"
                        EntitySetName="TREATY_REPORT_GROUPINGS" Include="TREATIES" OrderBy="it.TREATIES.DESCRIPTION">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgRptGrp" DbType="Int32" Name="REP_GRP_ID" PropertyName="SelectedValue" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                    <asp:SqlDataSource ID="sdsTreaties" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	                                 try.try_id
	                                , try.description
	                                , try.effective_date    effective_date
	                                , try.termination_date  termination_date
                                FROM
	                                treaties try
                                WHERE
	                                try.try_id NOT IN (SELECT trg.try_id FROM treaty_report_groupings trg)
                                    AND try.description LIKE '%' || SUBSTR(:P_DESCRIPTION, 1, 3) || '%'">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="rgRptGrp" Name="P_DESCRIPTION" DbType="String" PropertyName="SelectedValues['DESCRIPTION']" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfSaveChang" runat="server" />
       </td>
       </tr>
      </table>
    </div>
   </form>
</body>
</html>
