<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintRMILetters.aspx.vb"
    Inherits="MailRoom_PrintRMILetters" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title> 
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" /> 
</head>
<body>
    <form id="frmPrintRMILetter" runat="server">
    <telerik:RadScriptManager ID="rsmPrintRMILetters" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPrintRMI" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPrintRMI" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPrintRMILetters">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPrintRMILetters" LoadingPanelID="ralpPrintRMI" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPrintRMILetters" runat="server">
        <script language="javascript" type="text/javascript">           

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
            
            function rgRadgrid_OnGridCreated(sender, args) {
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
                browserWinHeight = (browserWinHeight - 25);

                var scrollArea = sender.GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.62;

                if (provdecidedHt < 50)
                    provdecidedHt = 50;

                if (scrollArea != null) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                    }
                }
            }

            function imgbtnFind_OnClientClick() {
                var rcbBatStatus = $find("<%= rcbBatStatus.ClientID %>");
                rcbBatStatus.trackChanges();
                rcbBatStatus.get_items().getItem(0).select();
                rcbBatStatus.updateClientState();
                rcbBatStatus.commitChanges();
                $find("<%= rtbBatchId.ClientID %>").set_value("");
                $find("<%= rtbDesc.ClientID %>").set_value("");
                $find("<%= rdpBatchDate.ClientID %>").set_selectedDate("");
                $find("<%= rwFind.ClientID %>").show();
                EmptyGrid();
                return false;
            }


            function EmptyGrid() {
                var rgFind = $find("<%= rgFind.ClientID %>").get_masterTableView();
                rgFind.set_dataSource(new Array());
                rgFind.set_virtualItemCount(0);
                rgFind.dataBind();
                $find("<%= rwFind.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rtbBatchId.ClientID %>").focus();
            }

            function rbCheckFind_OnClientClicked(sender, args) {
                BindGrpGrid();
            }

            function BindGrpGrid() {
                $find("<%= ralpPrintRMI.ClientID %>").show("<%= rgFind.ClientID %>");
                sortExpressionsAsSQL = $find("<%= rgFind.ClientID %>").get_masterTableView().get_sortExpressions().toString();

                var filterCond = "";

                if ($find("<%= rtbBatchId.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND rmi_bat_id like '" + $find("<%= rtbBatchId.ClientID %>").get_value() + "%'";
                }
                if ($find("<%= rtbDesc.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND Description like '" + $find("<%= rtbDesc.ClientID %>").get_value() + "%'";
                }
                if ($find("<%= rdpBatchDate.ClientID %>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND batch_date like '" + new Date($find("<%= rdpBatchDate.ClientID %>").get_selectedDate()).format("dd-MMM-yy") + "%'";
                }
                if ($find("<%= rcbBatStatus.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND status like '" + $find("<%= rcbBatStatus.ClientID %>").get_value() + "%'";
                }

                wsMailRoom.GetBatchList(sortExpressionsAsSQL, filterCond, GetFindListSuccess, GetFindListFailure);
                return false;
            }

            function rgFind_OnRowSelected(sender, args) {
                document.getElementById("<%= hfRmiBatId.ClientID  %>").value = args.getDataKeyValue("rmi_bat_id");
                $find("<%= rgPrintRMILetters.ClientID %>").get_masterTableView().rebind();
                $find("<%= rwFind.ClientID %>").close();
            }

            function GetFindListSuccess(BatchList) {
                var rgFind = $find("<%= rgFind.ClientID %>").get_masterTableView();
                if (BatchList.length > 0) {
                    if (BatchList[0].Description != "undefined") {
                        rgFind.clearSelectedItems();
                        rgFind.set_virtualItemCount(BatchList[0].RowCount);
                        rgFind.set_dataSource(BatchList)
                        rgFind.dataBind();
                    }
                    else {
                        alert(BatchList[0].ErrMsg);
                    }
                }
                else {
                    EmptyGrid();
                }

                $find("<%= rwFind.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rtbBatchId.ClientID %>").focus();
                $find("<%= ralpPrintRMI.ClientID %>").hide("<%= rgFind.ClientID %>");
                return false;
            }

            function GetFindListFailure(result) {
                $find("<%= ralpPrintRMI.ClientID %>").hide("<%= rgFind.ClientID %>");
                alert(result.get_message());
            }

            function rbPrint_OnClientClicking(sender, args) {
                var Status = $find("rgPrintRMILetters").get_masterTableView().get_dataItems()[0].getDataKeyValue("status");

                if (Status == "PRINTED") {
                    if (!confirm("Letter(s) Already Printed. Do you want to Print again?")) {
                        return false;
                    }
                    $find('<%= ralpPrintRMI.ClientID %>').show('<%= tblPrintRMILetters.ClientID %>');
                    printpdf();
                }
                else {
                    args.set_cancel(true);
                    //  called this UpdateStatus page method to update the status to PRINTED
                    $find('<%= ralpPrintRMI.ClientID %>').show('<%= tblPrintRMILetters.ClientID %>');
                    PageMethods.UpdateStatus(document.getElementById("<%= hfRmiBatId.ClientID %>").value, UpdateSuccess, UpdateFailure);
                }
            }

            function UpdateSuccess(Result) {
                if (Result == "SUCCESS") {
                    document.getElementById("<%= btnRebind.ClientID %>").click();                    
                }
                else {
                    $find('<%= ralpPrintRMI.ClientID %>').hide('<%= tblPrintRMILetters.ClientID %>');
                    alert(Result);
                }
            }

            function UpdateFailure(Result) {
                $find('<%= ralpPrintRMI.ClientID %>').hide('<%= tblPrintRMILetters.ClientID %>');
                alert(Result);
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function printpdf() {  
                var param = "+p_rmi_bat_id=" + document.getElementById("<%= hfRmiBatId.ClientID %>").value + "+P_VIEW_ONLY=N";
                var trdxparam="+P_RMI_BAT_ID=" + document.getElementById("<%= hfRmiBatId.ClientID %>").value + "+P_VIEW_ONLY=N";
                    //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPrintRMILettersReport(trdxparam, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("rmi_letter", "PDF", param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }

                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("rmi_letter", "PDF", param, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunPrintRMILettersReport(trdxparam, RunReportSuccess, RunReportFailure);
                        }
                    }
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find('<%= ralpPrintRMI.ClientID %>').hide('<%= tblPrintRMILetters.ClientID %>');
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    $find('<%= ralpPrintRMI.ClientID %>').hide('<%= tblPrintRMILetters.ClientID %>');
                    alert(retval.split("|")[0]);
                    return false;
                }                
            }

            function RunReportFailure(retval) {
                $find('<%= ralpPrintRMI.ClientID %>').hide('<%= tblPrintRMILetters.ClientID %>');
                alert(retval.get_message());
            }
            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblPrintRMILetters" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:HiddenField ID="hfRmiBatId" runat="server" />
                    <asp:Button ID="btnRebind" runat="server" Style="display: none" />                    
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="middle">
                                <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search RMI Batches" Height="20px" Width="20px" OnClientClick="return imgbtnFind_OnClientClick(this)" />
                            </td>
                            <td style="padding-left: 20px">
                                <telerik:RadGrid ID="rgPrintRMILetters" runat="server" DataSourceID="sdsPrintRMILetters"
                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="false"
                                    AllowMultiRowSelection="true" Width="80%">
                                    <ValidationSettings ValidationGroup="vgPrintLetters" />
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgRadgrid_OnGridCreated" OnCommand="function (){}" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="rmi_bat_id,status" DataSourceID="sdsPrintRMILetters"
                                        ClientDataKeyNames="rmi_bat_id,status">
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="rmi_bat_id" DataType="System.Int32" FilterControlAltText="Filter rmi_bat_id column"
                                                HeaderText="Batch" ReadOnly="True" SortExpression="rmi_bat_id" UniqueName="rmi_bat_id">
                                                <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" Width="10%" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="batch_date" HeaderText="Batch Date" DataFormatString="{0:MM-dd-yyyy}"
                                                ReadOnly="true" SortExpression="Batch Date" UniqueName="batch_date">
                                                <HeaderStyle HorizontalAlign="Center" Width="13%" VerticalAlign="Top" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" Width="13%" VerticalAlign="Top" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="description" HeaderText="Description" SortExpression="description"
                                                UniqueName="description">
                                                <HeaderStyle HorizontalAlign="Center" Width="40%" VerticalAlign="Top" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" Width="40%" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="status" HeaderText="Status" SortExpression="status"
                                                UniqueName="status">
                                                <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" Width="10%" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Count" HeaderText="Count" SortExpression="Count"
                                                UniqueName="Count">
                                                <HeaderStyle HorizontalAlign="Center" Width="12%" VerticalAlign="Top" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" Width="12%" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="created_by" HeaderText="Created By" SortExpression="created_by"
                                                UniqueName="created_by">
                                                <HeaderStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" Width="15%" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsPrintRMILetters" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand=" SELECT  
                                                             rib.rmi_bat_id                                rmi_bat_id     
                                                            , rib.Description                              Description     
                                                            , rib.batch_date                               batch_date    
				                                            , rib.status
				                                            , (SELECT count(*) from request_more_info_hdrs where rmi_bat_id = rib.rmi_bat_id ) Count
				                                            , rib.created_by                         
                                                    FROM     
                                                            request_more_info_batches rib      
                                                    WHERE     
					                                        rib.rmi_bat_id = :P_RMI_BAT_ID">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfRmiBatId" Name="P_RMI_BAT_ID" PropertyName="Value"
                                            DefaultValue="0" DbType="Int32" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="padding-top: 15px">
                    <telerik:RadGrid ID="rgRMIBatchLetter" runat="server" DataSourceID="sdsRMIBatchLetter"
                        AllowSorting="true" Width="100%" AllowFilteringByColumn="false" AllowMultiRowSelection="true"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="vgBatchLetter" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgRadgrid_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="RMI_HDR_ID" DataSourceID="sdsRMIBatchLetter"
                            ClientDataKeyNames="RMI_HDR_ID" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                            <CommandItemTemplate>
                                <table id="tblCmditem" runat="server" width="100%">
                                    <tr>
                                        <td align="left">
                                            <asp:Label ID="lblRMILetter" runat="server" Text="RMI Letter"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="claim_ref" FilterControlAltText="Filter claim_ref column"
                                    HeaderText="Claim Ref" SortExpression="claim_ref" UniqueName="claim_ref">
                                    <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="10%" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="RECIPIENT_TYPE" FilterControlAltText="Filter RECIPIENT_TYPE column"
                                    HeaderText="Recipient Type" SortExpression="RECIPIENT_TYPE" UniqueName="RECIPIENT_TYPE">
                                    <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="10%" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="RMI_HDR_ID" DataType="System.Int32" FilterControlAltText="Filter RMI_HDR_ID column"
                                    HeaderText="Rmi Hdr Id" ReadOnly="True" SortExpression="RMI_HDR_ID" UniqueName="RMI_HDR_ID">
                                    <HeaderStyle HorizontalAlign="Center" Width="8%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="8%" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="EXAMINER_COMMENTS" FilterControlAltText="Filter EXAMINER_COMMENTS column"
                                    HeaderText="Examiner Comments" SortExpression="EXAMINER_COMMENTS" UniqueName="EXAMINER_COMMENTS">
                                    <HeaderStyle HorizontalAlign="Center" Width="40%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="40%" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                    HeaderText="Status" SortExpression="status" UniqueName="STATUS">
                                    <HeaderStyle HorizontalAlign="Center" Width="8%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="8%" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="RMI_PRINTED_DATE" HeaderText="Printed Dt"
                                    DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" ReadOnly="true"
                                    PickerType="DateTimePicker" SortExpression="RMI_PRINTED_DATE" UniqueName="RMI_PRINTED_DATE"
                                    AllowFiltering="true">
                                    <HeaderStyle HorizontalAlign="Center" Width="12%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="12%" VerticalAlign="Top" />
                                </telerik:GridDateTimeColumn>
                                <telerik:GridDateTimeColumn DataField="RMI_AUTO_DENIAL_DATE" HeaderText="Auto Denial Dt"
                                    DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" ReadOnly="true"
                                    PickerType="DateTimePicker" SortExpression="RMI_AUTO_DENIAL_DATE" UniqueName="RMI_AUTO_DENIAL_DATE">
                                    <HeaderStyle HorizontalAlign="Center" Width="12%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="12%" VerticalAlign="Top" />
                                </telerik:GridDateTimeColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsRMIBatchLetter" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand=" SELECT 
                                            rmih.rmi_hdr_id
	                                        , rmih.recipient_type
	                                        , rmih.status
	                                        , rmih.examiner_comments
	                                        , rmih.rmi_printed_date
	                                        , rmih.rmi_auto_Denial_date
	                                        , ch.claim_ref
                                        FROM 
	                                        request_more_info_hdrs rmih
	                                        JOIN claim_hdrs ch ON ( ch.clm_hdr_id=rmih.clm_hdr_id)
                                        WHERE
	                                        rmih.rmi_bat_id = :P_RMI_BAT_ID">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="hfRmiBatId" Name="P_RMI_BAT_ID" PropertyName="Value"
                                DefaultValue="0" DbType="Int32" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td align="right" style="padding-top: 8px">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print Letters" ValidationGroup="vgPrintLetters"
                        AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwFind" runat="server" Width="660px" Height="300px" Behaviors="Close, Move"
                        Modal="true" Title="RMI Batch" VisibleStatusbar="false" KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblFind" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td width="75px">
                                        <asp:Label ID="lblBatchId" runat="server" Text="Batch "></asp:Label>
                                    </td>
                                    <td width="150px">
                                        <telerik:RadTextBox ID="rtbBatchId" runat="server" Width="120px" MaxLength="10" TabIndex="1">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td width="75px">
                                        <asp:Label ID="lblDesc" runat="server" Text="Description "></asp:Label>
                                    </td>
                                    <td width="250px">
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" Width="90%" TabIndex="2" MaxLength="60">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblStatus" runat="server" Text="Status "></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadComboBox ID="rcbBatStatus" runat="server" Width="120px" TabIndex="3"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="PRINTED" Value="PRINTED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date "></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="120px">
                                            <DateInput ID="diBatchDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                TabIndex="3">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4" align="center">
                                        <telerik:RadButton ID="rbCheckFind" runat="server" Text="Find" AutoPostBack="false"
                                            OnClientClicked="rbCheckFind_OnClientClicked" TabIndex="5">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4">
                                        <telerik:RadGrid ID="rgFind" runat="server" AllowFilteringByColumn="False" AllowPaging="false"
                                            AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                            Width="100%" AllowMultiRowSelection="false">
                                            <ClientSettings ClientEvents-OnCommand="function(){}" ClientEvents-OnRowSelected="rgFind_OnRowSelected">
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="200px" FrozenColumnsCount="0" />
                                            </ClientSettings>
                                            <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                                TableLayout="Auto" ClientDataKeyNames="rmi_bat_id" DataKeyNames="rmi_bat_id"
                                                Width="100%">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No record to display.
                                                    </center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn UniqueName="Select">
                                                        <HeaderStyle Width="20px" HorizontalAlign="Center" />
                                                        <ItemStyle Width="20px" HorizontalAlign="Center" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="rmi_bat_id" FilterControlAltText="Filter rmi_bat_id column"
                                                        HeaderText="Batch" ReadOnly="True" SortExpression="rmi_bat_id" UniqueName="rmi_bat_id"
                                                        AllowSorting="false">
                                                        <HeaderStyle Width="80px" HorizontalAlign="Center" Font-Bold="True" />
                                                        <ItemStyle Width="80px" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                                        HeaderText="Description" SortExpression="Description" UniqueName="Description"
                                                        AllowSorting="false">
                                                        <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="True" />
                                                        <ItemStyle Width="150px" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="batch_date" FilterControlAltText="Filter batch_date column"
                                                        DataType="System.DateTime" HeaderText="Batch Date" SortExpression="batch_date"
                                                        AllowSorting="false" UniqueName="batch_date" DataFormatString="{0:MM/dd/yyyy}">
                                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Font-Bold="True" />
                                                        <ItemStyle Width="100px" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                                <EditFormSettings>
                                                    <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                                    </EditColumn>
                                                </EditFormSettings>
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
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
