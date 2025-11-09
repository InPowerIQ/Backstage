<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InternalUserContactInfo.aspx.vb" Inherits="Support_InternalUserContactInfo" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmInternalUserContactInfo" runat="server">
        <div id="divInternalUserContactInfo" runat="server">
            <telerik:RadScriptManager ID="rsmInternalUserContactInfo" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpInternalUserContactInfo" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramInternalUserContactInfo" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblInternalUserContactInfo">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblInternalUserContactInfo" LoadingPanelID="ralpInternalUserContactInfo" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbInternalUserContactInfo" runat="server">
                <script type="text/javascript" language="javascript">

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }

                    //Redirect to WelcomeScreen.aspx
                    function RedirectToWelcomeScreen() {
                        var url = location.href;
                        var urlparts = url.split("/");
                        var refloc = '';
                        if (urlparts[2].substr(9, 1) == ":") {
                            refloc = "/" + urlparts[3];
                        }
                        window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                    }

                    function rgInternalUserContactInfo_OnGridCreated(sender, args) {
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
                        var otherCtrlHt = 200;
                        var decideHeight = (browserWinHeight - otherCtrlHt) * 1.1;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 0 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                        if ($find("<%= rgInternalUserContactInfo.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgInternalUserContactInfo.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;

                        }
                    }
                    // Resize the grid while resizing the window.
                    window.onresize = function () {
                        rgInternalUserContactInfo_OnGridCreated($find("<%= rgInternalUserContactInfo.ClientID %>"), '');
                    }
                </script>
            </telerik:RadScriptBlock>

            <table id="tblInternalUserContactInfo" runat="server" style="table-layout: fixed;">
                <tr>
                    <td>
                        <asp:CheckBox ID="cbIncludeAll" runat="server" Text="Include All" Checked="false" padding_top="100%" AutoPostBack="true" Style="vertical-align: top;" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgInternalUserContactInfo" runat="server" DataSourceID="sdsInternalUserContactInfo"
                            Width="680px" AllowSorting="true" AutoGenerateColumns="false"
                            PagerStyle-AlwaysVisible="true" PageSize="100" AllowPaging="true" AllowFilteringByColumn="false">
                            <ExportSettings OpenInNewWindow="true" ExportOnlyData="true" IgnorePaging="True"
                                FileName="InternalUserContactInfo" Pdf-DefaultFontFamily="Arial" Pdf-PageBottomMargin="0.5in"
                                Pdf-PageLeftMargin="0.5in" Pdf-PageRightMargin="0.5in" Pdf-PageTopMargin="0.4in">
                                <Pdf PageWidth="1650" PaperSize="A4" PageHeight="900" />
                            </ExportSettings>
                            <GroupingSettings CaseSensitive="false" />
                            <ClientSettings>
                                <ClientEvents OnGridCreated="rgInternalUserContactInfo_OnGridCreated" />
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" Width="100%" AllowSorting="true"
                                CommandItemDisplay="Top" DataSourceID="sdsInternalUserContactInfo">
                                <CommandItemTemplate>
                                    <div>
                                        <table id="tblIntUserContactInfo" runat="server" width="100%">
                                            <tr>
                                                <td align="left" style="width: 100%;">
                                                    <asp:Label ID="lblInternalUserContactInfo" Text="Internal User Contact Info - Exceptions" runat="server" />
                                                </td>
                                                <td align="right" width="70px" style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter" />
                                                </td>
                                                <td align="right" style="width: 63px; white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" Visible="true"
                                                        CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right">
                                                    <asp:ImageButton ID="ExportToExcelButton" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                        CommandName="ExportToExcelCommandName" ToolTip="Export to Excel" />
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </div>
                                </CommandItemTemplate>
                                <NoRecordsTemplate>
                                    <div style="text-align: left">
                                        No Records to display
                                    </div>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridBoundColumn DataField="username" FilterControlAltText="Filter username column"
                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" HeaderStyle-Width="120px"
                                        ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true"
                                        HeaderText="Username" SortExpression="username" UniqueName="username">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="email" FilterControlAltText="filter email column"
                                        FilterControlWidth="90%" CurrentFilterFunction="StartsWith" HeaderStyle-Width="120px" ItemStyle-HorizontalAlign="Left"
                                        HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" HeaderStyle-Font-Bold="true"
                                        HeaderText="Email ID" SortExpression="email" UniqueName="email">
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
            <asp:SqlDataSource ID="sdsInternalUserContactInfo" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand=" SELECT
	                                    pu.username		            username	
	                                    , UPPER(ci.info)			email
                                FROM
	                                    portal_users		        pu	
	                                    JOIN contact_info		    ci	ON ( pu.port_user_id = ci.port_user_id OR pu.pty_id = ci.pty_id )
	                                    JOIN contact_info_types	    cit	ON ( ci.inf_typ_id = cit.inf_typ_id )
                                WHERE
	                                    pu.internal_user = 'Y'
	                                    AND pu.active_flag = 'Y'	
	                                    AND TRUNC(SYSDATE) BETWEEN TRUNC(ci.effective_date) AND TRUNC(NVL(ci.termination_date, SYSDATE))
	                                    AND cit.inf_typ_code = 'EMAIL' 
                                        AND (
		                                    :P_INCLUDE_ALL_FLAG = 'Y' 
		                                    OR
		                                    (
		                                        :P_INCLUDE_ALL_FLAG = 'N' 
		                                        AND (
			                                        INSTR(UPPER(ci.info), 'VIVATURE.COM') = 0 AND  
                                                    INSTR(UPPER(ci.info), 'VOLOGIC.COM') = 0 AND
			                                        INSTR(UPPER(ci.info), 'KONGIQ.COM') = 0 
		                                        )
		                                    )
	                                    )
                                ORDER BY
                                        username ">
                <SelectParameters>
                    <asp:ControlParameter ControlID="cbIncludeAll" Name="P_INCLUDE_ALL_FLAG" PropertyName="checked" DbType="String" />
                </SelectParameters>
            </asp:SqlDataSource>
        </div>
    </form>
</body>
</html>
