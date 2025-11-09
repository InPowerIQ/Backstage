<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewFundAllocationTrns.aspx.vb"
    Inherits="Account_ViewFundAllocationTrns" %>

<%@ Register Src="~/Tools/ucBillHdrsView.ascx" TagName="ucBillHdrsView" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="fmViewFundAllocationTrns" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmViewFundAllocationTrns" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpViewFundAlloc" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramViewFundAlloc" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblViewFundAlloc">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblViewFundAlloc" LoadingPanelID="ralpViewFundAlloc" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbReceipts" runat="server">
            <script type="text/javascript">
                var rbReport = "";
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

                function onRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                        args.set_enableAjax(false);
                    }
                }

                function BillHdrsViewReturn(bil_hdr_id) {
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = bil_hdr_id;
                    $find("<%= rbHiddenButton.ClientID %>").click();
                }

                function rgBillDetails_OnGridCreated(sender, args) {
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
                    var decideHeight = (browserWinHeight - 200) / 2;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";

                    if (sender.get_id().indexOf("rgBillDetails") != -1) {
                        if ($find("<%= rgBillDetails.ClientID %>").get_masterTableView() != null) {
                            if ($find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                                $find("<%= rgBillDetails.ClientID %>").GridDataDiv.scrollTop = $find("<%= rgBillDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                            }
                        }
                    }
                }

                function rbReport_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBillHdrId.ClientID %>").value == 0) {
                        alert("Please select a Bill");
                        return false;
                    }
                    $find("<%= ralpViewFundAlloc.ClientID %>").show("<%= tblViewFundAlloc.ClientID %>");
                    var p_bil_hdr_id = document.getElementById("<%= hfBillHdrId.ClientID %>").value;
                    var param = "+p_bil_hdr_id= " + p_bil_hdr_id;
                    wsBackStage.GetReportFileName("bill_fund_allocations", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                }

                function GetReportFileNameSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        $find("<%= ralpViewFundAlloc.ClientID %>").hide("<%= tblViewFundAlloc.ClientID %>");
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find("<%= ralpViewFundAlloc.ClientID %>").hide("<%= tblViewFundAlloc.ClientID %>");
                        alert(retVal[0]);
                    }
                }

                function GetReportFileNameFailure(result) {
                    $find("<%= ralpViewFundAlloc.ClientID %>").hide("<%= tblViewFundAlloc.ClientID %>");
                    alert(result.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblViewFundAlloc" runat="server">
            <tr>
                <td style="width: 930px;">
                    <UC:ucBillHdrsView ID="ucBillHdrsView" runat="server" />
                    <asp:HiddenField ID="hfBillHdrId" runat="server" Value="0" />
                    <telerik:RadButton ID="rbHiddenButton" runat="server" AutoPostBack="true" Style="display: none;">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgBillDetails" runat="server" Width="640px" AutoGenerateColumns="False"
                        AllowSorting="true" DataSourceID="sdsBillDetails" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowFilteringByColumn="false">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgBillDetails_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView DataKeyNames="BIL_DTL_ID" TableLayout="Fixed" DataSourceID="sdsBillDetails"
                            AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblBillDetail" Text="Bill Detail" SkinID="NoBold" runat="server"></asp:Label>
                                        </td>
                                        <td style="width: 70px" align="right">
                                            <asp:LinkButton ID="lbClearFilterBilDet" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                        </td>
                                        <td style="width: 63px" align="right">
                                            <asp:LinkButton ID="lbBilDetFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px" align="right">
                                            <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="PLN_NUM" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Plan Num" UniqueName="PLN_NUM" FilterControlWidth="60px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="FEE_CODE" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Fee Type" UniqueName="FEE_CODE" FilterControlWidth="60px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="NAME" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Name" UniqueName="NAME" FilterControlWidth="100px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="140px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="FIRST_NAME" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="First Name" UniqueName="FIRST_NAME" FilterControlWidth="100px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="140px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="BIL_AMT" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Bill Amt" UniqueName="BIL_AMT" DataFormatString="{0:N}"
                                    FilterControlWidth="80px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsBillDetails" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand=" SELECT
                                                              p.pln_num                                                            
                                                             ,ft.fee_code
                                                             ,pa.name
                                                             ,pa.first_name
                                                             ,bd.bil_amt
                                                             ,bd.bil_dtl_id
                                                        FROM
                                                            bill_details bd
                                                            JOIN fee_types ft ON(ft.fee_typ_id=bd.fee_typ_id)
                                                            JOIN plans p ON(p.pln_id=bd.pln_id)
                                                            JOIN plan_participant_coverages ppc ON(ppc.prt_cvg_id=bd.prt_cvg_id)
                                                            JOIN plan_participants pp ON(pp.pln_prt_id=ppc.pln_prt_id)
                                                            JOIN parties pa ON(pa.pty_id=pp.pty_id)                                                           
                                                        WHERE
                                                            bd.bil_hdr_id=:P_BIL_HDR_ID    
                                                            AND bd.bil_receivable_flag='Y'      
                                                        ORDER BY
                                                            ft.fee_code                                                  
                                                            ">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="hfBillHdrId" Name="P_BIL_HDR_ID" DefaultValue="0"
                                PropertyName="Value" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgFndAllocTrns" runat="server" Width="470px" AutoGenerateColumns="False"
                        DataSourceID="sdsFndAllocTrns" AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgBillDetails_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView DataKeyNames="FND_TRN_ID" TableLayout="Fixed" DataSourceID="sdsFndAllocTrns"
                            AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblFundAlloc" Text="Fund Allocation" SkinID="NoBold" runat="server"></asp:Label>
                                        </td>
                                        <td style="width: 70px" align="right">
                                            <asp:LinkButton ID="lbClearFilterFundAlloc" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                        </td>
                                        <td style="width: 63px" align="right">
                                            <asp:LinkButton ID="lbFundAllocFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px" align="right">
                                            <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="PTY_NUM" FilterControlAltText="Filter column column"
                                    HeaderText="Party Num" UniqueName="PTY_NUM" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="GL_ACCOUNT" FilterControlAltText="Filter column column"
                                    HeaderText="Gl Account" UniqueName="GL_ACCOUNT" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="FND_TRN_AMT_FRMT" FilterControlAltText="Filter column column"
                                    HeaderText="Amount" UniqueName="FND_TRN_AMT" AutoPostBackOnFilter="true" SortExpression="FND_TRN_AMT"
                                    DataType="System.Decimal">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PERCENTAGE_FRMT" FilterControlAltText="Filter column column"
                                    FilterControlWidth="70px" HeaderText="Percentage" UniqueName="PERCENTAGE" SortExpression="PERCENTAGE"
                                    DataType="System.Decimal" AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsFndAllocTrns" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand=" SELECT
                                                              p.pty_num                                                            
                                                             ,ia.gl_account
                                                             ,TO_CHAR(fat.fnd_trn_amt,'999G999G990D99') fnd_trn_amt_frmt
                                                             ,fat.fnd_trn_amt
                                                             ,TO_CHAR(fat.percentage,'990D99') percentage_frmt
                                                             ,fat.percentage
                                                             ,fat.fnd_trn_id                                                         
                                                        FROM
                                                            fund_allocation_trns fat
                                                            JOIN interface_accounts ia ON(ia.int_acc_id=fat.int_acc_id)
                                                            JOIN bill_details bd ON(bd.bil_dtl_id=fat.bil_dtl_id)
                                                            JOIN parties p ON(p.pty_id=fat.pty_id)                                                                                                                 
                                                        WHERE
                                                            bd.bil_dtl_id=:P_BIL_DET_ID    
                                                        ORDER BY
                                                            pty_pkg.get_pty_num(p.pty_id)                                                       
                                                            ">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="rgBillDetails" Name="P_BIL_DET_ID" DefaultValue="0"
                                PropertyName="SelectedValue" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>           
        </table>
    </div>
    </form>
</body>
</html>
