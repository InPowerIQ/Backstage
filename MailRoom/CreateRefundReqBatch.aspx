<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreateRefundReqBatch.aspx.vb"
    Inherits="MailRoom_CreateRefundReqBatch" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCrtRefReqBatch" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCrtRefReqBatch" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCrtRefReqBatch" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCrtRefReqBatch">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCrtRefReqBatch" LoadingPanelID="ralpCrtRefReqBatch" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbRefundBatch" runat="server">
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

                function rgRefundBatch_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 200;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                }

                window.onresize = function () {
                    rgRefundBatch_OnGridCreated($find("<%= rgRefundBatch.ClientID%>"), ' ');
                }

                function rbRefCreateBatch_OnClientClicked(sender, args) {
                    document.getElementById("<%= hfPymID.ClientID %>").value = '';
                    var l_RefBatID = '';
                    var PaymentID = "";
                    var SelectCount = $find("<%= rgRefundBatch.ClientID  %>").get_masterTableView().get_dataItems().length;

                    for (var Item = 0; Item < SelectCount; Item++) {
                            l_RefBatID = $find("<%= rgRefundBatch.ClientID  %>").get_masterTableView().get_dataItems()[Item].getDataKeyValue("pym_id");

                            if ((PaymentID != null) && (PaymentID != "")) {
                                PaymentID += ",";
                            }
                            PaymentID += l_RefBatID;
                            document.getElementById("<%= hfPymID.ClientID %>").value = PaymentID;
                        }
                 }

                function rbRefCreateBatch_OnClientClicking(sender, args) {
                    if ($find("<%= rgRefundBatch.ClientID  %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select atleast one Refund Request Batch.");
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCrtRefReqBatch" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:HiddenField ID="hfPymID" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblRefundReqBatchDescription" runat="server" Text="Description"></asp:Label>
                    <br />
                    <telerik:RadTextBox ID="rtbRefundDesc" runat="server" Width="50%">
                    </telerik:RadTextBox>
                    <asp:Label ID="lblRfReqDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvRfReqDesc" runat="server" ControlToValidate="rtbRefundDesc"
                        ValidationGroup="vgRefundBat" ForeColor="Red" ErrorMessage="Please enter the Batch Description"
                        Display="Dynamic"></asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgRefundBatch" runat="server" DataSourceID="sdsRefundBatch"
                        AllowSorting="true" Width="100%" AllowFilteringByColumn="false">
                        <ValidationSettings ValidationGroup="vgRefundBat" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                            <ClientEvents OnGridCreated="rgRefundBatch_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="pym_id" ClientDataKeyNames="pym_id"
                            DataSourceID="sdsRefundBatch" AllowMultiColumnSorting="true">
                            <CommandItemSettings ShowAddNewRecordButton="false" />
                            <Columns>
                                <telerik:GridBoundColumn DataField="RecipientName" FilterControlAltText="Filter RecipientName column"
                                    HeaderText="Recipient" SortExpression="RecipientName" UniqueName="RecipientName">
                                    <HeaderStyle HorizontalAlign="Center" Width="200px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="200px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="refund_req_amt" FilterControlAltText="Filter refund_req_amt column"
                                    HeaderText="Req Amt" SortExpression="refund_req_amt" UniqueName="refund_req_amt"
                                    DataFormatString="{0:n2}">
                                    <HeaderStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Right" Width="150px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="EventType" FilterControlAltText="Filter EventType column"
                                    HeaderText="Req Type" SortExpression="EventType" UniqueName="EventType">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="RecipientAddress" FilterControlAltText="Filter RecipientAddress column"
                                    HeaderText="Recipient Address" SortExpression="RecipientAddress" UniqueName="RecipientAddress">
                                    <HeaderStyle HorizontalAlign="Center" Width="300px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="300px" VerticalAlign="Top" Wrap="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="AdjustmentClaimRef" FilterControlAltText="Filter AdjustmentClaimRef column"
                                    HeaderText="Adj Claim Ref" SortExpression="AdjustmentClaimRef" UniqueName="AdjustmentClaimRef">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="OriginalClaimRef" FilterControlAltText="Filter OriginalClaimRef column"
                                    HeaderText="Orig Claim Ref" SortExpression="OriginalClaimRef" UniqueName="OriginalClaimRef">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsRefundBatch" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
                                          rrpv.pym_id
                                        , pty_pkg.get_pty_name(rrpv.recipient_pty_id)                               RecipientName
                                        , rrpv.refund_req_amt
                                        , pet.event_type                                                            EventType
                                        , clm_pkg.get_address(rrpv.recipient_add_id)                                RecipientAddress
                                        , ch_adj.claim_ref                                                          AdjustmentClaimRef
                                        , ch_orig.claim_ref                                                         OriginalClaimRef
                                     FROM
                                        refund_req_pym_view             rrpv
                                        LEFT JOIN payment_event_types   pet       ON (pet.pay_eve_typ_id = rrpv.pay_eve_typ_id)
                                        LEFT JOIN claim_hdrs            ch_adj    ON (ch_adj.adj_clm_hdr_id = rrpv.adj_clm_hdr_id)
                                        LEFT JOIN claim_hdrs            ch_orig   ON (ch_orig.orig_clm_hdr_id = rrpv.orig_clm_hdr_id)
                                     ORDER BY
                                        rrpv.refund_req_amt desc"></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td align="right">
                    <telerik:RadButton ID="rbRefCreateBatch" runat="server" Text="Create Batch" ValidationGroup="vgRefundBat"
                        AutoPostBack="true" OnClientClicked="rbRefCreateBatch_OnClientClicked" OnClientClicking ="rbRefCreateBatch_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
