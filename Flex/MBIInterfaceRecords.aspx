<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MBIInterfaceRecords.aspx.vb"
    Inherits="Flex_MBIInterfaceRecords" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmMBIInterfaceRecords" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmMBIInterfaceRecords" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpMBIInterfaceRecords" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramMBIInterfaceRecords" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblMBIInterRecords">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblMBIInterRecords" LoadingPanelID="ralpMBIInterfaceRecords" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbMBIInterfaceRecords" runat="server">
            <script type="text/javascript">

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

                function rbMBIFind_OnClientClicked(sender, args) {
                    $find("<%= rdpMBIBatDate.ClientID%>").set_selectedDate("");
                    $find("<%= rtbMBIFilename.ClientID%>").set_value("");
                    $find("<%= rwMBIInterfaceRecords.ClientID %>").show();
                    EmptyExportBatches();
                    return false;
                }

                function rgMBIExportBat_OnGridCreated(sender, args) {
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
                    var decideHeight = 250;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function rgMBIExportBat_OnCommand(sender, args) {
                    BindExportBatches();
                    args.set_cancel(true);
                }

                function TextBoxKeyPress(sender, event) {
                    if (event.keyCode == 13 || event.keyCode == 10) {
                        if (sender.innerHTML != "") {
                            $find("<%=rbFind.ClientID %>").click();
                            sender.focus();
                        }
                        else {
                            EmptyExportBatches();
                            sender.focus();
                        }
                    }
                }

                function BindExportBatches() {
                    $find("<%=ralpMBIInterfaceRecords.ClientID %>").show("<%=rgMBIExportBat.ClientID %>");
                    var filterCond = "";
                    var masterTableView = $find("<%= rgMBIExportBat.ClientID%>").get_masterTableView();
                    if ($find("<%= rdpMBIBatDate.ClientID%>").get_selectedDate() != null) {
                        filterCond = filterCond + " AND batch_date  = '" + $find("<%= rdpMBIBatDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                    }
                    if ($find("<%= rtbMBIFilename.ClientID%>").get_value() != "") {
                        filterCond = filterCond + " AND filename like '" + $find("<%= rtbMBIFilename.ClientID %>").get_value() + "%'";
                    }
                    PageMethods.GetExportBatches(masterTableView.get_sortExpressions().toString(), filterCond, GetExportBatchesSuccess);
                    $find("<%= ralpMBIInterfaceRecords.ClientID %>").hide("<%= rgMBIExportBat.ClientID %>");
                }

                function GetExportBatchesSuccess(ExportBatches) {
                    var rgMBIExportBat = $find("<%= rgMBIExportBat.ClientID %>").get_masterTableView();
                    if (ExportBatches.length > 0) {
                        if (ExportBatches[0].ErrMsg == "SUCCESS") {
                            rgMBIExportBat.clearSelectedItems();
                            rgMBIExportBat.set_dataSource(ExportBatches)
                            rgMBIExportBat.dataBind();
                        }
                        else {
                            alert(ExportBatches[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyExportBatches();
                    }
                    rgMBIExportBat_OnGridCreated($find("<%= rgMBIExportBat.ClientID %>"), '');
                    $find("<%=rwMBIInterfaceRecords.ClientID %>").show();
                    $find("<%= ralpMBIInterfaceRecords.ClientID %>").hide("<%= rgMBIExportBat.ClientID %>");
                }

                function EmptyExportBatches() {
                    var rgMBIExportBat = $find("<%= rgMBIExportBat.ClientID %>");
                    rgMBIExportBat.get_masterTableView().set_virtualItemCount(0);
                    rgMBIExportBat.get_masterTableView().set_dataSource(new Array());
                    rgMBIExportBat.get_masterTableView().dataBind();
                    $find("<%= rwMBIInterfaceRecords.ClientID %>").set_height(170 + "px");
                    $find("<%= rdpMBIBatDate.ClientID%>").get_dateInput().focus();
                }

                function rbFind_OnClientClicked(sender, args) {
                    $find("<%= ralpMBIInterfaceRecords.ClientID %>").show("<%= rgMBIExportBat.ClientID %>");
                    BindExportBatches();
                }

                function rgMBIExportBat_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfMBIExpBchID.ClientID  %>").value = args.getDataKeyValue("MBIExpBchID");
                    document.getElementById("<%= hfFileType.ClientID  %>").value = args.getDataKeyValue("FileType");
                    document.getElementById("<%= hfFileNameWoExt.ClientID  %>").value = args.getDataKeyValue("FileNameWoExt");
                    $find("<%=rwMBIInterfaceRecords.ClientID %>").close();
                    document.getElementById("<%=btnClick.ClientID %>").click();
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

                function rgMBIEligibilityTxns_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (350 > dataHeight) {
                        scrollArea.style.height = dataHeight + 0 + "px";
                    }
                    else {
                        scrollArea.style.height = (350 * 0.67) + "px";
                    }
                    if (sender.get_masterTableView().get_dataItems().length > 0) {
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().get_dataItems()[0].set_selected(true);
                    }
                }

                function rgFlxManualClms_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (250 > dataHeight) {
                        scrollArea.style.height = dataHeight + 0 + "px";
                    }
                    else {
                        scrollArea.style.height = (250 * 0.67) + "px";
                    }
                    if ($find("<%= rgFlxManualClms.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgFlxManualClms.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgVWMBIPosImpTxns_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (300 > dataHeight) {
                        scrollArea.style.height = dataHeight + 0 + "px";
                    }
                    else {
                        scrollArea.style.height = (300 * 0.67) + "px";
                    }
                    if ($find("<%= rgVWMBIPosImpTxns.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgVWMBIPosImpTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblMBIInterRecords" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadDataForm ID="rdfMBIInterfaceRecords" runat="server" datasourcecount="0"
                                    DataSourceID="sdsMBIExportBatches" resolvedrendermode="Classic" DataKeyNames="mbi_exp_bch_id">
                                    <ItemTemplate>
                                        <table id="tb1ExpBatches" runat="server" style="white-space: nowrap">
                                            <tr>
                                                <td style="width: 30px">
                                                    <asp:ImageButton ID="imgEditSearch" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Enter value for Find" OnLoad="OnLoad_focus" OnClientClick="return rbMBIFind_OnClientClicked(this);" />
                                                </td>
                                                <td style="width: 120px">
                                                    <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                                                </td>
                                                <td style="width: 120px">
                                                    <asp:Label ID="lblFileType" runat="server" Text="Type"></asp:Label>
                                                </td>
                                                <td style="width: 300px">
                                                    <asp:Label ID="lblFileName" runat="server" Text="Filename"></asp:Label>
                                                </td>
                                                <td style="width: 50px">
                                                    <asp:Label ID="lblExportDate" runat="server" Text="Export Date"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                </td>
                                                <td>
                                                    <telerik:RadDatePicker ID="rtbEditBatchDate" runat="server" Width="100px" AutoPostBack="false"
                                                        DatePopupButton-Enabled="false" MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy"
                                                        MaxDate="01/01/3000" DbSelectedDate='<%# Eval("batch_date") %>'>
                                                        <DateInput ID="diEditBatchDate" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbEditFileType" runat="server" Text='<%# Bind("file_type") %>'
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="100px"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbEditFilename" runat="server" Text='<%# Bind("filename") %>'
                                                        onkeydown="PreventBackSpaceTemp(this, event);" Width="90%" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadDatePicker ID="rdpEditExportDate" runat="server" Width="110px" AutoPostBack="false"
                                                        DatePopupButton-Enabled="false" MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy"
                                                        MaxDate="01/01/3000" DbSelectedDate='<%# Eval("export_date") %>'>
                                                        <DateInput ID="diEditExportDate" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                    <EmptyDataTemplate>
                                        <table runat="server" style="white-space: nowrap">
                                            <tr>
                                                <td style="width: 30px">
                                                    <asp:ImageButton ID="imgEmptySearch" OnLoad="OnLoad_focus" runat="server" Height="18px"
                                                        Width="18px" ImageUrl="~/Picture/FindImage.jpg" ToolTip="Enter value for Find"
                                                        OnClientClick="return rbMBIFind_OnClientClicked(this);" />
                                                </td>
                                                <td style="width: 120px">
                                                    <asp:Label ID="lblEmpBatchDate" runat="server" Text="Batch Date"></asp:Label>
                                                </td>
                                                <td style="width: 120px">
                                                    <asp:Label ID="lblEmpFileType" runat="server" Text="Type"></asp:Label>
                                                </td>
                                                <td style="width: 300px">
                                                    <asp:Label ID="lblEmpFileName" runat="server" Text="Filename"></asp:Label>
                                                </td>
                                                <td style="width: 50px">
                                                    <asp:Label ID="lblEmpExportDate" runat="server" Text="Export Date"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                </td>
                                                <td>
                                                    <telerik:RadDatePicker ID="rtbEmpBatchDate" runat="server" Width="100px" AutoPostBack="false"
                                                        MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000" DbSelectedDate='<%# Bind("batch_date") %>'
                                                        Enabled="false">
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbEmpFileType" runat="server" Text='<%# Bind("file_type") %>'
                                                        Width="100px" Enabled="false">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbEmpFileName" Width="90%" runat="server" Text='<%# Bind("filename") %>'
                                                        Enabled="false">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadDatePicker ID="rdpEmpExportDate" runat="server" Width="110px" AutoPostBack="false"
                                                        Enabled="false" MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000"
                                                        DbSelectedDate='<%# Bind("export_date") %>'>
                                                    </telerik:RadDatePicker>
                                                </td>
                                            </tr>
                                        </table>
                                    </EmptyDataTemplate>
                                </telerik:RadDataForm>
                                <asp:SqlDataSource ID="sdsMBIExportBatches" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                                        mbi.mbi_exp_bch_id
                                                        , mbi.batch_date
                                                        , mbi.file_type
                                                        , mbi.filename
                                                        , mbi.export_date
                                                   FROM
                                                        mbi_export_batches mbi
                                                   WHERE
                                                        mbi.mbi_exp_bch_id = :P_MBI_EXP_BCH_ID">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfMBIExpBchID" DbType="Int32" Name="P_MBI_EXP_BCH_ID"
                                            PropertyName="Value" DefaultValue="0" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwMBIInterfaceRecords" runat="server" AutoSize="true" Behaviors="Close, Move"
                                    Height="700px" Modal="true" Title="Export Batches" VisibleStatusbar="false" KeepInScreenBounds="true">
                                    <ContentTemplate>
                                        <table>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblBatDate" runat="server" Text="Batch Date"></asp:Label>
                                                </td>
                                                <td width="120px">
                                                    <telerik:RadDatePicker ID="rdpMBIBatDate" runat="server" Width="100px">
                                                        <DateInput ID="diMBIBatDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                                            onkeydown="return TextBoxKeyPress(this, event);">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                                <td width="75px">
                                                    <asp:Label ID="lblMBIFileName" runat="server" Text="File Name"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbMBIFilename" runat="server" TabIndex="2" Width="300px">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table id="tblRecordSearch" runat="server">
                                            <tr>
                                                <td align="center" colspan="6">
                                                    <telerik:RadButton ID="rbFind" runat="server" AutoPostBack="false" Text="Find" TabIndex="3"
                                                        OnClientClicked="rbFind_OnClientClicked">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="4">
                                                    <telerik:RadGrid ID="rgMBIExportBat" runat="server" CellSpacing="-1" GridLines="None"
                                                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="700px" AllowSorting="true">
                                                        <ClientSettings Selecting-AllowRowSelect="true">
                                                            <ClientEvents OnGridCreated="rgMBIExportBat_OnGridCreated" OnCommand="rgMBIExportBat_OnCommand"
                                                                OnRowSelected="rgMBIExportBat_OnRowSelected" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ClientDataKeyNames="MBIExpBchID,FileType,FileNameWoExt">
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No Export Batches records to display.</center>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridClientSelectColumn>
                                                                    <HeaderStyle HorizontalAlign="center" Width="30px" />
                                                                    <ItemStyle HorizontalAlign="Center" Width="30px" />
                                                                </telerik:GridClientSelectColumn>
                                                                <telerik:GridBoundColumn DataField="MBIExpBchID" FilterControlAltText="Filter MBIExpBchID column"
                                                                    SortExpression="MBIExpBchID" UniqueName="MBIExpBchID" Display="false">
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="BatchDate" FilterControlAltText="Filter BatchDate column"
                                                                    HeaderText="Batch Date" SortExpression="BatchDate" UniqueName="BatchDate" DataFormatString="{0:MM-dd-yyyy}">
                                                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="FileType" FilterControlAltText="Filter FileType column"
                                                                    HeaderText="Type" SortExpression="FileType" UniqueName="FileType">
                                                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="FileName" FilterControlAltText="Filter FileName column"
                                                                    HeaderText="Filename" SortExpression="FileName" UniqueName="FileName">
                                                                    <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ExportDate" FilterControlAltText="Filter  ExportDate column"
                                                                    HeaderText="Export Date" SortExpression="ExportDate" UniqueName="ExportDate"
                                                                    DataFormatString="{0:dd-MMM-yyyy}">
                                                                    <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="80px" HorizontalAlign="center" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="FileNameWoExt" FilterControlAltText="Filter FileNameWoExt column"
                                                                    HeaderText="Filename Wo Ext" SortExpression="FileNameWoExt" UniqueName="FileNameWoExt"
                                                                    Display="false">
                                                                    <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadTabStrip ID="rtsMBIInterfaceRecords" runat="server" MultiPageID="rmpMBIInterfaceRecords"
                                    SelectedIndex="0" AutoPostBack="true">
                                    <Tabs>
                                        <telerik:RadTab Text="Eligibility" runat="server" PageViewID="rpvEligibility" Value="ELIGIBILITY"
                                            Selected="true">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="POS" runat="server" PageViewID="rpvPOS" Visible="false" Value="POS">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Manual" runat="server" PageViewID="rpvManual" Visible="false"
                                            Value="MANUAL">
                                        </telerik:RadTab>
                                    </Tabs>
                                </telerik:RadTabStrip>
                                <telerik:RadMultiPage ID="rmpMBIInterfaceRecords" runat="server" SelectedIndex="0"
                                    RenderSelectedPageOnly="true" Width="100%">
                                    <telerik:RadPageView ID="rpvEligibility" runat="server" Width="100%">
                                        <table id="tb1Eligibility" runat="server" width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgMBIEligibilityTxns" runat="server" GroupPanelPosition="Top"
                                                        ResolvedRenderMode="Classic" Width="100%" AllowSorting="true" AllowFilteringByColumn="false">
                                                        <ClientSettings Selecting-AllowRowSelect="true">
                                                            <ClientEvents OnGridCreated="rgMBIEligibilityTxns_OnGridCreated" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" ScrollHeight="150px" />
                                                        </ClientSettings>
                                                        <GroupingSettings CaseSensitive="false" />
                                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="elig_txn_id" AllowMultiColumnSorting="true"
                                                            EditMode="InPlace" CommandItemDisplay="Top">
                                                            <CommandItemSettings AddNewRecordText="" />
                                                            <CommandItemTemplate>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td>
                                                                            <asp:Label ID="lblEligibility" runat="server" Text="Eligibility"></asp:Label>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="Clear Filter"
                                                                                CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn DataField="mbi_record_type" FilterControlAltText="Filter mbi_record_type column"
                                                                    HeaderText="Type" SortExpression="mbi_record_type" UniqueName="mbi_record_type"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="mbi_grp_num" FilterControlAltText="Filter mbi_grp_num column"
                                                                    HeaderText="MBI Grp Num" SortExpression="mbi_grp_num" UniqueName="mbi_grp_num"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="ecs_status" FilterControlAltText="Filter ecs_status column"
                                                                    HeaderText="Status" SortExpression="ecs_status" UniqueName="ecs_status" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%">
                                                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="fid_ssn" FilterControlAltText="Filter fid_ssn column"
                                                                    HeaderText="SSN" SortExpression="fid_ssn" UniqueName="fid_ssn" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%">
                                                                    <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                                                    HeaderText="Last Name" SortExpression="name" UniqueName="FileName" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%">
                                                                    <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="first_name" FilterControlAltText="Filter first_name column"
                                                                    HeaderText="First Name" SortExpression="first_name" UniqueName="first_name" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%">
                                                                    <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="mbi_result_status" FilterControlAltText="Filter mbi_result_status column"
                                                                    HeaderText="Result" SortExpression="mbi_result_status" UniqueName="mbi_result_status"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="result_date" FilterControlAltText="Filter result_date column"
                                                                    HeaderText="Date" SortExpression="result_date" UniqueName="result_date" DataFormatString="{0:MM-dd-yyyy}"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="mbi_resp_code" FilterControlAltText="Filter mbi_resp_code column"
                                                                    HeaderText="Resp Code" SortExpression="mbi_resp_code" UniqueName="mbi_resp_code"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                                    HeaderText="Resp Description" SortExpression="description" UniqueName="description"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                    <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                    <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:SqlDataSource ID="sdsMBIEligibilityTxns" runat="server" ProviderName="System.Data.OracleClient"
                                                        SelectCommand="SELECT
                                                                            met.elig_txn_id
                                                                            , met.mbi_exp_bch_id
	                                                                        , met.mbi_record_type
	                                                                        , grp.mbi_grp_num
	                                                                        , met.ecs_status
	                                                                        , pty.fid_ssn
	                                                                        , pty.name
	                                                                        , pty.first_name
	                                                                        , met.mbi_result_status
	                                                                        , NVL((SELECT result_date FROM mbi_result_batches WHERE filename_wo_ext = :P_FILENAME_WO_EXT) , NULL ) result_date
	                                                                        , met.mbi_resp_code
	                                                                        , mbi_pkg.mbi_get_resp_desc(met.mbi_resp_code) description
                                                                        FROM
	                                                                        mbi_eligibility_txns	met
                                                                            JOIN groups		        grp	ON ( grp.grp_id = met.grp_id )
	                                                                        JOIN parties		    pty	ON ( pty.pty_id = met.pty_id )
                                                                        WHERE
	                                                                        met.mbi_exp_bch_id = :P_MBI_EXP_BCH_ID
                                                                        ORDER BY 
                                                                            met.mbi_record_type">
                                                        <SelectParameters>
                                                            <asp:ControlParameter ControlID="hfMBIExpBchID" DbType="Int32" Name="P_MBI_EXP_BCH_ID"
                                                                PropertyName="Value" />
                                                            <asp:ControlParameter ControlID="hfFileNameWoExt" DbType="String" Name="P_FILENAME_WO_EXT"
                                                                PropertyName="Value" />
                                                        </SelectParameters>
                                                    </asp:SqlDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvPOS" runat="server" Width="100%">
                                        <table id="tb1POS" runat="server" width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <telerik:RadGrid ID="rgVWMBIPosTxnReqImp" runat="server" DataSourceID="sdsVWMBIPosTxnReqImp"
                                                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%">
                                                                    <ClientSettings EnablePostBackOnRowClick="true">
                                                                        <Selecting AllowRowSelect="true" />
                                                                    </ClientSettings>
                                                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="mbi_exp_bch_id,mbi_imp_bch_id,visible"
                                                                        DataSourceID="sdsVWMBIPosTxnReqImp">
                                                                        <Columns>
                                                                            <telerik:GridBoundColumn DataField="FromDate" FilterControlAltText="Filter FromDate column"
                                                                                HeaderText="From Date" SortExpression="FromDate" UniqueName="FromDate" DataFormatString="{0:MM-dd-yyyy}">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="ToDate" FilterControlAltText="Filter ToDate column"
                                                                                HeaderText="To Date" SortExpression="ToDate" UniqueName="ToDate" DataFormatString="{0:MM-dd-yyyy}">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridTemplateColumn UniqueName="FileName" SortExpression="FileName" DataField="FileName"
                                                                                AllowFiltering="false" DataType="System.String" HeaderText="IMP Filename">
                                                                                <ItemTemplate>
                                                                                    <asp:Label ID="lblItFileName" runat="server" Text='<%# Eval("FileName")%>' SkinID="NoBold"></asp:Label>
                                                                                </ItemTemplate>
                                                                                <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridBoundColumn DataField="ImportDate" FilterControlAltText="Filter ImportDate column"
                                                                                HeaderText="Import Date" SortExpression="ImportDate" UniqueName="ImportDate" DataFormatString="{0:MM-dd-yyyy}">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="visible" FilterControlAltText="Filter visible column"
                                                                                HeaderText="Batch Status" SortExpression="visible" UniqueName="visible" Display="false">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" Wrap="false" />
                                                                            </telerik:GridBoundColumn>
                                                                        </Columns>
                                                                    </MasterTableView>
                                                                </telerik:RadGrid>
                                                                <asp:SqlDataSource ID="sdsVWMBIPosTxnReqImp" runat="server" ProviderName="System.Data.OracleClient"
                                                                    SelectCommand="SELECT
                                                                                            mbi_exp_bch_id   
                                                                                            , mbi_imp_bch_id           
                                                                                            , req_from_date_time        FromDate    
                                                                                            , req_to_date_time          ToDate
                                                                                            , filename                  FileName
                                                                                            , import_date               ImportDate
                                                                                            , (SELECT DECODE (count(*), 0, 'NO IMPORT RECORDS', null) FROM VW_MBI_POS_IMP_TXNS WHERE mbi_imp_bch_id = vw_mbi_pos_txn_req_imp.mbi_imp_bch_id)   visible 
                                                                                        FROM
                                                                                            vw_mbi_pos_txn_req_imp
                                                                                        WHERE
                                                                                            mbi_exp_bch_id = :P_MBI_EXP_BCH_ID">
                                                                    <SelectParameters>
                                                                        <asp:ControlParameter ControlID="hfMBIExpBchID" DbType="Int32" Name="P_MBI_EXP_BCH_ID"
                                                                            PropertyName="Value" DefaultValue="0" />
                                                                    </SelectParameters>
                                                                </asp:SqlDataSource>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <telerik:RadGrid ID="rgVWMBIPosImpTxns" runat="server" GroupPanelPosition="Top" AllowSorting="true"
                                                                    ResolvedRenderMode="Classic" Width="100%" AllowPaging="true" AllowFilteringByColumn="false">
                                                                    <ClientSettings Selecting-AllowRowSelect="true">
                                                                        <ClientEvents OnGridCreated="rgVWMBIPosImpTxns_OnGridCreated" />
                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true"  />
                                                                    </ClientSettings>
                                                                    <GroupingSettings CaseSensitive="false" />
                                                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="mbi_imp_bch_id" AllowMultiColumnSorting="true"
                                                                        AllowPaging="true" EditMode="InPlace" CommandItemDisplay="Top">
                                                                        <CommandItemSettings AddNewRecordText="" />
                                                                        <CommandItemTemplate>
                                                                            <table width="100%">
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblPOS" runat="server" Text="POS Txns:"></asp:Label>
                                                                                    </td>
                                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                        <asp:LinkButton ID="lnkPOSClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                            CommandName="ClearFilter">
                                                                                        </asp:LinkButton>
                                                                                    </td>
                                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                        <asp:LinkButton ID="lnkPOSShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                            CommandName="ShowFilter">
                                                                                        </asp:LinkButton>
                                                                                    </td>
                                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </CommandItemTemplate>
                                                                        <Columns>
                                                                            <telerik:GridBoundColumn DataField="RecStatus" FilterControlAltText="Filter RecStatus column"
                                                                                HeaderText="Rec Status" SortExpression="RecStatus" UniqueName="RecStatus" AutoPostBackOnFilter="true"
                                                                                FilterControlWidth="70%">
                                                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="SettlementDate" FilterControlAltText="Filter SettlementDate column"
                                                                                HeaderText="Settlement Date" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                                                SortExpression="SettlementDate" UniqueName="SettlementDate" DataFormatString="{0:dd-MMM-yyyy}">
                                                                                <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="SettlementSeqNum" FilterControlAltText="Filter SettlementSeqNum column"
                                                                                HeaderText="Settle Seq Num" SortExpression="SettlementSeqNum" UniqueName="SettlementSeqNum"
                                                                                AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="TxnStatus" FilterControlAltText="Filter TxnStatus column"
                                                                                HeaderText="Txn Status" SortExpression="TxnStatus" UniqueName="TxnStatus" AutoPostBackOnFilter="true"
                                                                                FilterControlWidth="70%">
                                                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="ClaimRef" FilterControlAltText="Filter ClaimRef column"
                                                                                HeaderText="Claim Ref" SortExpression="ClaimRef" UniqueName="ClaimRef" AutoPostBackOnFilter="true"
                                                                                FilterControlWidth="70%">
                                                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                        </Columns>
                                                                    </MasterTableView>
                                                                </telerik:RadGrid>
                                                                <asp:SqlDataSource ID="sdsVWMBIPosImpTxns" runat="server" ProviderName="System.Data.OracleClient">
                                                                </asp:SqlDataSource>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvManual" runat="server" Width="100%">
                                        <table id="tb1Manual" runat="server" width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td>
                                                    <table width="100%" style="table-layout: fixed;">
                                                        <tr>
                                                            <td>
                                                                <telerik:RadGrid ID="rgFlxManualClms" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                                    Width="100%" DataSourceID="sdsFlxManualClaims" AllowSorting="true" AllowFilteringByColumn="false">
                                                                    <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="true">
                                                                        <ClientEvents OnGridCreated="rgFlxManualClms_OnGridCreated" />
                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" FrozenColumnsCount="2" />
                                                                    </ClientSettings>
                                                                    <GroupingSettings CaseSensitive="false" />
                                                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="flx_clm_det_id" AllowMultiColumnSorting="true"
                                                                        DataSourceID="sdsFlxManualClaims" EditMode="InPlace" CommandItemDisplay="Top">
                                                                        <CommandItemSettings AddNewRecordText="" />
                                                                        <CommandItemTemplate>
                                                                            <table width="100%">
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblManual" runat="server" Text="Manual"></asp:Label>
                                                                                    </td>
                                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                            CommandName="ClearFilter">
                                                                                        </asp:LinkButton>
                                                                                    </td>
                                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                            CommandName="ShowFilter">
                                                                                        </asp:LinkButton>
                                                                                    </td>
                                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </CommandItemTemplate>
                                                                        <Columns>
                                                                            <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                                                                HeaderText="Status" SortExpression="status" UniqueName="status" AutoPostBackOnFilter="true"
                                                                                FilterControlWidth="70%">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="requested_claim_amount" FilterControlAltText="Filter requested_claim_amount column"
                                                                                HeaderText="Requested Amount" SortExpression="requested_claim_amount" UniqueName="requested_claim_amount"
                                                                                DataFormatString="{0:n2}" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="approved_claim_amount" FilterControlAltText="Filter approved_claim_amount column"
                                                                                HeaderText="Approved Amount" SortExpression="approved_claim_amount" UniqueName="approved_claim_amount"
                                                                                DataFormatString="{0:n2}" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="denied_claim_amount" FilterControlAltText="Filter denied_claim_amount column"
                                                                                HeaderText="Denied Amount" SortExpression="denied_claim_amount" UniqueName="denied_claim_amount"
                                                                                DataFormatString="{0:n2}" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="claim_ref" FilterControlAltText="Filter claim_ref column"
                                                                                HeaderText="Claim Ref" SortExpression="claim_ref" UniqueName="claim_ref" AutoPostBackOnFilter="true"
                                                                                FilterControlWidth="70%">
                                                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="Line" FilterControlAltText="Filter Line column"
                                                                                HeaderText="Line" SortExpression="Line" UniqueName="Line" AutoPostBackOnFilter="true"
                                                                                FilterControlWidth="70%">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="Result" FilterControlAltText="Filter Result column"
                                                                                HeaderText="Result" SortExpression="Result" UniqueName="Result" AutoPostBackOnFilter="true"
                                                                                FilterControlWidth="70%">
                                                                                <HeaderStyle Width="250px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                        </Columns>
                                                                    </MasterTableView>
                                                                </telerik:RadGrid>
                                                                <asp:SqlDataSource ID="sdsFlxManualClaims" runat="server" ProviderName="System.Data.OracleClient"
                                                                    SelectCommand="SELECT
                                                                            fmc.flx_clm_det_id
	                                                                        , fmc.status
	                                                                        , fmc.requested_claim_amount 
	                                                                        , fmc.approved_claim_amount
	                                                                        , fmc.denied_claim_amount
	                                                                        , ch.claim_ref                              claim_ref
	                                                                        , cd.clm_line_order	                        Line
	                                                                        , NVL((SELECT fmcr.status FROM flex_manual_claim_results fmcr WHERE fmcr.flx_clm_det_id= fmc.flx_clm_det_id), NULL)	Result
                                                                        FROM
	                                                                        flex_manual_claims	fmc
	                                                                        JOIN claim_details	cd	ON	( cd.clm_det_id = fmc.clm_det_id ) 
	                                                                        JOIN claim_hdrs	ch	ON	( ch.clm_hdr_id = cd.clm_hdr_id )   
                                                                        WHERE
	                                                                        fmc.mbi_exp_bch_id = :P_MBI_EXP_BCH_ID
                                                                        ORDER BY 
                                                                            ch.claim_ref || LPAD(cd.clm_line_order, 4)">
                                                                    <SelectParameters>
                                                                        <asp:ControlParameter ControlID="hfMBIExpBchID" DbType="Int32" Name="P_MBI_EXP_BCH_ID"
                                                                            PropertyName="Value" />
                                                                    </SelectParameters>
                                                                </asp:SqlDataSource>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblFlxManualClmRes" runat="server" Text="Result:"></asp:Label>
                                                    <table width="100%" style="table-layout: fixed;">
                                                        <tr>
                                                            <td>
                                                                <telerik:RadGrid ID="rgFlxManualClmResults" runat="server" GroupPanelPosition="Top"
                                                                    ResolvedRenderMode="Classic" Width="100%">
                                                                    <ClientSettings>
                                                                        <Selecting AllowRowSelect="true" />
                                                                    </ClientSettings>
                                                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="flx_clm_det_res_id">
                                                                        <Columns>
                                                                            <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                                                                HeaderText="Status" SortExpression="status" UniqueName="status">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="mbi_resp_code" FilterControlAltText="Filter mbi_resp_code column"
                                                                                HeaderText="Response" SortExpression="mbi_resp_code" UniqueName="mbi_resp_code">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="RespDesc" FilterControlAltText="Filter RespDesc column"
                                                                                HeaderText="Response Description" SortExpression="RespDesc" UniqueName="RespDesc">
                                                                                <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="result_date" FilterControlAltText="Filter result_date column"
                                                                                HeaderText="Result Date" SortExpression="result_date" UniqueName="result_date"
                                                                                DataFormatString="{0:MM-dd-yyyy}">
                                                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="filename" FilterControlAltText="Filter filename column"
                                                                                HeaderText="Filename" SortExpression="filename" UniqueName="filename">
                                                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                                                            </telerik:GridBoundColumn>
                                                                        </Columns>
                                                                    </MasterTableView>
                                                                </telerik:RadGrid>
                                                                <asp:SqlDataSource ID="sdsFlxManualClmResults" runat="server" ProviderName="System.Data.OracleClient">
                                                                </asp:SqlDataSource>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                </telerik:RadMultiPage>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Button ID="btnClick" runat="server" Style="display: none;" />
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfMBIExpBchID" runat="server" />
                    <asp:HiddenField ID="hfFileType" runat="server" />
                    <asp:HiddenField ID="hfFileNameWoExt" runat="server" />
                    <asp:HiddenField ID="hfMBIImpBchId" runat="server" />
                    <asp:HiddenField ID="hfFlxClmDetId" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
