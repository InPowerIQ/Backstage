<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ChgCbrAllocStatus.aspx.vb"
    Inherits="ChgCbrAllocStatus" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmChgCbrAllocStatus" runat="server">
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpChgCbrAllocStatus" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptManager ID="rsmChgCbrAllocStatus" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxManager ID="ramChgCbrAllocStatus" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblChgCbrAllocStatus">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblChgCbrAllocStatus" LoadingPanelID="ralpChgCbrAllocStatus" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbChgCbrAllocStatus" runat="server">
                <script type="text/javascript">
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }

                    function rgChgCbrAllocStatus_OnGridCreated(sender, args) {
                        var browserWinHeight = document.body.clientHeight;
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
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var decideHeight = browserWinHeight * 0.6;
                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                    }

                    function ibSaveChanges_OnClientClick() {
                        var grid = $find("<%= rgChgCbrAllocStatus.ClientID %>");
                        if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            alert("No Changes to save.");
                            return false;
                        }
                        grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());

                        return false;
                    }

                    function ibCancelChanges_OnClientClick() {
                        var grid = $find("<%= rgChgCbrAllocStatus.ClientID %>");
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                            if (res == false)
                                return false;
                        }
                        grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());

                        return false;
                    }

                    function showHideClearFilter_OnClientClick(sender) {
                        var grid = $find("<%= rgChgCbrAllocStatus.ClientID %>");
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                            if (res == false)
                                return false;
                        }
                    }

                    function rcbStatus_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "40" || args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "9") {
                                sender.get_highlightedItem().select();
                            }
                        }
                    }

                    function rgChgCbrAllocStatus_OnBatchEditOpening(sender, args) {
                        if (args.get_columnUniqueName() != "STATUS" && args.get_columnUniqueName() != "MEMO") {
                            args.set_cancel(true);
                        }
                    }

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

                    function rgChgCbrAllocStatus_OnCommand(sender, args) {
                        if (args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "PageSize") {
                            var grid = $find("<%= rgChgCbrAllocStatus.ClientID %>");
                            if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                                if (!confirm("There are unsaved changes. Are you sure you want to continue?"))
                                    args.set_cancel(true);
                            }
                        }
                    }

                    function imgFind_OnClientClick(sender) {
                        ucSearchGroup("", "N");
                        return false;
                    }

                    function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                        document.getElementById('<%= hfGrpID.ClientID %>').value = GrpID;
                        $find("<%= ucGroupForGrid.clientID %>" + "_rcbGroup").set_text(GrpNum);
                        $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                        $find("<%= rbHidden.ClientID %>").click();
                    }

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        var rtbName = $find("<%= rtbGrpName.ClientID %>");
                        rtbName.set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }

                    function rcbGroup_OnClientBlur(sender, args) {
                        if (sender.get_text() == "") {
                            $find("<%= rtbGrpName.ClientID %>").set_value("");
                            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                            sender.clearSelection();
                        }
                    }

                    function PreventBackSpaceTemp(sender, e) {
                        if (sender.readOnly) {
                            var evt = e || window.event;
                            if (evt) {
                                var keyCode = evt.charCode || evt.keyCode;
                                if (keyCode === 8 || keyCode === 13) {
                                    if (evt.preventDefault) {
                                        evt.preventDefault();
                                    } else {
                                        evt.returnValue = false;
                                    }
                                }
                            }
                        }
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblChgCbrAllocStatus" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td style="width: 10px;">
                                    <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" TabIndex="1"
                                        ImageUrl="~/Picture/FindImage.jpg" ToolTip="Search Groups" OnClientClick="return imgFind_OnClientClick(this);" />
                                </td>
                                <td style="width: 70px;">
                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                </td>
                                <td style="width: 160px;">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td style="width: 30px;">
                                    <asp:Label ID="lblSetUpName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                                        onkeydown="PreventBackSpaceTemp(this,event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgChgCbrAllocStatus" runat="server" Width="100%" AutoGenerateColumns="False"
                            AllowPaging="true" AllowSorting="True" AllowFilteringByColumn="false" DataSourceID="sdsChgCbrAllocStatus"
                            PageSize="25" AllowMultiColumnSorting="true" GroupPanelPosition="Top" AllowAutomaticUpdates="true"
                            ResolvedRenderMode="Classic" PagerStyle-AlwaysVisible="true" TabIndex="3">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="6" />
                                <ClientEvents OnGridCreated="rgChgCbrAllocStatus_OnGridCreated" OnBatchEditOpening="rgChgCbrAllocStatus_OnBatchEditOpening"
                                    OnCommand="rgChgCbrAllocStatus_OnCommand" />
                            </ClientSettings>
                            <GroupingSettings CaseSensitive="false" />
                            <MasterTableView DataKeyNames="CBR_RCT_ALL_ID" EditMode="Batch" ClientDataKeyNames="CBR_RCT_ALL_ID"
                                AllowSorting="true" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                <BatchEditingSettings EditType="Row" />
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                    OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                            </td>
                                            <td style="width: 75px">
                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                            </td>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                    OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                            </td>
                                            <td style="width: 70px" align="right">
                                                <asp:LinkButton ID="lnkCBRcptsClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                                </asp:LinkButton>
                                            </td>
                                            <td style="width: 63px" align="right">
                                                <asp:LinkButton ID="lnkCBRcptsShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                                </asp:LinkButton>
                                            </td>
                                            <td style="width: 20px" align="right">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridBoundColumn DataField="CBR_RCT_ALL_ID" FilterControlAltText="Filter CBR_RCT_ALL_ID column"
                                        HeaderText="CBR_RCT_ALL_ID" UniqueName="CBR_RCT_ALL_ID" Display="false" HeaderStyle-Width="0px"
                                        ItemStyle-Width="0px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="PTY_SSN" FilterControlAltText="Filter PTY_SSN column" UniqueName="PTY_SSN" AutoPostBackOnFilter="true" HeaderText="SSN"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataType="System.String">
                                        <HeaderStyle Width="100px" Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="MEMBER_ID" FilterControlAltText="Filter MEMBER_ID column" 
                                        AutoPostBackOnFilter="true" HeaderText="Member ID" UniqueName="MEMBER_ID"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="77%" DataType="System.String">
                                        <HeaderStyle Width="120px" VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                        <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="PTY_LAST_NAME" FilterControlAltText="Filter PTY_LAST_NAME column"
                                        AutoPostBackOnFilter="true" HeaderText="Last Name" UniqueName="PTY_LAST_NAME" CurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataType="System.String">
                                        <HeaderStyle Width="120px" VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                        <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="PTY_FIRST_NAME" FilterControlAltText="Filter PTY_FIRST_NAME  column"
                                        AutoPostBackOnFilter="true" HeaderText="First Name" UniqueName="PTY_FIRST_NAME" CurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataType="System.String">
                                        <HeaderStyle Width="120px" VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                        <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter DOCUMENT_NUM column"
                                        AutoPostBackOnFilter="true" UniqueName="DOCUMENT_NUM" HeaderText="Doc Num" CurrentFilterFunction="StartsWith" FilterControlWidth="70%" DataType="System.String">
                                        <HeaderStyle Width="130px" VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                        <ItemStyle Width="130px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                        HeaderText="Group Number" UniqueName="GRP_NUM" DataType="System.String" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                            Width="100px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="REP_LOC_CODE" FilterControlAltText="Filter REP_LOC_CODE column"
                                        HeaderText="Reporting Location" UniqueName="REP_LOC_CODE" DataType="System.String"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                            Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="BILL_PERIOD" FilterControlAltText="Filter BILL_PERIOD column"
                                        HeaderText="Billed Period" UniqueName="BILL_PERIOD" DataType="System.DateTime"
                                        DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                            Width="100px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="BILL_NUM" FilterControlAltText="Filter BILL_NUM column"
                                        HeaderText="Bill Num" UniqueName="BILL_NUM" DataType="System.Int32" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                            Width="100px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                        AutoPostBackOnFilter="true" HeaderText="Status" UniqueName="STATUS" FilterControlWidth="70%"
                                        SortExpression="STATUS" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbStatus" runat="server" EmptyMessage="Select" Width="85px"
                                                Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="rcbStatus_OnClientKeyPressing"
                                                ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="NEW" Value="NEW" runat="server" />
                                                    <telerik:RadComboBoxItem Text="CREDITED" Value="CREDITED" runat="server" />
                                                    <telerik:RadComboBoxItem Text="CHECK" Value="CHECK" runat="server" />
                                                    <telerik:RadComboBoxItem Text="REFUND" Value="REFUND" runat="server" />
                                                    <telerik:RadComboBoxItem Text="RECONCILED" Value="RECONCILED" runat="server" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblStatus" runat="server" Text='<%# Eval("STATUS") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="DISBURSED_AMT" FilterControlAltText="Filter DISBURSED_AMT column"
                                        HeaderText="Disbursement Amount" UniqueName="DISBURSED_AMT" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="EqualTo" FilterControlWidth="70%" DataFormatString="{0:n}">
                                        <HeaderStyle HorizontalAlign="Center" Wrap="true" VerticalAlign="Top" Font-Bold="true"
                                            Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="ADMIN_FEE" FilterControlAltText="Filter ADMIN_FEE column"
                                        HeaderText="Admin Fee" UniqueName="ADMIN_FEE" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                        FilterControlWidth="70%" DataFormatString="{0:n}">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                            Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                        AutoPostBackOnFilter="true" HeaderText="Memo" UniqueName="MEMO" FilterControlWidth="70%"
                                        SortExpression="MEMO" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" TextMode="MultiLine" Height="25px"
                                                Text='<%# Bind("MEMO") %>' MaxLength="2000" Width="300px">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMemo" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="350px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="GRP_NAME" FilterControlAltText="Filter GRP_NAME column"
                                        HeaderText="Group Name" UniqueName="GRP_NAME" DataType="System.String" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                            Width="300px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>                                    
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:SqlDataSource ID="sdsChgCbrAllocStatus" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT 
                                            crav.cbr_rct_all_id
                                            ,crav.pty_ssn
                                            ,crav.pty_first_name
                                            ,crav.pty_last_name
                                            ,crav.member_id
                                            ,crav.document_num
                                            ,crav.grp_num
                                            ,crav.rep_loc_code
                                            ,crav.bill_period
                                            ,crav.bill_num
                                            ,crav.status
                                            ,NVL(crav.disbursed_amt,0)  disbursed_amt
                                            ,NVL(crav.admin_fee,0)      admin_fee
                                            ,crav.grp_name
                                            ,crav.memo
                                       FROM 
                                            COBRA_RECEIPT_ALLOC_VIEW crav 
                                       WHERE 
                                            crav.grp_id=:P_GRP_ID
                                            AND crav.status='NEW'">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="hfGrpID" DefaultValue="0" Name="P_GRP_ID" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                        <asp:HiddenField ID="hfGrpID" runat="server" Value="0" />
                        <telerik:RadButton ID="rbHidden" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
