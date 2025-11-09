<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreateEDASCheckBatch.aspx.vb"
    Inherits="MailRoom_CreateEDASCheckBatch" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmEdasBatch" runat="server">
    <telerik:RadScriptManager ID="rsmEdasbatch" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramEdasBatch" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblEDASBatch">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblEDASBatch" LoadingPanelID="ralpEdasBatch" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadAjaxLoadingPanel ID="ralpEdasBatch" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsbEdasBatch" runat="server">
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

                function rbGetPayments_OnClientClicking(sender, args) {

                    if (($find("<%= rdpProcessThorugh.ClientID %>").get_selectedDate()) > (new Date())) {
                        alert("Please check the Process Through Date");
                        args.set_cancel(true);
                    }
                }

                function rbCreateBatch_OnClientClicking(sender, args) {

                    if (($find("<%= rdpProcessThorugh.ClientID %>").get_selectedDate()) > (new Date())) {
                        alert("Please check the Process Through Date");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgEdasPayments.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("There are no EDAS Payments. You cannot create Batch Here.")
                        args.set_cancel(true);
                    }
                    else {
                        var l_aso_serv_id = '';
                        var AsoSelectId = "";
                        var SelectCount = $find("<%= rgEdasPayments.ClientID  %>").get_masterTableView().get_dataItems().length

                        for (var Item = 0; Item < SelectCount; Item++) {
                            l_aso_serv_id = $find("<%= rgEdasPayments.ClientID  %>").get_masterTableView().get_dataItems()[Item].getDataKeyValue("grp_aso_txn_id");

                            if ((AsoSelectId != null) && (AsoSelectId != "")) {
                                AsoSelectId += ",";
                            }
                            AsoSelectId += l_aso_serv_id;

                        }
                        document.getElementById("<%= hfAsoId.ClientID %>").value = AsoSelectId;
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

            </script>
        </telerik:RadScriptBlock>
        <table id="tblEDASBatch" runat="server" width="100%">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbDesc" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                    TabIndex="1" Width="320px">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDesc"
                                    Display="Dynamic" ValidationGroup="vgEDASChk" ForeColor="Red" ErrorMessage="Please enter the Batch Description"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblProcessThrough" runat="server" Text="Process Through Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpProcessThorugh" runat="server" AutoPostBack="false"
                                    Width="100px">
                                    <DateInput ID="diProcessthroughDt" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvProcessThrough" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvProcessThrough" runat="server" ControlToValidate="rdpProcessThorugh"
                                    Display="Dynamic" ValidationGroup="vgEDASChk" ForeColor="Red" ErrorMessage="Please enter Process Through Date "></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbGetPayments" runat="server" TabIndex="3" Text="Get Payments"
                                    ToolTip="Get Payments" ValidationGroup="vgEDASChk" OnClientClicking="rbGetPayments_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgEdasPayments" runat="server" Width="100%" AllowMultiRowSelection="true">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="grp_aso_txn_id" ClientDataKeyNames="grp_aso_txn_id"
                            CommandItemDisplay="Top">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblEdasPayments" runat="server" Text="EDAS Payments"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="grp_aso_txn_id" DataType="System.Int32" FilterControlAltText="Filter grp_aso_txn_id column"
                                    Visible="false" HeaderText="grp_aso_txn_id" ReadOnly="True" SortExpression="grp_aso_txn_id"
                                    UniqueName="grp_aso_txn_id">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="Service_Amount" DataType="System.String" FilterControlAltText="Filter Service_Amount column"
                                    HeaderText="Service Amount" SortExpression="Service_Amount" UniqueName="Service_Amount">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="aso_code" FilterControlAltText="Filter aso_code column"
                                    HeaderText="Service" SortExpression="aso_code" UniqueName="aso_code">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="90px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="fid_ssn" DataType="System.String" FilterControlAltText="Filter fid_ssn column"
                                    HeaderText="Recipient" SortExpression="fid_ssn" UniqueName="fid_ssn">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="90px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="grp_num" DataType="System.Int32" FilterControlAltText="Filter grp_num column"
                                    HeaderText="Group" SortExpression="grp_num" UniqueName="grp_num">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="80px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                    HeaderText="Name" SortExpression="name" UniqueName="name">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="bnk_acc_code" DataType="System.Int32" FilterControlAltText="Filter bnk_acc_code column"
                                    HeaderText="Bank Account" SortExpression="bnk_acc_code" UniqueName="bnk_acc_code">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsEdasPayments" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand=" SELECT
                                            gast.grp_aso_txn_id
	                                        ,gast.Service_Amount
	                                        ,p.fid_ssn
	                                        ,g.grp_num
	                                        ,g.name
	                                        ,ba.bnk_acc_code
	                                        ,ast.aso_code
                                   FROM
	                                        group_aso_service_txns  gast
	                                        JOIN Parties	p  ON (p.pty_id=gast.pty_id)
	                                        JOIN group_aso_service_hdrs gash	ON (gash.grp_aso_hdr_id=gast.grp_aso_hdr_id)
	                                        JOIN groups	g  ON ( g.grp_id = gash.grp_id )
	                                        JOIN group_aso_services gas	ON(gas.grp_aso_id=gast.grp_aso_id)
	                                        JOIN group_aso_payrolls	   gap	ON(gap.grp_aso_pay_id=gas.grp_aso_pay_id)
	                                        JOIN bank_accounts	ba  ON(ba.bnk_acc_id=gap.bnk_acc_id)
	                                        JOIN aso_service_types ast	ON(ast.ast_id = gas.ast_id)
                                   WHERE
	                                        EXISTS ( SELECT 1 FROM aso_service_status ass WHERE ass.aso_status_code = 'PAY' AND ass.aso_srv_sta_id = gast.aso_srv_sta_id )">
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td align="right">
                    <telerik:RadButton ID="rbCreateBatch" runat="server" Text="Create Batch" TabIndex="4"
                        ToolTip="Create Batch" OnClientClicking="rbCreateBatch_OnClientClicking" AutoPostBack="true"
                        ValidationGroup="vgEDASChk">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfAsoId" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
