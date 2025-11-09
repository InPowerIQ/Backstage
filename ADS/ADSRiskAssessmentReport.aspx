<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ADSRiskAssessmentReport.aspx.vb"
    Inherits="ADS_ADSRiskAssessmentReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCarrierPayment" runat="server" EnablePageMethods="true">
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramARQueue" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbADReport" runat="server">
            <script type="text/javascript">
                var browserWinHeight;

                function pageLoad(sender, args) {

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
                    rgGroups_OnGridCreated();
                }

                function rgGroups_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%=rgGroups.ClientID %>").GridDataDiv;
                    var Hgt = browserWinHeight * 0.7;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgGroups.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (Hgt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgGroups.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgGroups.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = Hgt + "px";
                            $find("<%= rgGroups.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgGroups.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgGroups.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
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

                function rpbGroups_OnClientItemExpand(sender, args) {
                    rescheBarIsExpanded = true;
                }

                function RestrictEnterKey(sender, args) {
                    if (args.get_keyCode() == 10 || args.get_keyCode() == 13) {
                        args.set_cancel(true);
                    }
                }

                function rbEmailRpt_OnClientClicking(sender, args) {

                    if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select From Date");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= rdpToDate.ClientID %>").get_selectedDate() == null) {
                        alert("Please select To Date ");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= rtbEmailAddr.ClientID%>").get_value() == "") {
                        alert("Please enter Email Address");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select atleast one group");
                        args.set_cancel(true);
                        return false;
                    }
                }                                                               
            </script>
        </telerik:RadScriptBlock>
        <table id="tblADSReport" runat="server">
            <tr>
                <td style="padding-top: 5px;">
                    <table id="tblRunRpt" cellpadding="0" cellspacing="0">
                        <tr>
                            <td valign="top" >
                                <asp:Label ID="lblFromDate" runat="server" Text="Report From Date : "></asp:Label>
                                &nbsp;
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy"
                                    Calendar-ShowRowHeaders="false">
                                    <DateInput ID="DIFrmDate" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblErrmsgFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                            <td valign="top" >
                                <asp:Label ID="lblToDate" runat="server" Text="Report To Date : "></asp:Label>
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" DateInput-DateFormat="MM-dd-yyyy"
                                    Calendar-ShowRowHeaders="false">
                                    <DateInput ID="DateInput2" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblErrmsgTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:CompareValidator ID="cvFromTo" runat="server" Type="Date" ControlToValidate="rdpToDate"
                                    ControlToCompare="rdpFromDate" Operator="GreaterThanEqual" ErrorMessage="<br/>&nbsp; &nbsp; &nbsp;  &nbsp;To Date should be greater<br/>&nbsp; &nbsp; &nbsp;&nbsp; than From Date"
                                    ForeColor="Red" ValidationGroup="vgDateRange" Display="Dynamic" Font-Bold="false"
                                    Font-Size="8pt" Font-Names="Verdana">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" >
                                <asp:Label ID="lblEmailAddr" runat="server" Text="Email Address : "></asp:Label>
                                &nbsp;
                                <telerik:RadTextBox ID="rtbEmailAddr" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="3" Width="317px">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblEAddr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                            <td align="left" colspan="2" style="padding-left: 5px;">
                                <asp:Label ID="lblInfo" runat="server" ForeColor="blue" Text="Please Use comma to add multiple Email ID(s) "></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr style="padding-top: 15px;">
                <td>
                    <table id="tblCommnts" cellpadding="0" cellspacing="0">
                        <tr>
                            <td valign="middle">
                                <telerik:RadButton ID="rbEmailRpt" Text="Email Report" runat="server" TabIndex="4"
                                    AutoPostBack="true" OnClientClicking="rbEmailRpt_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td align="center" colspan="4">
                    <asp:Label ID="lblErrmsg" runat="server" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgGroups" runat="server" DataSourceID="sdsGroups" AutoGenerateColumns="False"
                        AllowMultiRowSelection="True" AllowSorting="True" AllowFilteringByColumn="True"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="false" />
                            <ClientEvents OnGridCreated="rgGroups_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView DataKeyNames="grp_id" AllowFilteringByColumn="true">
                            <NoRecordsTemplate>
                                <div style="text-align: center">
                                    There are no records to display
                                </div>
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn>
                                    <ItemStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <HeaderStyle Width="35px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="Name" HeaderText="Group" AllowSorting="true"
                                    SortExpression="Name" HeaderStyle-HorizontalAlign="Center" FilterControlAltText="Filter Name column"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="GroupName"
                                    FilterControlWidth="60%" CurrentFilterFunction="StartsWith" AllowFiltering="true"
                                    AutoPostBackOnFilter="true">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group#" AllowSorting="true"
                                    SortExpression="grp_num" HeaderStyle-HorizontalAlign="Center" UniqueName="grp_num"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" FilterControlAltText="Filter grp_num column"
                                    CurrentFilterFunction="StartsWith" AllowFiltering="true" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True"></HeaderStyle>
                                    <ItemStyle HorizontalAlign="Left"></ItemStyle>
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="class_code" FilterControlAltText="Filter Class_Code column" HeaderText="Class"
                                    ReadOnly="True" SortExpression="class_code" UniqueName="Class_Code">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="acc_mgr_name" FilterControlAltText="Filter Class_Code column" HeaderText="Account Manager"
                                    ReadOnly="True" SortExpression="acc_mgr_name" UniqueName="acc_mgr_name">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsGroups" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
                g.name
                , g.grp_num
                , gac.class_code
                , ( ou.first_name || ' ' || ou.last_name )               acc_mgr_name
                , gac.grp_id
FROM 
                ads_analysis_group_info      gac
                JOIN groups                  g     ON  ( gac.grp_id = g.grp_id )
                JOIN group_amd_billing_info  gabi  ON  ( g.grp_id = gabi.grp_id) 
                JOIN organization_users      ou    ON  ( gabi.acc_mgr_org_usr_id = ou.org_usr_id )
ORDER BY
                1, 2, 3, 4"></asp:SqlDataSource>
                </td>
                <td>
                    <asp:HiddenField ID="hfGrpid" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
