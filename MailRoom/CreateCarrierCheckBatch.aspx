<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreateCarrierCheckBatch.aspx.vb"
    Inherits="MailRoom_CreateCarrierCheckBatch" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
  <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCrtCarrierChkBatch" runat="server">
    <telerik:RadScriptManager ID="rsmCratCarrChkBat" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCratCarrChkBat" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramCratCarrChkBat" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblCratCarrChkBat">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCratCarrChkBat" LoadingPanelID="ralpCratCarrChkBat" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbCratCarrChkBat" runat="server">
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

            function rbGetPayments_OnClientClicking(sender, args) {
                var today = Date.now();
                var selectedDate = $find("<%= rdpProcessThrough.ClientID %>").get_selectedDate();
                if (selectedDate > today) {
                    alert("Please check the Process Through Date");
                    args.set_cancel(true);
                }
            }

            function rgCreateCarrier_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (300 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = "300px";
                }

                // while scrolling row click
                if ($find("<%= rgCreateCarrier.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgCreateCarrier.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
                if (sender.get_masterTableView().get_dataItems().length > 0) {
                    sender.get_masterTableView().clearSelectedItems();
                    sender.get_masterTableView().get_dataItems()[0].set_selected(true);
                }
            }

            function rbCreateBatch_OnClientClicking(sender, args) {
                var today = Date.now();
                var selectedDate = $find("<%= rdpProcessThrough.ClientID %>").get_selectedDate();
                if (selectedDate > today) {
                    alert("Please check the Process Through Date");
                    args.set_cancel(true);
                }
                else {
                    var l_BilRecHdrId = "";
                    var BilRecHdrId = "";
                    var SelectCount = $find("<%= rgCreateCarrier.ClientID  %>").get_masterTableView().get_dataItems().length;
                    if (SelectCount > 0) {
                        for (var Item = 0; Item < SelectCount; Item++) {
                            l_BilRecHdrId = $find("<%= rgCreateCarrier.ClientID  %>").get_masterTableView().get_dataItems()[Item].getDataKeyValue("bil_rec_hdr_id");

                            if ((BilRecHdrId != null) && (BilRecHdrId != "")) {
                                BilRecHdrId += ",";
                            }
                            BilRecHdrId += l_BilRecHdrId;
                            document.getElementById("<%= hfBilRecHdrId.ClientID %>").value = BilRecHdrId;
                        }
                    }
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblCratCarrChkBat" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:HiddenField ID="hfBilRecHdrId" runat="server" Value="0" />
                </td>
            </tr>
            <tr>
                <td>
                    <table style="width: 100%; white-space: nowrap">
                        <tr valign="top">
                            <td align="left" style="width: 100px;">
                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                            </td>
                            <td align="left" style="width: 300px;">
                                <telerik:RadTextBox ID="rtbDescription" TabIndex="1" runat="server" MaxLength="40"
                                    Width="250px">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                    Display="Dynamic" ValidationGroup="vgCrtCarChkBat" ForeColor="Red" ErrorMessage="Please enter the Batch Description"></asp:RequiredFieldValidator>
                            </td>
                            <td align="left" style="width: 110px;">
                                <asp:Label ID="lblProcessThrough" runat="server" Text="Process Through "></asp:Label>
                            </td>
                            <td align="left" style="width: 180px;">
                                <telerik:RadDatePicker ID="rdpProcessThrough" runat="server" AutoPostBack="false"
                                    MinDate="01-01-1900" Width="120px" MaxDate="01/01/3000" DbSelectedDate='<%# Bind("PROCESS_THROUGH_DATE") %>'>
                                    <DateInput ID="dirdpThroDate" TabIndex="2" runat="server" DateFormat="MM-dd-yyyy"
                                        Style="text-align: left">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvProcessThrough" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvProcessThrough" runat="server" ControlToValidate="rdpProcessThrough"
                                    Display="Dynamic" ValidationGroup="vgCrtCarChkBat" ForeColor="Red" ErrorMessage="Please enter the Process Through Date"></asp:RequiredFieldValidator>
                            </td>
                            <td align="left">
                                <telerik:RadButton ID="rbGetPayments" runat="server" TabIndex="3" Text="Get Payments"
                                    ToolTip="Get Payments" ValidationGroup="vgCrtCarChkBat" AutoPostBack="true" OnClientClicking="rbGetPayments_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="padding-top: 20px">
                    <telerik:RadGrid ID="rgCreateCarrier" runat="server" GroupPanelPosition="Top" AllowSorting="true"
                        TabIndex="4" Width="100%" AllowFilteringByColumn="false" AllowMultiRowSelection="true"
                        DataSourceID="sdsCreatCarrerChkBat">
                        <ValidationSettings ValidationGroup="vgCrtCarChkBat" />
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                            <ClientEvents OnGridCreated="rgCreateCarrier_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" DataKeyNames="bil_rec_hdr_id" ClientDataKeyNames="bil_rec_hdr_id"
                            AllowMultiColumnSorting="true" DataSourceID="sdsCreatCarrerChkBat" CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td align="left">
                                            <asp:Label ID="lblCarrierPaym" runat="server" Text="Carrier Payments"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="check_amt" FilterControlAltText="Filter check_amt column"
                                    HeaderText="Check  Amount" SortExpression="check_amt" UniqueName="check_amt"
                                    FilterControlWidth="80%" DataFormatString="{0:n2}">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="grpNum" FilterControlAltText="Filter grpNum column"
                                    HeaderText="Group" SortExpression="grpNum" UniqueName="grpNum" FilterControlWidth="80%">
                                    <HeaderStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="150px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                    HeaderText="Carrier" SortExpression="pty_num" UniqueName="pty_num" FilterControlWidth="80%">
                                    <HeaderStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="150px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="status" FilterControlAltText="Filter status column"
                                    HeaderText="Status" SortExpression="status" UniqueName="status" FilterControlWidth="80%">
                                    <HeaderStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="150px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="bnk_acc_code" FilterControlAltText="Filter bnk_acc_code column"
                                    HeaderText="Bank Acc" SortExpression="bnk_acc_code" UniqueName="bnk_acc_code"
                                    FilterControlWidth="80%">
                                    <HeaderStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="150px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="carrier_bill_date" FilterControlAltText="Filter carrier_bill_date column"
                                    DataFormatString="{0:dd-MMM-yyyy}" HeaderText="Carrier Bill Date" UniqueName="carrier_bill_date"
                                    FilterControlWidth="80%">
                                    <HeaderStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="grpName" FilterControlAltText="Filter grpName column"
                                    HeaderText="Group Name" SortExpression="grpName" UniqueName="grpName" FilterControlWidth="80%">
                                    <HeaderStyle HorizontalAlign="Center" Width="250px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="250px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="carrierName" FilterControlAltText="Filter carrierName column"
                                    HeaderText="Carrier Name" SortExpression="carrierName" UniqueName="carrierName"
                                    FilterControlWidth="100%">
                                    <HeaderStyle HorizontalAlign="Center" Width="250px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="250px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="bnk_acc_desc" FilterControlAltText="Filter bnk_acc_desc column"
                                    HeaderText="Bank Name" SortExpression="bnk_acc_desc" UniqueName="bnk_acc_desc"
                                    FilterControlWidth="100%">
                                    <HeaderStyle HorizontalAlign="Center" Width="250px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="250px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td align="right" style="padding-top: 8px">
                    <telerik:RadButton ID="rbCreateBatch" runat="server" Text="Create Batch" TabIndex="5"
                        ToolTip="Create Batch" ValidationGroup="vgCrtCarChkBat" OnClientClicking="rbCreateBatch_OnClientClicking"
                        AutoPostBack="true">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:SqlDataSource ID="sdsCreatCarrerChkBat" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
                             brh.status 
                            , brh.bil_rec_hdr_id 
                            , TO_CHAR(brh.carrier_bill_date,'DD-MON-YYYY') carrier_bill_date  
                            , ba.bnk_acc_code  
                            , ba.bnk_acc_desc  
                            , grp.grp_num       grpNum 
                            , grp.name          grpName 
                            , pty.pty_num  
                            , pty.name          carrierName 
                            , (SELECT SUM(brd.carrier_payable_amt) FROM bill_reconciliation_details  brd  WHERE brd.bil_rec_hdr_id = brh.bil_rec_hdr_id)  check_amt  
                        FROM	  
                            bill_reconciliation_hdrs  brh  
                            JOIN carrier_premium_payments  cpp 	ON ( cpp.car_pay_id = brh.car_pay_id)  
                            JOIN bank_accounts		       ba	ON ( ba.bnk_acc_id = cpp.bnk_acc_id)   
                            JOIN groups                    grp	ON ( grp.grp_id = brh.grp_id )  
                            JOIN parties				   pty  ON ( pty.pty_id = brh.carrier_pty_id )  
                        WHERE   
                            brh.status = 'APPROVED'   
                            AND bil_rec_pkg.can_brh_sel_to_pay ( brh.bil_rec_hdr_id) = ecs_pkg.const_yes   
                            AND EXISTS   
                            (   
                            SELECT   
                                    1   
                            FROM   
                                bill_recon_hdr_histories   
                            WHERE   
                                bil_rec_hdr_id = brh.bil_rec_hdr_id   
                                AND status = 'APPROVED'   
                                AND TRUNC(time_stamp) &lt;= :P_DATE  )
                        ORDER BY
                            grp.grp_num,pty.pty_num">
            <SelectParameters>
                <asp:ControlParameter Name="P_DATE" ControlID="rdpProcessThrough" Type="DateTime"
                    PropertyName="SelectedDate" />
            </SelectParameters>
        </asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
