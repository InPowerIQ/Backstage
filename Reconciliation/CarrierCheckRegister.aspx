<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CarrierCheckRegister.aspx.vb"
    Inherits="Reconciliation_CarrierCheckRegister" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCarrierCheckRegister" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCarrierCheckRegister" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCarrierCheckRegister" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCarrierCheckRegister" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCarrierCheck">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCarrierCheck" LoadingPanelID="ralpCarrierCheckRegister" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCarrierCheckRegister" runat="server">
            <script type="text/javascript" language="javascript">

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
                
                function CarrierCheckRegister() {
                    //To clear filter expression and filter text box
                    var rgCarrierCheckBatches = $find("<%= rgCarrierCheckBatches.ClientID %>");
                    var filterRow = $telerik.$(rgCarrierCheckBatches.get_element()).find(".rgFilterRow");
                    rgCarrierCheckBatches.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "BATCH_NAME").value = "";
                    $telerik.findElement(filterRow[0], "CHK_BAT_ID").value = "";
                    $telerik.findElement(filterRow[0], "CREATION_DATE").value = "";
                    $telerik.findElement(filterRow[0], "CHK_BAT_STATUS").value = "";

                    EmptyrgCarrierCheckBatches();
                    $find("<%= rwCarrierCheckBatches.ClientID %>").show();
                }

                function rwCarrierCheckBatches_OnClientShow(sender, args) {
                    rgCarrierCheckBatches_OnGridCreated($find("<%= rgCarrierCheckBatches.ClientID %>"), '');
                }

                // Bind Empty Grid
                function EmptyrgCarrierCheckBatches() {
                    $find("<%= rgCarrierCheckBatches.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rgCarrierCheckBatches.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgCarrierCheckBatches.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgCarrierCheckBatches.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rwCarrierCheckBatches.ClientID %>").set_height(170);
                    rgCarrierCheckBatches_OnGridCreated($find("<%= rgCarrierCheckBatches.ClientID %>"), '');
                    $find("<%= rwCarrierCheckBatches.ClientID %>").set_height(document.getElementById("<%= tblCarrierCheckBatches.ClientID %>").clientHeight + 50);
                }

                function rgCarrierCheckBatches_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (250 > dataHeight) {
                        scrollArea.style.height = dataHeight + 0 + "px";
                        $find("<%= rgCarrierCheckBatches.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgCarrierCheckBatches.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = 220 + "px";
                        $find("<%= rgCarrierCheckBatches.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgCarrierCheckBatches.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                function rgCarrierCheckBatches_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfchkBatchID.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("CHK_BAT_ID");
                    $find("<%= rwCarrierCheckBatches.ClientID%>").close();
                    document.getElementById("<%= btnRebind.ClientID %>").click();
                }

                // find Button Click
                function imgFindCarrierCheckRegister_OnClientClick(sender) {
                    CarrierCheckRegister();
                    $find("<%=rwCarrierCheckBatches.ClientId%>").show();
                    return false;
                }

                function rgCarrierCheckBatches_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rgCarrierCheckBatches = $find("<%= rgCarrierCheckBatches.ClientID %>");
                    var filterRow = $telerik.$(rgCarrierCheckBatches.get_element()).find(".rgFilterRow");
                    var txtBatchName = $telerik.findElement(filterRow[0], "BATCH_NAME");
                    var txtChkBatStatus = $telerik.findElement(filterRow[0], "CHK_BAT_STATUS");
                    var txtCreationDate = $telerik.findElement(filterRow[0], "CREATION_DATE");
                    var txtChkBatId = $telerik.findElement(filterRow[0], "CHK_BAT_ID");

                    if (txtBatchName.value == "" && txtCreationDate.value == "" && txtChkBatId.value == "" && txtChkBatStatus.value == "") {
                        EmptyrgCarrierCheckBatches();
                    }
                    else {
                        BindrgCarrierCheckBatchesGrid();
                    }
                }

                //Bind Carrier Check Batches Grid
                function BindrgCarrierCheckBatchesGrid() {
                    var sortExpressionsAsSQL, filterExpressionsAsSQL;
                    var sortExpressions = $find("<%= rgCarrierCheckBatches.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterExpressions = $find("<%= rgCarrierCheckBatches.ClientID %>").get_masterTableView().get_filterExpressions();
                    sortExpressionsAsSQL = sortExpressions.toString();
                    filterExpressionsAsSQL = filterExpressions.toString();

                    for (var i = 0; i < $find("<%=rgCarrierCheckBatches.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
                        $find("<%=rgCarrierCheckBatches.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
                    }

                    $find("<%= ralpCarrierCheckRegister.ClientID %>").show("<%= rgCarrierCheckBatches.ClientID %>");
                    wsReconciliation.GetExportBatch(sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetExportBatchSuccess, GetExportBatchFailure);
                    return false;
                }

                function GetExportBatchSuccess(ExportBatchList) {
                    var rgCarrierCheckBatches = $find("<%= rgCarrierCheckBatches.ClientID %>").get_masterTableView();
                    if (ExportBatchList.length > 0) {
                        if (ExportBatchList[0].ErrMsg == "SUCCESS") {
                            rgCarrierCheckBatches.clearSelectedItems();
                            rgCarrierCheckBatches.set_virtualItemCount(ExportBatchList[0].RowCount);
                            rgCarrierCheckBatches.set_dataSource(ExportBatchList);
                            rgCarrierCheckBatches.dataBind();

                            //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                            var rgCarrierCheckBatches = $find("<%= rgCarrierCheckBatches.ClientID %>");
                            var altRow = $telerik.$(rgCarrierCheckBatches.get_element()).find(".rgAltRow");
                            for (var i = 0; i < altRow.length; i++) {
                                altRow[i].style.background = "#E0E0E0";
                            }
                            rgCarrierCheckBatches_OnGridCreated($find("<%= rgCarrierCheckBatches.ClientID %>"), '');
                        }
                        else {
                            alert(ExportBatchList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyrgCarrierCheckBatches();
                    }

                    // radwindow resize
                    $find("<%= rwCarrierCheckBatches.ClientID %>").set_height(document.getElementById("<%= tblCarrierCheckBatches.ClientID %>").clientHeight + 40 + "px");
                    $find("<%= rwCarrierCheckBatches.ClientID %>").set_width(document.getElementById("<%= rgCarrierCheckBatches.ClientID %>").clientWidth + 30 + "px");
                    $find("<%= ralpCarrierCheckRegister.ClientID %>").hide("<%= rgCarrierCheckBatches.ClientID %>");
                }

                function GetExportBatchFailure(result) {
                    alert(result.get_message());
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

                function rbPrint_OnClientClicked(sender, args) {
                    if (document.getElementById("<%= hfchkBatchID.ClientID %>").value != "") {
                        $find('<%= ralpCarrierCheckRegister.ClientID %>').show('<%= tblCarrierCheckRegister.ClientID %>');
                        var paramlist = "+P_CHK_BAT_ID=" + document.getElementById("<%= hfchkBatchID.ClientID %>").value;
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunBillReconCheckRegisterReport(paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("bill_recon_check_register", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }

                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("bill_recon_check_register", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunBillReconCheckRegisterReport(paramlist, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find('<%= ralpCarrierCheckRegister.ClientID %>').hide('<%= tblCarrierCheckRegister.ClientID %>');
                }

                function RunReportFailure(result) {
                    $find('<%= ralpCarrierCheckRegister.ClientID %>').hide('<%= tblCarrierCheckRegister.ClientID %>');
                    alert(result.get_message());
                }
             
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCarrierCheckRegister" runat="server">
            <tr>
                <td>
                    <table id="tblCarrierCheck" runat="server" style="table-layout: fixed">
                        <tr>
                            <td>
                                <asp:ImageButton ID="imgFindCarrierCheckRegister" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    Width="22px" Height="22px" ToolTip="Enter value for Find" OnClientClick="return imgFindCarrierCheckRegister_OnClientClick(this);" />
                            </td>
                            <td>
                                <telerik:RadGrid ID="rgCarrierCheckRegister" runat="server" DataSourceID="sdsCarrierCheckRegister"
                                    Width="820px">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" DataKeyNames="chk_bat_id" DataSourceID="sdsCarrierCheckRegister">
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="chk_bat_id" HeaderText="Batch" UniqueName="chk_bat_id">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                    Wrap="false" />
                                                <ItemStyle Width="100px" HorizontalAlign="Right" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="batch_name" HeaderText="Batch Name" UniqueName="batch_name">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px"
                                                    Wrap="false" />
                                                <ItemStyle Width="250px" Wrap="false" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="batch_date" HeaderText="Date" UniqueName="batch_date"
                                                DataFormatString="{0:MM-dd-yyyy}">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Center" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="chk_bat_status" HeaderText="Status" UniqueName="chk_bat_status">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Left" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="process_through_date" HeaderText="Process Thru Dt"
                                                UniqueName="process_through_date" DataFormatString="{0:MM-dd-yyyy}">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsCarrierCheckRegister" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                        cb.chk_bat_id
	                                        , cb.batch_name
	                                        , cb.batch_date
	                                        , cb.process_through_date
	                                        , cbs.chk_bat_status	
                                        FROM
	                                        check_batches cb
	                                        JOIN check_batch_status cbs ON ( cbs.chk_bat_status_id = cb.chk_bat_status_id )
                                        WHERE
	                                        cb.recipient_type = 'CARRIER'
	                                        AND cb.chk_bat_id = :P_CHK_BAT_ID">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfchkBatchID" DbType="Int32" Name="P_CHK_BAT_ID"
                                            PropertyName="Value" DefaultValue="0" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfchkBatchID" runat="server" />
                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                                <asp:HiddenField ID="hfReportName" runat="server" />
                                <asp:Button ID="btnRebind" runat="server" Style="display: none" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td align="right" valign="top" style="width: 850px">
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print" AutoPostBack="false"
                                    Font-Bold="true" OnClientClicked="rbPrint_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwCarrierCheckBatches" runat="server" Modal="true" DestroyOnClose="true"
            AutoSize="true" Behaviors="Close,Move,Resize" VisibleStatusbar="false" OnClientShow="rwCarrierCheckBatches_OnClientShow"
            Title="List of Carrier Check Batches">
            <ContentTemplate>
                <table id="tblCarrierCheckBatches" runat="server">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgCarrierCheckBatches" runat="server" GroupPanelPosition="Top"
                                AutoGenerateColumns="false" ResolvedRenderMode="Classic" Width="700px" AllowSorting="true"
                                AllowFilteringByColumn="true">
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings>
                                    <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                    <ClientEvents OnCommand="rgCarrierCheckBatches_OnCommand" OnGridCreated="rgCarrierCheckBatches_OnGridCreated"
                                        OnRowSelected="rgCarrierCheckBatches_OnRowSelected" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="CHK_BAT_ID" ClientDataKeyNames="CHK_BAT_ID"
                                    TableLayout="Auto" CommandItemDisplay="None" AllowMultiColumnSorting="true">
                                    <NoRecordsTemplate>
                                        <center>
                                            No records to display.
                                        </center>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridClientSelectColumn>
                                            <HeaderStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                            <ItemStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridDateTimeColumn DataField="CREATION_DATE" FilterControlAltText="Filter CREATION_DATE column"
                                            HeaderText="Batch Date" SortExpression="CREATION_DATE" UniqueName="CREATION_DATE"
                                            PickerType="None" DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}"
                                            FilterDateFormat="MM-dd-yyyy" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                            FilterControlWidth="70%">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="85px" />
                                            <ItemStyle Width="85px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridDateTimeColumn>
                                        <telerik:GridBoundColumn DataField="BATCH_NAME" FilterControlAltText="Filter BATCH_NAME column"
                                            HeaderText="Batch Name" SortExpression="BATCH_NAME" UniqueName="BATCH_NAME" CurrentFilterFunction="StartsWith"
                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="CHK_BAT_ID" DataType="System.Int32" FilterControlAltText="Filter CHK_BAT_ID column"
                                            HeaderText="Batch ID" ReadOnly="True" SortExpression="CHK_BAT_ID" UniqueName="CHK_BAT_ID"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                            <ItemStyle Width="80px" HorizontalAlign="Right" VerticalAlign="Top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="CHK_BAT_STATUS" FilterControlAltText="Filter CHK_BAT_STATUS column"
                                            HeaderText="Batch Status" SortExpression="CHK_BAT_STATUS" FilterControlWidth="70%"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" UniqueName="CHK_BAT_STATUS">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                            <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="Top" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>   
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
