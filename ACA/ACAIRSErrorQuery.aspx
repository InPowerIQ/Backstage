<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACAIRSErrorQuery.aspx.vb"
    Inherits="ACA_ACAIRSErrorQuery" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmASAIRSErr" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpASAIRSErr" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmASAIRSErr" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramASAIRSErr" runat="server">
          <ClientEvents OnRequestStart ="OnRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblACAIRSErr">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblACAIRSErr" LoadingPanelID="ralpASAIRSErr" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbASAIRSErr" runat="server">
            <script type="text/javascript">
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function ACAIRSErr_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgIRSErr_OnGridCreated(sender, args) {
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

                    var decidedHt = browserWinHeight * 0.7;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function LinkOnClick(description, index) {
                    var rgIRSErr = $find("<%= rgIRSErr.ClientID %>");
                   // $find("rgIRSErr").get_masterTableView().get_dataItems()[index].set_selected(true);
                    $find("<%= rgIRSErr.ClientID %>").get_masterTableView().selectItem(index);
                    var rwIRSErrorQuery = $find("<%= rwIRSErrorQuery.ClientID %>");
                    document.getElementById(rwIRSErrorQuery.get_id() + "_C_lblErrorDesc").innerHTML = description;
                    rwIRSErrorQuery.show();
                }
                function rgIRSErr_OnGridCreated(sender, args) {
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

                    var decidedHt = browserWinHeight * 0.75;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            sender.GridHeaderDiv.style.marginRight = "17px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function OnRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("imgExpExcel") >= 0)) {
                        args.set_enableAjax(false);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblACAIRSErr" runat="server" style="table-layout: fixed;" width="100%" cellpadding="0" cellspacing="0">
            <tr>
                <td>
                    <table cellpadding="0" cellspacing="0">
                        <tr>
                            <td style="width: 90px" height="30px" valign="top">
                                <asp:Label ID="lblYear" runat="server" Text="Select Year :"></asp:Label>
                            </td>
                            <td valign="top" style="width: 120px">
                                <telerik:RadComboBox ID="rcbYear" runat="server" AppendDataBoundItems="true" MarkFirstMatch="true"
                                    EmptyMessage="Select" EnableLoadOnDemand="true" DataSourceID="sdsYear" DataTextField="year"
                                    TabIndex="1" DataValueField="aca_rep_year_id" Width="110px" Filter="StartsWith"
                                    OnClientKeyPressing="ACAIRSErr_OnClientKeyPressing" AutoPostBack="true">
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgIRSErr" runat="server" DataSourceID="sdsIRSErr" AllowFilteringByColumn="false"
                        AllowSorting="True" Width="100%" AllowPaging="true" PageSize="16">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgIRSErr_OnGridCreated" />
                        </ClientSettings>
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="top" AllowMultiColumnSorting="true"
                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top">
                            <CommandItemSettings RefreshText="" />
                             <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                        </td>
                                        <td align="right" style="width: 85%; white-space: nowrap;">
                                         
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                         <td align="right" width="20px" style="white-space: nowrap;">
                                              <asp:ImageButton ID="imgExpExcel" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                ToolTip="Export to Excel" Width="18px" Height="18px" OnClick ="imgExpExcel_OnClick" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn HeaderText="Form" DataField="form_type" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="70px"
                                    UniqueName="form_type" SortExpression="form_type" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Grp Num" DataField="grp_num" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                    UniqueName="grp_num" SortExpression="grp_num" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Group Name" DataField="grp_name" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="200px"
                                    UniqueName="grp_name" SortExpression="grp_name" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Employer Name" DataField="employer_name" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="200px"
                                    UniqueName="employer_name" SortExpression="employer_name" FilterControlWidth="80%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="EIN" DataField="ein" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                    UniqueName="ein" SortExpression="ein" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Employee Name" DataField="emp_name" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="200px"
                                    UniqueName="emp_name" SortExpression="emp_name" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="SSN" DataField="emp_ssn" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                    UniqueName="emp_ssn" SortExpression="emp_ssn" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn HeaderText="Ack File Name" DataField="ack_filename" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="170px"
                                    UniqueName="ack_filename" SortExpression="ack_filename" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                 <telerik:GridBoundColumn HeaderText="Error Code" DataField="error_code" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="110px"
                                    UniqueName="error_code" SortExpression="error_code" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn HeaderText="Description"  HeaderStyle-Width="300px" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Font-Bold="false" ItemStyle-Wrap="false">
                                       <ItemTemplate>
                                           <asp:LinkButton ID="lnkDescription" runat="server" Text='<%# Eval("Description") %>' ></asp:LinkButton>
                                       </ItemTemplate>
                                   </telerik:GridTemplateColumn>
                                <%--<telerik:GridHyperLinkColumn HeaderText="Description"  DataTextField="description" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="500px" DataType="System.String" 
                                    ItemStyle-Font-Bold="false" ItemStyle-ForeColor="Blue" 
                                    UniqueName="description" SortExpression="description" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true"></telerik:GridHyperLinkColumn>--%>
                                 <%--<telerik:GridBoundColumn HeaderText="Description" DataField="description" HeaderStyle-Font-Bold="true"
                                    ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="500px"
                                    UniqueName="description" SortExpression="description" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridBoundColumn>--%>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
            <td>
                <telerik:RadWindow ID="rwIRSErrorQuery" runat="server" ReloadOnShow="true" VisibleStatusbar="false" Behaviors="Move,Close" Width="410px"
                    Height="250px" EnableShadow="true" KeepInScreenBounds="true" Modal="true">
                    <ContentTemplate>
                        <table id="tblIRSErrorQuery" runat="server">
                            <tr>
                                <td>                                    
                                    <asp:Label ID="lblErrorDesc" runat="server" SkinID="NoBold" Text="test"></asp:Label>
                                </td>
                            </tr>
                        </table>                       
                    </ContentTemplate>
                </telerik:RadWindow>        
            </td>
            </tr>
        </table>
        <asp:SqlDataSource ID="sdsIRSErr" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT 
          '1094B' form_type
          , grp.grp_num
          , grp.name      grp_name
          , ari.employer_name
          , ari.ein
          , '' emp_name
          , '' emp_ssn
          , auib.irs_ack_filename   ack_filename
	, aiec.error_code
	, aiec.description
FROM
          aca_1094b aca_94b
         JOIN aca_reporting_info      ari ON (ari.aca_rep_info_id = aca_94b.aca_rep_info_id)
                  JOIN groups                       grp ON (grp.grp_id = ari.grp_id)
	JOIN aca_irs_return_errors	aire	 ON (aire.aca_1094b_id = aca_94b.aca_1094b_id )
	JOIN aca_irs_error_codes	aiec	ON (aiec.aca_irs_err_code_id = aire.aca_irs_err_code_id)
     JOIN aca_upload_irs_batches     auib    ON (auib.aca_upl_irs_bch_id = aca_94b.last_aca_upl_irs_bch_id)
WHERE
          aca_94b.status = 'IRS_ERROR'
          AND aca_94b.aca_rep_year_id = :P_ACA_REP_YEAR_ID
UNION
SELECT 
          '1094C' form_type
          , grp.grp_num
          , grp.name      grp_name
          , ari.employer_name
          , ari.ein
          , '' emp_name
          , '' emp_ssn   
          , auib.irs_ack_filename   ack_filename
	, aiec.error_code
	, aiec.description
FROM
          aca_1094c_part1_2 aca_94c
         JOIN aca_reporting_info      ari ON (ari.aca_rep_info_id = aca_94c.aca_rep_info_id)
                  JOIN groups                       grp ON (grp.grp_id = ari.grp_id)
	JOIN aca_irs_return_errors	aire	 ON (aire.ACA_1094C_PART1_2_ID = aca_94c.ACA_1094C_PART1_2_ID )
	JOIN aca_irs_error_codes	aiec	ON (aiec.aca_irs_err_code_id = aire.aca_irs_err_code_id)
     JOIN aca_upload_irs_batches     auib    ON (auib.aca_upl_irs_bch_id = aca_94c.last_aca_upl_irs_bch_id)
WHERE
          aca_94c.status = 'IRS_ERROR'
          AND aca_94c.aca_rep_year_id = :P_ACA_REP_YEAR_ID
UNION
SELECT 
          '1095B' form_type
          , grp.grp_num
          , grp.name      grp_name
          , ari.employer_name
          , ari.ein
          , aca_95b.RESP_IND_LAST_NAME || ', ' || aca_95b.RESP_IND_FIRST_NAME || NVL2(aca_95b.resp_ind_middle_initial, ' ' || aca_95b.resp_ind_middle_initial, NULL)       emp_name
          , aca_95b.resp_ind_ssn       emp_ssn
          , auib.irs_ack_filename   ack_filename
	, aiec.error_code
	, aiec.description
FROM
          aca_1095b_part1_2_3         aca_95b
         JOIN aca_reporting_info      ari ON (ari.aca_rep_info_id = aca_95b.aca_rep_info_id)
                  JOIN groups                       grp ON (grp.grp_id = ari.grp_id)
JOIN aca_irs_return_errors	aire	 ON (aire.ACA_1095B_PART_1_2_3_ID = aca_95b.ACA_1095B_PART_1_2_3_ID )
	JOIN aca_irs_error_codes	aiec	ON (aiec.aca_irs_err_code_id = aire.aca_irs_err_code_id)
     JOIN aca_upload_irs_batches     auib    ON (auib.aca_upl_irs_bch_id = aca_95b.last_aca_upl_irs_bch_id)
WHERE
          aca_95b.status = 'IRS_ERROR'
          AND aca_95b.aca_rep_year_id = :P_ACA_REP_YEAR_ID
UNION
SELECT 
          '1095C' form_type
          , grp.grp_num
          , grp.name      grp_name
          , ari.employer_name
          , ari.ein
          , aca_95c.employee_last_name || ', ' || aca_95c.employee_first_name || NVL2(aca_95c.employee_middle_initial, ' ' || aca_95c.employee_middle_initial, NULL)  emp_name
          , aca_95c.emp_ssn             emp_ssn
          , auib.irs_ack_filename   ack_filename
	, aiec.error_code
	, aiec.description
FROM
          aca_1095c_part1 aca_95c
         JOIN aca_reporting_info      ari ON (ari.aca_rep_info_id = aca_95c.aca_rep_info_id)
                  JOIN groups                       grp ON (grp.grp_id = ari.grp_id)
JOIN aca_irs_return_errors	aire	 ON (aire.ACA_1095C_PART1_ID = aca_95c.ACA_1095C_PART1_ID )
	JOIN aca_irs_error_codes	aiec	ON (aiec.aca_irs_err_code_id = aire.aca_irs_err_code_id)
    JOIN aca_upload_irs_batches     auib    ON (auib.aca_upl_irs_bch_id = aca_95c.last_aca_upl_irs_bch_id)
WHERE
          aca_95c.status = 'IRS_ERROR'
          AND aca_95c.aca_rep_year_id = :P_ACA_REP_YEAR_ID
">
            <SelectParameters>
                <asp:ControlParameter ControlID="rcbYear" Name="P_ACA_REP_YEAR_ID" DefaultValue="0" />
            </SelectParameters>
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsYear" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT 
                                report_year      year
                                , aca_rep_year_id
                            FROM
                                aca_reporting_year
                            ORDER BY year desc"></asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
