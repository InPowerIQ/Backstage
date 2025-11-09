<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GenerateACHClaimFiles.aspx.vb" Inherits="MailRoom_GenerateACHClaimFiles" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formGenClaimACHFiles" runat="server">
    <telerik:RadScriptManager ID="rsmGenClaimACHFiles" runat="server" EnablePageMethods="true"
        AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsbgenerateACH" runat="server">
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

            function rgACHClaimTotal_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (sender.get_id() == "rgACHClaimTotal") {
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "120px";
                    }
                    if ($find("rgACHClaimTotal").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgACHClaimTotal").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }

            function rbGenACHClaim_OnClientClicking(sender, args) {
                var rgACHClaimTotalLength = $find("<%= rgACHClaimTotal.ClientID %>").get_masterTableView().get_dataItems().length;
                    if (rgACHClaimTotalLength == 0) {
                        alert("There is no ACH claims to generate ACH Claim Files.");
                         args.set_cancel(true);
                    }
                    else if (rgACHClaimTotalLength > 0) {
                         var res = confirm("Are you sure you want to generate ACH Claim Files ?");
                         if (res == false)
                            args.set_cancel(true);
                    }
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpGenerateACHClaim" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramGenerateACHClaim" runat="server" >
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblGenerateACHClaim">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGenerateACHClaim" LoadingPanelID="ralpGenerateACHClaim" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblGenerateACHClaim" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgACHClaimTotal" runat="server" Width="100%" AllowFilteringByColumn="false"
                        DataSourceID="sdsACHClaimTotal" AllowSorting="true">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgACHClaimTotal_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" DataSourceID="sdsACHClaimTotal" DataKeyNames="ach_entity_id, ach_origin_id, ach_origin_name"
                            AllowMultiColumnSorting="true">
                            <Columns>
                                <telerik:GridBoundColumn DataField="ach_entity_id" HeaderText="ACH Entity ID" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="5%" ItemStyle-Width="5%"
                                    HeaderStyle-Font-Bold="true" Visible="false" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ach_entity_code" HeaderText="ACH Entity" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="20%" ItemStyle-Width="20%"
                                    FilterControlWidth="70%" HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ach_origin_name" HeaderText="Origin Name" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="30%" ItemStyle-Width="30%"
                                    FilterControlWidth="80%" HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="ach_origin_id" HeaderText="Origin ID" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="10%" ItemStyle-Width="10%"
                                    FilterControlWidth="50%" HeaderStyle-Font-Bold="true" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="EqualTo" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="db_amount" HeaderText="Debit Total" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="20%" ItemStyle-Width="20%"
                                    FilterControlWidth="70%" HeaderStyle-Font-Bold="true" DataFormatString="{0:n2}"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="cr_amount" HeaderText="Credit Total" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Width="20%" ItemStyle-Width="20%"
                                    FilterControlWidth="70%" HeaderStyle-Font-Bold="true" DataFormatString="{0:n2}"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" ItemStyle-VerticalAlign="Top">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsACHClaimTotal" runat="server" ProviderName="System.Data.OracleClient">
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="100%">
                        <tr>
                            <td align="Center" style="width: 100%">
                                <telerik:RadButton ID="rbGenACHClaim" runat="server" OnClientClicking="rbGenACHClaim_OnClientClicking" Text="Generate ACH Claim Files">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>