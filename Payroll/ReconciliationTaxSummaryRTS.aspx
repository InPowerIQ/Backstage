<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReconciliationTaxSummaryRTS.aspx.vb"
    Inherits="Payroll_ReconciliationTaxSummary" %>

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
    <form id="frmReconciliationTaxSummaryRTS" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmReconciliationTaxSummaryRTS" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReconciliationTaxSummaryRTS" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramReconciliationTaxSummaryRTS" runat="server">           
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblRecTaxSummary">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblRecTaxSummary" LoadingPanelID="ralpReconciliationTaxSummaryRTS" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbReconciliationTaxSummaryRTS" runat="server">
            <script type="text/javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function rgMasterTaxRTSfile_OnGridCreated(sender, args) {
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
                    var decideHt = browserWinHeight - 370;
                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("<%= rgMasterTaxRTSfile.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgMasterTaxRTSfile.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }

                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charCode || evt.keyCode;
                            if (keyCode === 8) {
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }

                function rcbReportQuarter_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rbExportRTSFile_OnClientClicking(sender, args) {
                    var rgMasterTax = $find("<%= rgMasterTaxRTSfile.ClientID %>").get_masterTableView();
                    var toalItemsCount = rgMasterTax.get_dataItems().length;
                    var CheckBoxChecked = 0;

                    for (var index = 0; index < toalItemsCount; index++) {
                        var row = rgMasterTax.get_dataItems()[index];
                        if (document.getElementById(row.findElement("cbSelect").id).checked == true) {
                            CheckBoxChecked = CheckBoxChecked + 1;
                        }
                    }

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
                        else {
                            alert("Please save the Batch before Export");
                            args.set_cancel(true);
                        }
                    }
                    // Added by Vignesh Babu.S.S on 11-09-2016
                    else if (CheckBoxChecked == 0) {
                        alert("Please select atleast one Group");
                        args.set_cancel(true);
                    }
                }

                // Added By Vignesh Babu.S.S on 11-08-2016 To Display the Selected Checkbox and Highlight the selected Items
                function cbSelectAll_onclick(sender) {

                    var rgMasterTax = $find("<%= rgMasterTaxRTSfile.ClientID %>").get_masterTableView();
                    var toalItemsCount = rgMasterTax.get_dataItems().length;
                    for (var index = 0; index < toalItemsCount; index++) {
                        var row = rgMasterTax.get_dataItems()[index];
                        if (sender.checked == true) {
                            document.getElementById(row.findElement("cbSelect").id).checked = true;
                            rgMasterTax.get_dataItems()[index].set_selected(true);
                        }
                        else {
                            document.getElementById(row.findElement("cbSelect").id).checked = false;
                            rgMasterTax.get_dataItems()[index].set_selected(false);
                        }
                    }
                }

                // Added By Vignesh Babu.S.S on 11-08-2016 To Display the Selected Checkbox and Highlight the selected Items
                function cbSelect_onclick(sender, Index) {
                    var rgMasterTax = $find("<%= rgMasterTaxRTSfile.ClientID%>");
                    if (sender.checked)
                        rgMasterTax.get_masterTableView().get_dataItems()[Index].set_selected(true);
                    else
                        rgMasterTax.get_masterTableView().get_dataItems()[Index].set_selected(false);
                }

                // Modified By Vignesh Babu.S.S on 04-11-2017 -- Begin
                function rbViewFile_OnClientClicked(sender, args) {
                    $find("<%= ralpReconciliationTaxSummaryRTS.ClientID %>").show("<%= tblRecTaxSummary.ClientID %>");
                    PageMethods.GetViewFile(document.getElementById("<%= ucExportBatch.ClientID %>" + "_hfMtExpBchID").value, GetViewFileSuccess, GetViewFileFailure);
                }

                function rbExportRTSFile_OnClientClicked(sender, args) {
                    $find("<%= ralpReconciliationTaxSummaryRTS.ClientID %>").show("<%= tblRecTaxSummary.ClientID %>");
                    var rgMasterTaxRTSfile = $find("<%= rgMasterTaxRTSfile.ClientID %>").get_masterTableView();
                    var grp_id = "";
                    var P_QTR = $find("<%= rcbReportQuarter.ClientID %>").get_value();
                    var P_QTD_from = "", P_QTD_to = "", P_YTD_from = "", P_YTD_to = "";
                    if (P_QTR == 1) {
                        P_QTD_from = "01-01-" + $find("<%= rntbReportYear.ClientID %>").get_value();
                        P_QTD_to = "03-31-" + $find("<%= rntbReportYear.ClientID %>").get_value();
                    }
                    else if (P_QTR == 2) {
                        P_QTD_from = "04-01-" + $find("<%= rntbReportYear.ClientID %>").get_value();
                        P_QTD_to = "06-30-" + $find("<%= rntbReportYear.ClientID %>").get_value();
                    }
                    else if (P_QTR == 3) {
                        P_QTD_from = "07-01-" + $find("<%= rntbReportYear.ClientID %>").get_value();
                        P_QTD_to = "09-30-" + $find("<%= rntbReportYear.ClientID %>").get_value();
                    }
                    else if (P_QTR == 4) {
                        P_QTD_from = "10-01-" + $find("<%= rntbReportYear.ClientID %>").get_value();
                        P_QTD_to =  "12-31-" + $find("<%= rntbReportYear.ClientID %>").get_value();
                    }

                    P_YTD_from = "01-01-" + $find("<%= rntbReportYear.ClientID %>").get_value();
                    P_YTD_to = "12-31-" + $find("<%= rntbReportYear.ClientID %>").get_value();

                    for (var index = 0; index < rgMasterTaxRTSfile.get_dataItems().length; index++) {
                        var row = rgMasterTaxRTSfile.get_dataItems()[index];
                        if (document.getElementById(row.findElement("cbSelect").id).checked == true) {
                            if (grp_id == "") {
                                grp_id = document.getElementById(row.findElement("lbGrpId").id).innerHTML;
                            }
                            else {
                                grp_id = grp_id + "," + document.getElementById(row.findElement("lbGrpId").id).innerHTML;
                            }
                        }
                    }

                    PageMethods.GetExportFileReport(grp_id, document.getElementById("<%= ucExportBatch.ClientID %>" + "_hfMtExpBchID").value, P_QTD_from, P_QTD_to, P_YTD_from, P_YTD_to, document.getElementById("<%= ucExportBatch.ClientID %>" + "_hfFILENAME").value, GetViewFileSuccess, GetViewFileFailure);
                    $find("<%= rbExportRTSFile.ClientID %>").set_visible(true);
                    $find("<%= rbExportRTSFile.ClientID %>").set_enabled(true);
                    if ($find("<%= rbViewFile.ClientID %>") != null)
                        $find("<%= rbViewFile.ClientID %>").set_visible(false);

                }

                function GetViewFileSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        if (retval.split("|")[1] != "") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpReconciliationTaxSummaryRTS.ClientID %>").hide("<%= tblRecTaxSummary.ClientID %>");
                }

                function GetViewFileFailure(retval) {
                    $find("<%= ralpReconciliationTaxSummaryRTS.ClientID %>").hide("<%= tblRecTaxSummary.ClientID %>");
                    alert(retval.get_message());
                }
                // Modified By Vignesh Babu.S.S on 04-11-2017 -- End

            </script>
        </telerik:RadScriptBlock>
        <table id="tblRecTaxSummary" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <uc:ucFindExportBatch ID="ucFindExportBatch" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td valign="top" width="10px">
                                <asp:ImageButton ID="imgExportBatch" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    Width="18px" Height="18px" ToolTip="Find" OnClientClick=" return imgExportBatch_OnClientClick(this);" />
                            </td>
                            <td width="100%">
                                <uc:ucExportBatch ID="ucExportBatch" runat="server"></uc:ucExportBatch>
                            </td>
                        </tr>
                    </table>
                    <table id="tblYearList" runat="server">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblReportYear" runat="server" Text="Report Year"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadNumericTextBox ID="rntbReportYear" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-DecimalDigits="0"
                                                Width="70px" NumberFormat-GroupSeparator="" Style="text-align: left;">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblMandReportYear" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        </td>
                                        <td width="20px">
                                        </td>
                                        <td>
                                            <asp:Label ID="lblReportQuarter" runat="server" Text="Report Quarter"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadComboBox ID="rcbReportQuarter" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                EmptyMessage="select" AllowCustomText="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                OnClientKeyPressing="rcbReportQuarter_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="Quarter 1 (Jan-Mar)" Value="1" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Quarter 2 (Apr-Jun)" Value="2" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Quarter 3 (Jul-Sep)" Value="3" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Quarter 4 (Oct-Dec)" Value="4" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td width="20px">
                                        </td>
                                        <td>
                                            <telerik:RadButton ID="rbGetClientList" runat="server" Text="Get Client List" ToolTip="Enter Value for Get Client List"
                                                ValidationGroup="valReconTaxSummary">
                                            </telerik:RadButton>
                                        </td>
                                        <td width="20px">
                                        </td>
                                        <td>
                                            <telerik:RadButton ID="rbGetAllClientList" runat="server" ToolTip="Enter Value for Get All Client List"
                                                Text="Get All Client List" ValidationGroup="valReconTaxSummary">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                        </td>
                                        <td>
                                            <asp:RequiredFieldValidator ID="rfvReportYear" runat="server" ControlToValidate="rntbReportYear"
                                                Display="Dynamic" ErrorMessage="Please enter ReportYear" ForeColor="Red" ValidationGroup="valReconTaxSummary"></asp:RequiredFieldValidator>
                                        </td>
                                        <td>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgMasterTaxRTSfile" runat="server" GroupPanelPosition="Top"
                                                Width="100%" ResolvedRenderMode="Classic" AllowMultiRowSelection="true">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgMasterTaxRTSfile_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="client_pay_info_id, grp_id"
                                                    CommandItemDisplay="Top">
                                                    <CommandItemSettings RefreshText="" ShowRefreshButton="false" />
                                                    <CommandItemTemplate>
                                                        <table runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 5px;">
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:CheckBox ID="cbSelectAll" runat="server" Text=" Select All" Checked="false"
                                                                        onclick="return cbSelectAll_onclick(this);" />
                                                                </td>
                                                                <%-- <td style="white-space: nowrap;">
                                                                    <asp:Label ID="lblTxns" runat="server" Text="Master Tax RTS file" />
                                                                </td>--%>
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
                                                            <HeaderStyle HorizontalAlign="Center" Width="15px" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" Width="15px" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="legal_name" FilterControlAltText="Filter legal_name column"
                                                            AllowFiltering="true" HeaderText="Legal Name" SortExpression="legal_name" UniqueName="legal_name"
                                                            AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                            <ItemStyle Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                            AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Group" SortExpression="grp_num"
                                                            UniqueName="grp_num">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                            <ItemStyle Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="GRP_ID" DataType="System.Int32" FilterControlAltText="Filter GRP_ID column"
                                                            HeaderText="" SortExpression="GRP_ID" UniqueName="GRP_ID">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lbGrpId" runat="server" Text='<%# Eval("GRP_ID") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="0px"
                                                                Wrap="true" />
                                                            <ItemStyle Font-Bold="true" HorizontalAlign="Right" VerticalAlign="Top" Width="0px"
                                                                Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <%--  Commented By Reshma.R On Oct-28-2016--%>
                                            <%--  <asp:EntityDataSource ID="edsClientPayrollInfo" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                                                EnableDelete="true" EnableFlattening="False" EnableInsert="true" EnableUpdate="true"
                                                EntitySetName="CLIENT_PAYROLL_INFO" Include="GROUPS" OrderBy="it.LEGAL_NAME">
                                            </asp:EntityDataSource>--%>
                                            <asp:SqlDataSource ID="sdsClientPayrollInfo" runat="server" ProviderName="System.Data.OracleClient">
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td align="right" width="605px">
                                            <telerik:RadButton ID="rbExportRTSFile" runat="server" OnClientClicking="rbExportRTSFile_OnClientClicking"
                                                Text="Export RTS File" Visible="true" AutoPostBack="false" OnClientClicked="rbExportRTSFile_OnClientClicked">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbViewFile" runat="server" Text="View File" Visible="false"
                                                AutoPostBack="false" OnClientClicked="rbViewFile_OnClientClicked" ValidationGroup="valReconTaxSummary">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGetClientList" runat="server" />
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
