<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FindHaltNotes.aspx.vb" Inherits="Support_FindHaltNotes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmFindHaltNotes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmFindHaltNotes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpFindNotes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramFindHaltNotes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tbTabControl">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tbTabControl" LoadingPanelID="ralpFindNotes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCpyPlan" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rbGetNotes_onClientClicked(sender, args) {
                    var hfBillHdrID = "";
                    var rtbCheckNo = $find("<%= rtbCheckNo.ClientID %>").get_value().trim();
                    document.getElementById("<%= hfCheckBatID.ClientID %>").value = rtbCheckNo;
                    if (rtbCheckNo == "") {
                        alert("Please Enter Check Batch Number");
                        args.set_cancel(true);
                    }
                }


                function rgCopyRates_OnGridCreated(sender, args) {
                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                        browserWinWidth = window.innerWidth;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                        browserWinWidth = document.documentElement.clientWidth;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                        browserWinWidth = document.body.clientWidth;
                    }

                    var otherCtrolHt = 280;
                    var GridControlHt = (browserWinHeight - otherCtrolHt);
                    if (sender != null) {
                        var GridScrollArea = sender.GridDataDiv;
                        var GriddataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (GridControlHt > GriddataHeight) {
                            GridScrollArea.style.height = GriddataHeight + 17 + "px";
                        }
                        else {
                            GridScrollArea.style.height = GridControlHt + "px";
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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

            </script>
        </telerik:RadScriptBlock>
        <table id="tbTabControl" runat="server" width="100%">
            <tr>
                <td>
                    <asp:HiddenField ID="hfCheckBatID" runat="server" />
                </td>
                <td>
                    <table>
                        <tr>
                            <td style="padding-left: 60px">
                                <asp:Label ID="lblChkNo" runat="server" Text="Check Batch No :"></asp:Label>
                            </td>
                            <td style="padding: 5px">
                                <telerik:RadTextBox ID="rtbCheckNo" runat="server" Width="180px" TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="10">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbGetNotes" Width="120px" Text="Find Halt Notes" runat="server"
                                    TabIndex="2" AutoPostBack="true" OnClientClicking="rbGetNotes_onClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="2">
                    <telerik:RadGrid ID="rgCopyRates" runat="server" AllowAutomaticDeletes="True" Width="50%"
                        AutoGenerateColumns="false" DataSourceID="sdsFindHaltNotes" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowSorting="false" AllowFilteringByColumn="false">
                        <ValidationSettings ValidationGroup="vgFindHaltNotes" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgCopyRates_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView CommandItemDisplay="None" AllowSorting="true" Width="100%" AutoGenerateColumns="False"
                            AllowMultiColumnSorting="true" DataSourceID="sdsFindHaltNotes">
                            <Columns>
                                <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group" UniqueName="Group"
                                    FilterControlAltText="Filter grp_num column" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Wrap="false"
                                        Font-Bold="true" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="name" HeaderText="Name" UniqueName="name" FilterControlAltText="Filter name column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80%" Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80%" Wrap="false"
                                        Font-Bold="true" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:SqlDataSource ID="sdsFindHaltNotes" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
                                       gp.grp_id 
                                       , gp.grp_num
                                       , gp.name
                           From 
                                        groups gp
                           Where 
                                        grp_id IN ( 
	                                                        SELECT 
	                             	                               g.grp_id 
	                                                         FROM
                                                                       check_register 			cr
                                                                       JOIN bill_recon_check_register 	brcr 	ON 	( cr.chk_reg_id = brcr.chk_Reg_id )
                                                                       JOIN bill_reconciliation_hdrs 		brh 	ON 	( brcr.bil_rec_hdr_id = brh.bil_Rec_hdr_id )
                                                                       JOIN groups   			g 	ON 	( brh.grp_id = g.grp_id )
                                                                       JOIN notes   			n 	ON 	( g.grp_id = n.grp_id )
                                                                       JOIN notes_types  			nt 	ON 	( n.not_type_id = nt.not_type_id AND nt.not_action_type = 'HOLD' )
	                                                        WHERE
		                                                                    cr.chk_bat_id = :P_BATCH_ID
                                                                            AND TRUNC(SYSDATE) BETWEEN n.effective_date AND NVL(n.termination_date, TRUNC(SYSDATE)))">
            <SelectParameters>
                <asp:ControlParameter Name="P_BATCH_ID" ControlID="hfCheckBatID" PropertyName="Value"
                    DefaultValue="0" />
            </SelectParameters>
        </asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
