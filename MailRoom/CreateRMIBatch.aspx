<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreateRMIBatch.aspx.vb"
    Inherits="MailRoom_CreateRMIBatch" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmRMIBatch" runat="server">
    <telerik:RadScriptManager ID="rsmRMIBatch" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpRMIBatch" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramRMIBatch" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblRMIBatch">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblRMIBatch" LoadingPanelID="ralpRMIBatch" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbRMIBatch" runat="server">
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

            window.onresize = function () {
                rgRMIBatch_OnGridCreated($find("<%= rgRMIBatch.ClientID%>"), ' ');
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

            function rgRMIBatch_OnGridCreated(sender, args) {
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
                if (browserWinHeight - decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = browserWinHeight - decideHeight + "px";

            }

            function rbCreateBatch_OnClientClicking(sender, args) {
                document.getElementById("<%= hfRmiHdrId.ClientID %>").value = '';
                var l_RmiHdrId = '';
                var BatId = "";
                var SelectCount = $find("<%= rgRMIBatch.ClientID  %>").get_masterTableView().get_dataItems().length

                //Update rmi_hdr_id'  
                for (var Item = 0; Item < SelectCount; Item++) {
                    l_RmiHdrId = $find("<%= rgRMIBatch.ClientID  %>").get_masterTableView().get_dataItems()[Item].getDataKeyValue("rmi_hdr_id");
                    if ((BatId != null) && (BatId != "")) {
                        BatId += ",";
                    }
                    BatId += l_RmiHdrId;
                    document.getElementById("<%= hfRmiHdrId.ClientID %>").value = BatId;
                }
            }
     
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblRMIBatch" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:HiddenField ID="hfRmiHdrId" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                    <br />
                    <telerik:RadTextBox ID="rtbDescription" runat="server" Width="60%" MaxLength="60"
                        TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                    <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                        ValidationGroup="vgRMIBatch" ForeColor="Red" ErrorMessage="<br />Please enter the Batch Description"
                        Display="Dynamic"></asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr style="padding-top: 8px">
                <td>
                    <asp:Label ID="lblRmi" runat="server" Text="Request More Info (RMI) Letters" Font-Bold="true"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgRMIBatch" runat="server" DataSourceID="sdsRMIBatch" GroupPanelPosition="Top"
                        AllowSorting="true" Width="100%" AllowFilteringByColumn="false" ResolvedRenderMode="Classic"
                        AllowMultiRowSelection="true">
                        <ValidationSettings ValidationGroup="vgRMIBatch" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgRMIBatch_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="rmi_hdr_id" ClientDataKeyNames="rmi_hdr_id"
                            DataSourceID="sdsRMIBatch" AllowMultiColumnSorting="true">
                            <Columns>
                                <telerik:GridBoundColumn DataField="claim_ref" FilterControlAltText="Filter claim_ref column"
                                    HeaderText="Claim Ref" SortExpression="claim_ref" UniqueName="claim_ref">
                                    <HeaderStyle HorizontalAlign="Center" Width="18%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="left" Width="18%" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="recipient_type" FilterControlAltText="Filter recipient_type column"
                                    HeaderText="Recipient Type" SortExpression="recipient_type" UniqueName="recipient_type">
                                    <HeaderStyle HorizontalAlign="Center" Width="17%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="17%" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="examiner_comments" FilterControlAltText="Filter examiner_comments column"
                                    HeaderText="Examiner Comments" SortExpression="examiner_comments" UniqueName="examiner_comments">
                                    <HeaderStyle HorizontalAlign="Center" Width="45%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="45%" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="rmi_auto_denial_date" HeaderText="Denial Dt"
                                    DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" ReadOnly="true"
                                    PickerType="DateTimePicker" SortExpression="rmi_auto_denial_date" UniqueName="rmi_auto_denial_date"
                                    AllowFiltering="true" FilterControlAltText="Filter rmi_auto_denial_date column">
                                    <HeaderStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" />
                                </telerik:GridDateTimeColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td align="right" style="padding-top: 8px">
                    <telerik:RadButton ID="rbCreateBatch" runat="server" Text="Create Batch" ToolTip="Create Batch"
                        TabIndex="2" ValidationGroup="vgRMIBatch" OnClientClicking="rbCreateBatch_OnClientClicking"
                        AutoPostBack="true">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:SqlDataSource ID="sdsRMIBatch" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="select
	rmih.rmi_hdr_id
	, ch.claim_ref
	, rmih.recipient_type
	, rmih.examiner_comments
	, rmih.rmi_auto_denial_date
FROM 
	request_more_info_hdrs rmih
	JOIn claim_hdrs ch ON (ch.clm_hdr_id = rmih.clm_hdr_id )
WHERE
	rmih.creation_date &lt; TRUNC(SYSDATE)
	and rmih.status ='NEW'
	AND rmih.rmi_bat_id IS NULL"></asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
