<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollTaxSummary.aspx.vb"
    Inherits="Payroll_payroll_tax_summerry" %>

<%@ Register Src="~/Tools/payroll/ucExportBatch.ascx" TagName="ucExportBatch" TagPrefix="UC" %>
<%@ Register Src="~/Tools/payroll/ucFindExportBatch.ascx" TagName="ucFindExportBatch"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPayrollTaxSummary" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPayrollTaxSummary" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPayrollTaxSummary" runat="server">          
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPayTaxSummary">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPayTaxSummary" LoadingPanelID="ralpPayrollTaxSummary" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPayrollTaxSummary" runat="server">
            <script type="text/javascript" language="javascript">
                var selectedItemsCount = 0;
                var browserWinHeight;
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function pageLoad() {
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
                    browserWinHeight = (browserWinHeight - 260);
                    // To set the default value for Selected Item Count 
                    selectedItemsCount = 0;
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

                function imgFind_OnClick(sender, args) {
                    ucFindExportBatch();
                    return false;
                }             

                function rgpayrolls_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgPayrolls.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.9;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPayrolls.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                    }

                }

                window.onresize = function () {
                    rgpayrolls_OnGridCreated($find("<%= rgPayrolls.ClientID %>"), '');
                }

                function rbExport_OnClientClicking(sender, args) {
                    if ($telerik.findElement(document, "hfMtExpBchID").value == "") {
                        if ($telerik.findControl(document, "rtbBatchName").get_value() == "") {
                            alert("Please Enter Batch Name");
                            args.set_cancel(true);
                        }
                        else if ($telerik.findControl(document, "rdpBatchDate").get_selectedDate() == null) {
                            alert("Please Enter Batch Date");
                            args.set_cancel(true);
                        }
                        else if ($telerik.findControl(document, "rtbFileNameWoExt").get_value() == "") {
                            alert("Please Enter File Name");
                            args.set_cancel(true);
                        }
                        else {
                            alert("Please save the Batch before Export");
                            args.set_cancel(true);
                        }
                    }
                }             

                // Modified By Vignesh Babu.S.S on 04-10-2017 -- Begin
                function rbExport_OnClientClicked(sender, args) {
                    $find("<%= ralpPayrollTaxSummary.ClientID %>").show("<%= tblPayTaxSummary.ClientID %>");
                    var rgPayrolls = $find("<%= rgPayrolls.ClientID %>").get_masterTableView();
                    var PayHdrId = "";                   
                    for (var index = 0; index < rgPayrolls.get_dataItems().length; index++) {
                        var row = rgPayrolls.get_dataItems()[index];
                        if (document.getElementById(row.findElement("cbSelect").id).checked == true) {
                            if (PayHdrId == "") {
                                PayHdrId = document.getElementById(row.findElement("lbPayHdrid").id).innerHTML;
                            }
                            else {
                                PayHdrId = PayHdrId + "," + document.getElementById(row.findElement("lbPayHdrid").id).innerHTML;
                            }
                        }
                    }
                    PageMethods.GetExportFileReport(PayHdrId,document.getElementById("<%= ucExportBatch.ClientID %>" + "_hfMtExpBchID").value,GetExportFileReportSuccess, GetPTSFileReportFailure);
                    rgpayrolls_OnGridCreated($find("<%= rgPayrolls.ClientID %>"), '');
                    $find("<%= rbExport.ClientID %>").set_visible(true);
                    $find("<%= rbExport.ClientID %>").set_enabled(true);                   
                }

                function rbPtsFile_OnClientClicked(sender, args) {
                    $find("<%= ralpPayrollTaxSummary.ClientID %>").show("<%= tblPayTaxSummary.ClientID %>");
                    PageMethods.GetPTSFileReport(document.getElementById("<%= hfMtExpBchID.ClientID %>").value, GetPTSFileReportSuccess, GetPTSFileReportFailure);
                }

                function GetPTSFileReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {                       
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);                        
                    }
                    $find("<%= ralpPayrollTaxSummary.ClientID %>").hide("<%= tblPayTaxSummary.ClientID %>");
                }

                  function GetExportFileReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfMtExpBchID.ClientID %>").value = "";
                        if(retval.split("|")[1] != ""){
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                    }
                    else {
                        alert(retval.split("|")[1]);                      
                    }
                    $find("<%= ralpPayrollTaxSummary.ClientID %>").hide("<%= tblPayTaxSummary.ClientID %>");
                }

                function GetPTSFileReportFailure(retval) {
                    $find("<%= ralpPayrollTaxSummary.ClientID %>").hide("<%= tblPayTaxSummary.ClientID %>");
                    alert(retval.get_message());
                }
                // Modified By Vignesh Babu.S.S on 04-10-2017 -- End


                // Added By Vignesh Babu.S.S on 10-27-2016 To Display the Selected Checkbox Count and Highlight the selected Items
                function cbSelect_onclick(sender, Index) {
                    var rgPayroll = $find("<%= rgPayrolls.ClientID%>");
                    if (sender.checked) {
                        rgPayroll.get_masterTableView().get_dataItems()[Index].set_selected(true);
                        if (selectedItemsCount == 0)
                            selectedItemsCount = 1;
                        else
                            selectedItemsCount = selectedItemsCount + 1;

                        document.getElementById("<%= lblSeltItemCntValue.ClientID %>").innerHTML = selectedItemsCount;
                        document.getElementById("<%= lblSeltItemCntValue.ClientID%>").style.backgroundColor = "#FFFF00";
                    }
                    else {
                        rgPayroll.get_masterTableView().get_dataItems()[Index].set_selected(false);
                        if (selectedItemsCount == 0)
                            selectedItemsCount = 0;
                        else
                            selectedItemsCount = selectedItemsCount - 1;

                        document.getElementById("<%= lblSeltItemCntValue.ClientID %>").innerHTML = selectedItemsCount;
                        document.getElementById("<%= lblSeltItemCntValue.ClientID%>").style.backgroundColor = "#FFFF00";
                        if (selectedItemsCount == 0)
                            document.getElementById("<%= lblSeltItemCntValue.ClientID%>").style.backgroundColor = "";
                    }
                }

                // Added By Vignesh Babu.S.S on 10-27-2016 To Display the Selected Checkbox Count and Highlight the selected Items
                function cbSelectAll_onclick(sender) {
                    selectedItemsCount = 0;
                    var rgPayrolls = $find("<%= rgPayrolls.ClientID %>").get_masterTableView();
                    var toalItemsCount = rgPayrolls.get_dataItems().length;
                    for (var index = 0; index < toalItemsCount; index++) {
                        var row = rgPayrolls.get_dataItems()[index];
                        if (sender.checked == true) {
                            document.getElementById(row.findElement("cbSelect").id).checked = true;
                            rgPayrolls.get_dataItems()[index].set_selected(true);
                            if (selectedItemsCount == 0)
                                selectedItemsCount = 1;
                            else
                                selectedItemsCount = selectedItemsCount + 1;

                            document.getElementById("<%= lblSeltItemCntValue.ClientID %>").innerHTML = selectedItemsCount;
                            document.getElementById("<%= lblSeltItemCntValue.ClientID%>").style.backgroundColor = "#FFFF00";
                        }
                        else {
                            document.getElementById(row.findElement("cbSelect").id).checked = false;
                            rgPayrolls.get_dataItems()[index].set_selected(false);
                            if (selectedItemsCount == 0)
                                selectedItemsCount = 0;
                            else
                                selectedItemsCount = selectedItemsCount - 1;

                            document.getElementById("<%= lblSeltItemCntValue.ClientID %>").innerHTML = selectedItemsCount;
                            document.getElementById("<%= lblSeltItemCntValue.ClientID%>").style.backgroundColor = "#FFFF00";
                            if (selectedItemsCount == 0)
                                document.getElementById("<%= lblSeltItemCntValue.ClientID%>").style.backgroundColor = "";
                        }
                    }
                }
                           
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPayTaxSummary" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td valign="top" width="10px">
                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Batches" OnClientClick="return imgFind_OnClick(this);" />
                            </td>
                            <td width="100%">
                                <UC:ucExportBatch ID="ucExportBatch" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:CheckBox ID="cbConversionPayroll" runat="server" />
                            </td>
                            <td style="width: 220px">
                                <asp:Label ID="lblPayroll" runat="server" Text="Show Manual/Conversion Payroll?"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbClientList" runat="server" Text="Get Client List" ToolTip="Enter Value for Get Client List"
                                    AutoPostBack="true">
                                </telerik:RadButton>
                            </td>
                            <td style="width: 5px">
                            </td>
                            <td>
                                <asp:Label ID="lblSeltItemCnt" runat="server" Text="Selected Items Count:"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblSeltItemCntValue" runat="server"></asp:Label>
                            </td>
                        </tr>
                    </table>
                    <table id="tblPayrolls" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgPayrolls" runat="server" Width="100%" DataSourceID="sdsPayrollHdrs"
                                    AutoGenerateColumns="false" AllowMultiRowSelection="true">
                                    <ClientSettings AllowKeyboardNavigation="true">
                                        <ClientEvents OnGridCreated="rgpayrolls_OnGridCreated" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                                        <Selecting AllowRowSelect="True" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" Width="100%" CommandItemDisplay="Top"
                                        DataSourceID="sdsPayrollHdrs" DataKeyNames="PAY_HDR_ID" EditMode="InPlace" AllowMultiColumnSorting="true">
                                        <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" ShowRefreshButton="false" />
                                        <CommandItemTemplate>
                                            <table id="tblCmdItemTemplate" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 3px">
                                                    </td>
                                                    <td>
                                                        <asp:CheckBox ID="cbSelectAll" runat="server" Text=" Select All" Checked="false"
                                                            onclick="return cbSelectAll_onclick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn DataField="SELECT_ALL" HeaderText="" UniqueName="SELECT_ALL">
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbSelect" runat="server" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbSelect" runat="server" Checked="false" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Width="40px" VerticalAlign="Top" Font-Bold="true"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" Width="40px" VerticalAlign="Top" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="LEGAL_NAME" FilterControlAltText="Filter LEGAL_NAME "
                                                HeaderText="Client" SortExpression="LEGAL_NAME" UniqueName="LEGAL_NAME">
                                                <ItemTemplate>
                                                    <asp:Label ID="lbClientPayrollInfoLegalName" runat="server" Text='<%# Eval("LEGAL_NAME") %>'
                                                        SkinID="NoBold"> 
                                                    </asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="center" VerticalAlign="Top" Width="350px"
                                                    Wrap="false" />
                                                <ItemStyle Font-Bold="true" HorizontalAlign="Left" VerticalAlign="Top" Width="350px"
                                                    Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PAYROLL_TYPE" FilterControlAltText="Filter PAYROLL_TYPE column"
                                                HeaderText="Payroll Type" SortExpression="PAYROLL_TYPE" UniqueName="PAYROLL_TYPE">
                                                <ItemTemplate>
                                                    <asp:Label ID="lbPayrollType" runat="server" Text='<%# Eval("PAYROLL_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                    Wrap="true" />
                                                <ItemStyle Font-Bold="true" HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PAY_HDR_ID" DataType="System.Int32" FilterControlAltText="Filter PAY_HDR_ID column"
                                                HeaderText="Pay Hdr Id" SortExpression="PAY_HDR_ID" UniqueName="PAY_HDR_ID">
                                                <ItemTemplate>
                                                    <asp:Label ID="lbPayHdrid" runat="server" Text='<%# Eval("PAY_HDR_ID") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                    Wrap="true" />
                                                <ItemStyle Font-Bold="true" HorizontalAlign="Right" VerticalAlign="Top" Width="130px"
                                                    Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                                <ItemTemplate>
                                                    <asp:Label ID="lbDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="center" VerticalAlign="Top" Width="350px"
                                                    Wrap="true" />
                                                <ItemStyle Font-Bold="true" HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PAYROLL_DATE" DataType="System.DateTime" FilterControlAltText="Filter PAYROLL_DATE column"
                                                HeaderText="Payroll Date" SortExpression="PAYROLL_DATE" UniqueName="PAYROLL_DATE">
                                                <ItemTemplate>
                                                    <asp:Label ID="lbPayrollDate" runat="server" Text='<%# Eval("PAYROLL_DATE","{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                    Wrap="true" />
                                                <ItemStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PAY_START_DATE" DataType="System.DateTime"
                                                FilterControlAltText="Filter PAY_START_DATE column" HeaderText="Pay Start Date"
                                                SortExpression="PAY_START_DATE" UniqueName="PAY_START_DATE">
                                                <ItemTemplate>
                                                    <asp:Label ID="lbPayStartDate" runat="server" Text='<%# Eval("PAY_START_DATE","{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="true"
                                                    Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PAY_END_DATE" DataType="System.DateTime" FilterControlAltText="Filter PAY_END_DATE column"
                                                HeaderText="Pay End Date" SortExpression="PAY_END_DATE" UniqueName="PAY_END_DATE">
                                                <ItemTemplate>
                                                    <asp:Label ID="lbPayEndDate" runat="server" Text='<%# Bind("PAY_END_DATE","{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                    Wrap="true" />
                                                <ItemStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DRAFT_DATE" DataType="System.DateTime" FilterControlAltText="Filter DRAFT_DATE column"
                                                HeaderText="Draft Date" SortExpression="DRAFT_DATE" UniqueName="DRAFT_DATE">
                                                <ItemTemplate>
                                                    <asp:Label ID="lbDraftDate" runat="server" Text='<%# Eval("DRAFT_DATE","{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                    Wrap="true" />
                                                <ItemStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PAY_HDR_STATUS" FilterControlAltText="Filter PAY_HDR_STATUS column"
                                                HeaderText="Pay Hdr Status" SortExpression="PAY_HDR_STATUS" UniqueName="PAY_HDR_STATUS"
                                                CurrentFilterFunction="StartsWith">
                                                <ItemTemplate>
                                                    <asp:Label ID="lbPAY_HDR_STATUS" runat="server" Text='<%# Eval("PAY_HDR_STATUS") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                    Wrap="true" />
                                                <ItemStyle Font-Bold="true" HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsPayrollHdrs" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand=""></asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                    <table id="tblPTS" runat="server">
                        <tr>
                            <td>
                                <UC:ucFindExportBatch ID="ucFindExportBatch" runat="server" />
                            </td>
                            <td align="right" width="100%">
                                <telerik:RadButton ID="rbExport" runat="server" Text="Export" Visible="true" OnClientClicked="rbExport_OnClientClicked" AutoPostBack="false"
                                    OnClientClicking="rbExport_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                            <td align="right" width="100%">
                                <telerik:RadButton ID="rbPtsFile" runat="server" Text="PTS File" Visible="true" OnClientClicked="rbPtsFile_OnClientClicked"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <asp:HiddenField ID="hfMtExpBchID" runat="server" />                 
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
