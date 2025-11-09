<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MonthlyReconciliationTaxSummaryMRTS.aspx.vb"
    Inherits="Payroll_MonthlyReconciliationTaxSummaryMRTS" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/Payroll/ucExportBatch.ascx" TagName="ucExportBatch" TagPrefix="uc" %>
<%@ Register Src="~/Tools/Payroll/ucFindExportBatch.ascx" TagName="ucFindExportBatch"
    TagPrefix="uc" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmMonthlyReconciliationTaxSummaryMRTS" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmMonthlyReconciliationTaxSummaryMRTS" runat="server"
            EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpMonthlyReconciliationTaxSummaryMRTS" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramMonthlyReconciliationTaxSummaryMRTS" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblMonthlyTaxSummary">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblMonthlyTaxSummary" LoadingPanelID="ralpMonthlyReconciliationTaxSummaryMRTS" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbMonthlyReconciliationTaxSummaryMRTS" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function imgExportBatch_OnClientClick(sender) {
                    ucFindExportBatch();
                    return false;
                }

                function rgClients_OnGridCreated(sender, args) {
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

                    var decideHt = browserWinHeight - 400;
                    var scrollarea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (decideHt > dataHeight) {
                        scrollarea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollarea.style.height = decideHt + "px";
                    }
                    window.onresize = function () {
                        rgClients_OnGridCreated($find("<%= rgClients.ClientID %>"), '');
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rcbReportMonth_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rbExportMRTSFile_OnClientClicking(sender, args) {
                    if ($telerik.findElement(document, "hfMtExpBchID").value == "") {
                        if ($telerik.findControl(document, "rtbBatchName").get_value() == "") {
                            alert("Please Enter Batch Name !!");
                            args.set_cancel(true);
                        }
                        else if ($telerik.findControl(document, "rdpBatchDate").get_selectedDate() == null) {
                            alert("Please Enter Batch Date !!");
                            args.set_cancel(true);
                        }
                        else if ($telerik.findControl(document, "rtbFileNameWoExt").get_value() == "") {
                            alert("Please Enter File Name !!");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rntbReportYear.ClientID %>").get_value() == "") {
                            alert("Please Enter Reporting Year !!");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rcbReportMonth.ClientID %>").get_value() == "") {
                            alert("Please Select Reporting Quarter !!");
                            args.set_cancel(true);
                        }
                        else {
                            alert("Please save the Batch before Export");
                            args.set_cancel(true);
                        }
                    }
                }

                function rbGetClientList_OnClientClicking(sender, args) {
                    if ($find("<%= rntbReportYear.ClientID %>").get_value() == "") {
                        alert("Please Enter Reporting Year !!");
                        args.set_cancel(true);
                    }
                }

                // Added by shabitha s to implement ajax loading panal //

                function rbExportMRTSFile_OnClientClicked(sender, args) {
                    $find("<%= ralpMonthlyReconciliationTaxSummaryMRTS.ClientID %>").show("<%= tblMonthlyTaxSummary.ClientID %>");
                    var rgClients = $find("<%= rgClients.ClientID %>").get_masterTableView();
                    var grp_id = ""
                    var PayMonth = $find("<%= rcbReportMonth.ClientID %>").get_value();
                    var PayYear = $find("<%= rntbReportYear.ClientID %>").get_value();

                    for (var index = 0; index < rgClients.get_selectedItems().length; index++) {
                        var row = rgClients.get_selectedItems()[index];
                        if (grp_id == "") {
                            grp_id = rgClients.get_selectedItems()[index].getDataKeyValue("GRP_ID");
                        }
                        else {
                            grp_id = grp_id + "," + rgClients.get_selectedItems()[index].getDataKeyValue("GRP_ID");
                        }
                    }

                    PageMethods.GetExportMRTSFile(document.getElementById("<%= ucExportBatch.ClientID %>" + "_hfMtExpBchID").value, document.getElementById("<%= ucExportBatch.ClientID %>" + "_hfFILENAME_WO_EXT").value, grp_id, PayMonth, PayYear, GetExportMRTSFileSuccess, GetExportMRTSFileFailure)
                    $find("<%= rbExportMRTSFile.ClientID %>").set_visible(true);
                    $find("<%= rbExportMRTSFile.ClientID %>").set_enabled(true);
                    if ($find("<%= rbMRTSViewFile.ClientID %>") != null)
                        $find("<%= rbMRTSViewFile.ClientID %>").set_visible(false);
                }

                function GetExportMRTSFileSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        if (retVal.split("|")[1] != "") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                    }
                    else {
                        alert(retVal.split("|")[1]);
                    }
                    $find("<%= ralpMonthlyReconciliationTaxSummaryMRTS.ClientID %>").hide("<%= tblMonthlyTaxSummary.ClientID %>");
                }

                function GetExportMRTSFileFailure(retval) {
                    $find("<%= ralpMonthlyReconciliationTaxSummaryMRTS.ClientID %>").hide("<%= tblMonthlyTaxSummary.ClientID %>");
                    alert(retval.get_message());
                }

                function rbMRTSViewFile_OnClientClicked(sender, args) {
                    $find("<%= ralpMonthlyReconciliationTaxSummaryMRTS.ClientID %>").show("<%= tblMonthlyTaxSummary.ClientID %>");
                    PageMethods.GetViewMRTSFIle(document.getElementById("<%= ucExportBatch.ClientID %>" + "_hfMtExpBchID").value, GetViewMRTSFIleSuccess, GetViewMRTSFIleFailure);
                }


                function GetViewMRTSFIleSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpMonthlyReconciliationTaxSummaryMRTS.ClientID %>").hide("<%= tblMonthlyTaxSummary.ClientID %>");
                }

                function GetViewMRTSFIleFailure(retval) {
                    $find("<%= ralpMonthlyReconciliationTaxSummaryMRTS.ClientID %>").hide("<%= tblMonthlyTaxSummary.ClientID %>");
                    alert(retval.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblMonthlyTaxSummary" runat="server">
            <tr>
                <td>
                    <table runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <uc:ucFindExportBatch ID="ucFindExportBatch" runat="server" />
                            </td>
                            <td valign="top" width="10px">
                                <asp:ImageButton ID="imgExportBatch" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    Width="18px" Height="18px" ToolTip="Find" OnClientClick=" return imgExportBatch_OnClientClick(this);" />
                            </td>
                            <td width="100%">
                                <uc:ucExportBatch ID="ucExportBatch" runat="server"></uc:ucExportBatch>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblReportYear" runat="server" Text="Report Year"></asp:Label>
                            </td>
                            <td valign="top" style="width: 150px">
                                <telerik:RadNumericTextBox ID="rntbReportYear" runat="server" NumberFormat-DecimalDigits="0"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="70px" NumberFormat-GroupSeparator=""
                                    TabIndex="7" Style="text-align: left;">
                                </telerik:RadNumericTextBox>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblReportMonth" runat="server" Text="Report Month"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbReportMonth" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                    AllowCustomText="false" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                    OnClientKeyPressing="rcbReportMonth_OnClientKeyPressing" TabIndex="8">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="January" Value="1" />
                                        <telerik:RadComboBoxItem runat="server" Text="February" Value="2" />
                                        <telerik:RadComboBoxItem runat="server" Text="March" Value="3" />
                                        <telerik:RadComboBoxItem runat="server" Text="April" Value="4" />
                                        <telerik:RadComboBoxItem runat="server" Text="May" Value="5" />
                                        <telerik:RadComboBoxItem runat="server" Text="June" Value="6" />
                                        <telerik:RadComboBoxItem runat="server" Text="July" Value="7" />
                                        <telerik:RadComboBoxItem runat="server" Text="August" Value="8" />
                                        <telerik:RadComboBoxItem runat="server" Text="September" Value="9" />
                                        <telerik:RadComboBoxItem runat="server" Text="October" Value="10" />
                                        <telerik:RadComboBoxItem runat="server" Text="November" Value="11" />
                                        <telerik:RadComboBoxItem runat="server" Text="December" Value="12" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td width="20px">
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbGetClientList" ToolTip="Enter Value for Get Client List"
                                    runat="server" Text="Get Client List" OnClientClicking="rbGetClientList_OnClientClicking"
                                    TabIndex="9">
                                </telerik:RadButton>
                            </td>
                            <td width="20px">
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbGetAllClientList" ToolTip="Enter Value for Get All Client List"
                                    runat="server" Text="Get All Client List" OnClientClicking="rbGetClientList_OnClientClicking"
                                    TabIndex="10">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgClients" runat="server" GroupPanelPosition="Top" Width="78%"
                                                AllowFilteringByColumn="false" ResolvedRenderMode="Classic" AllowMultiRowSelection="True">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgClients_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLIENT_PAY_INFO_ID, GRP_ID"
                                                    ClientDataKeyNames="GRP_ID" CommandItemDisplay="Top">
                                                    <CommandItemSettings RefreshText="" ShowRefreshButton="false" />
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdClients" runat="server" width="100%">
                                                            <tr>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:Label ID="lblTxns" runat="server" Text="Clients" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn HeaderText="Sel?" HeaderStyle-Width="35px" ItemStyle-Width="35px"
                                                            HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false" HeaderStyle-HorizontalAlign="Center"
                                                            HeaderStyle-VerticalAlign="Top" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                            UniqueName="SelectColumn">
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridTemplateColumn DataField="LEGAL_NAME" FilterControlAltText="Filter LEGAL_NAME column"
                                                            HeaderText="Legal Name" SortExpression="LEGAL_NAME" UniqueName="LEGAL_NAME">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblLEGAL_NAME" runat="server" Text='<%# Eval("LEGAL_NAME") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="460px" />
                                                            <ItemStyle Width="460px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="GROUPS.GRP_NUM" FilterControlAltText="Filter GROUPS.GRP_NUM column"
                                                            HeaderText="Group" SortExpression="GROUPS.GRP_NUM" UniqueName="GROUPS.GRP_NUM">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblGroup" runat="server" Text='<%# Eval("GROUPS.GRP_NUM") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsClientPayrollInfo" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                                                EnableFlattening="False" EntitySetName="CLIENT_PAYROLL_INFO" Include="GROUPS"
                                                OrderBy="it.LEGAL_NAME">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td align="right" width="605px">
                                            <telerik:RadButton ID="rbExportMRTSFile" runat="server" OnClientClicking="rbExportMRTSFile_OnClientClicking"
                                                Text="Export MRTS File" Visible="true" AutoPostBack="false" OnClientClicked="rbExportMRTSFile_OnClientClicked">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbMRTSViewFile" runat="server" Text="View File" Visible="true" AutoPostBack="false"
                                              OnClientClicked="rbMRTSViewFile_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                        <td>
                                            <asp:HiddenField ID="hfGetClientList" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <asp:HiddenField ID="hfParam" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
