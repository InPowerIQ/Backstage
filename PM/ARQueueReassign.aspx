<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ARQueueReassign.aspx.vb"
    Inherits="PM_ARQueueReassign" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmReassign" runat="server">
    <telerik:RadScriptManager ID="rsmARQueueReassign" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpARQueueReassign" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramARQueueReassign" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblARQueueReassign">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblARQueueReassign" LoadingPanelID="ralpARQueueReassign" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbClaimHold" runat="server">
            <script type="text/javascript" language="javascript">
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
                    rgARQueueReassign_OnGridCreated();

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rgARQueueReassign_OnGridCreated(sender, args) {

                    var scrollArea = $find("<%= rgARQueueReassign.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.7;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgARQueueReassign.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgARQueueReassign.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgARQueueReassign.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgARQueueReassign.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgARQueueReassign.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        if ($find("<%= rgARQueueReassign.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgARQueueReassign.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }

                    }
                }

                function rcbUsers_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {

                        $find("<%= rcbAssignUser.clientID %>").clearSelection();
                    }
                }

                function rcbAssignUser_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rcbUsers.clientID %>").get_value() == "") {
                        alert("Please select User");
                        args.set_cancel(true);
                        return false;
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rbMultiTransaction_OnClientClicking(sender, args) {
                    var transactionID = "";
                    var transLength = $find("<%= rgARQueueReassign.ClientID %>").get_masterTableView().get_selectedItems().length;
                    if (transLength > 0) {
                        transactionID = "'" + $find("<%= rgARQueueReassign.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id") + "'";
                        for (var item = 1; item < transLength; item++) {
                            transactionID = transactionID + ", '" + $find("<%= rgARQueueReassign.ClientID %>").get_masterTableView().get_selectedItems()[item].getDataKeyValue("pm_ar_queue_txn_id") + "'";
                        }
                    }
                    document.getElementById("<%= hfSelectedTransaction.ClientID %>").value = transactionID;

                    if ($find("<%= rcbUsers.clientID %>").get_value() == "") {
                        alert("Please select User.");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= rcbAssignUser.clientID %>").get_value() == "") {
                        alert("Please select Assign To User.");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= rcbUsers.clientID %>").get_value() == $find("<%= rcbAssignUser.clientID %>").get_value()) {
                        alert("Please select other assign to user.");
                        args.set_cancel(true);
                        return false;
                    }

                    if (document.getElementById("<%= hfSelectedTransaction.ClientID %>").value == "") {
                        alert("Please select AR Transaction(s)");
                        args.set_cancel(true);
                        return false;
                    }

                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblARQueueReassign" runat="server" style="table-layout: fixed;" width="100%">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblUser" runat="server" Text="User:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbUsers" runat="server" DataSourceID="sdsUserFilter" DataValueField="org_usr_id"
                                    DataTextField="username" Width="170px" AutoPostBack="true" ChangeTextOnKeyBoardNavigation="true"
                                    TabIndex="1" OnClientKeyPressing="OnClientKeyPressing" HighlightTemplatedItems="true"
                                    EmptyMessage="Select" EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbUsers_OnClientSelectedIndexChanged"
                                    MarkFirstMatch="true" Filter="StartsWith">
                                </telerik:RadComboBox>
                            </td>
                            <td width="100px">
                            </td>
                            <td>
                                <asp:Label ID="lblAssignUser" runat="server" Text="Assign To"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbAssignUser" runat="server" DataSourceID="sdsAssignUserFilter"
                                    ChangeTextOnKeyBoardNavigation="true" DataValueField="org_usr_id" DataTextField="username"
                                    Width="170px" AppendDataBoundItems="false" OnClientKeyPressing="OnClientKeyPressing"
                                    TabIndex="2" HighlightTemplatedItems="true" EmptyMessage="Select" EnableLoadOnDemand="true"
                                    MarkFirstMatch="true" Filter="StartsWith">
                                </telerik:RadComboBox>
                            </td>
                            <td width="5px">
                            </td>
                            <td>
                                <telerik:RadButton ID="rbMultiTransaction" runat="server" Text="Assign" AutoPostBack="True"
                                    TabIndex="32" ToolTip="Assign" OnClientClicking="rbMultiTransaction_OnClientClicking"
                                    BorderColor="Black">
                                </telerik:RadButton>
                            </td>
                            <td style="padding-right: 15px" align="right">
                                <telerik:RadButton ID="rbClearFilter" runat="server" Text="Clear Filter">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgARQueueReassign" runat="server" GridLines="None" HeaderStyle-HorizontalAlign="Center"
                        AllowFilteringByColumn="true" PagerStyle-AlwaysVisible="true" AllowSorting="true"
                        PageSize="10" AllowPaging="True" Width="100%" DataSourceID="sdsARQueueReassign"
                        ShowFooter="true" EnableLinqExpressions="false" AllowMultiRowSelection="true">
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <ClientEvents OnGridCreated="rgARQueueReassign_OnGridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <PagerStyle Mode="NextPrevNumericAndAdvanced" />
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="none" CommandItemSettings-AddNewRecordText=""
                            AllowMultiColumnSorting="true" EditMode="InPlace" ClientDataKeyNames="pm_ar_queue_txn_id"
                            AllowPaging="true" Width="100%" DataSourceID="sdsARQueueReassign" DataKeyNames="pm_ar_queue_txn_id"
                            AllowFilteringByColumn="true">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td align="left" width="95%" style="white-space: nowrap">
                                            &nbsp;
                                            <asp:Label ID="lblArTrans" runat="server" Text="AR Queue" />
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn>
                                    <HeaderStyle HorizontalAlign="center" Width="30px" />
                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridTemplateColumn DataField="application_name" FilterControlAltText="Filter application_name column"
                                    HeaderText="Application" SortExpression="application_name" AutoPostBackOnFilter="true"
                                    FilterControlWidth="60%" UniqueName="application_name" AllowFiltering="true"
                                    CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblClaimSource" runat="server" SkinID="NoBold" Text='<%# Eval("application_name") %>'></asp:Label></ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="90px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Category" FilterControlAltText="Filter Category column"
                                    HeaderText="Category" SortExpression="Category" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                    UniqueName="Category" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblCategory" runat="server" SkinID="NoBold" Text='<%# Eval("Category") %>'></asp:Label></ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="105px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="105px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AR_Age" FilterControlAltText="Filter AR_Age column"
                                    HeaderText="AR Age" SortExpression="AR_Age" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                    Aggregate="Custom" FooterAggregateFormatString="Total : " FooterStyle-HorizontalAlign="Right"
                                    FooterStyle-Font-Bold="true" FooterStyle-VerticalAlign="Top" FooterStyle-BackColor="Yellow"
                                    UniqueName="AR_Age" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                    <ItemTemplate>
                                        <asp:Label ID="lblARAge" runat="server" SkinID="NoBold" Text='<%# Eval("AR_Age") %>'></asp:Label></ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Width="70px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" Width="70px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AR_Balance" FilterControlAltText="Filter AR_Balance column"
                                    HeaderText="AR Balance" SortExpression="AR_Balance" AutoPostBackOnFilter="true"
                                    FooterStyle-VerticalAlign="Top" Aggregate="Sum" FooterAggregateFormatString="{0:n2}"
                                    FooterStyle-HorizontalAlign="Right" FooterStyle-BackColor="Yellow" FilterControlWidth="60%"
                                    UniqueName="AR_Balance" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                    <ItemTemplate>
                                        <asp:Label ID="lblARBal" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AR_Balance")) %>'></asp:Label></ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Width="80px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ClaimCount" FilterControlAltText="Filter ClaimCount column"
                                    HeaderText="Claim Count" SortExpression="ClaimCount" AutoPostBackOnFilter="true"
                                    Aggregate="Sum" FooterAggregateFormatString="{0}" FooterStyle-BackColor="Yellow"
                                    FooterStyle-HorizontalAlign="Right" FooterStyle-VerticalAlign="Top" FilterControlWidth="65%"
                                    UniqueName="ClaimCount" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                    <ItemTemplate>
                                        <asp:Label ID="lblclaimCount" runat="server" SkinID="NoBold" Text='<%# Eval("ClaimCount") %>'></asp:Label></ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Width="70px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="studentname" FilterControlAltText="Filter studentname column"
                                    HeaderText="Student Name" SortExpression="studentname" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" UniqueName="studentname" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblStuName" runat="server" SkinID="NoBold" Text='<%# Eval("studentname") %>'></asp:Label></ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="170px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="170px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="pricarriername" FilterControlAltText="Filter pricarriername column"
                                    HeaderText="Carrier Name" SortExpression="pricarriername" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" UniqueName="pricarriername" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblcarrName" runat="server" SkinID="NoBold" Text='<%# Eval("pricarriername") %>'></asp:Label></ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="200px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="schoolname" FilterControlAltText="Filter schoolname column"
                                    HeaderText="School Name" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                    SortExpression="schoolname" UniqueName="schoolname" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblSclName" runat="server" SkinID="NoBold" Text='<%# Eval("schoolname") %>'></asp:Label></ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="200px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Followup_date" FilterControlAltText="Filter Followup_date column"
                                    HeaderText="Followup Date" UniqueName="Followup_date" AutoPostBackOnFilter="true" DataType="System.DateTime"
                                    SortExpression="Followup_date" FilterControlWidth="75%" AllowFiltering="true"
                                    CurrentFilterFunction="EqualTo">
                                    <ItemTemplate>
                                        <asp:Label ID="lblFollowDate" runat="server" Text='<%# Eval("Followup_date","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold">  </asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="100px"
                                        Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top"
                                        Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="User Completed?" DataField="usercompleteFlag"
                                    AutoPostBackOnFilter="true" SortExpression="usercompleteFlag" FilterControlAltText="Filter usercompleteFlag column"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="60%" UniqueName="usercompleteFlag"
                                    AllowFiltering="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbUsercompleteFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("usercompleteFlag").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbUsercompleteFlag_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbUserComFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbUsercompleteFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("usercompleteFlag", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("usercompleteFlag", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbUserComplte" runat="server" Enabled="false" Checked='<%# IIF(Eval("usercompleteFlag")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbUserComplte" runat="server" Enabled="false" Checked='<%# IIF(Eval("usercompleteFlag")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbUserComplte" runat="server" />
                                    </InsertItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="80px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="AR Ref#" DataField="pm_ar_queue_txn_id" AutoPostBackOnFilter="true"
                                    SortExpression="pm_ar_queue_txn_id" FilterControlAltText="Filter pm_ar_queue_txn_id column"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="60%" UniqueName="pm_ar_queue_txn_id"
                                    AllowFiltering="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblArRefnum" runat="server" SkinID="NoBold" Text='<%# Eval("pm_ar_queue_txn_id") %>'></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditRefNum" runat="server" SkinID="NoBold" Text='<%# Eval("pm_ar_queue_txn_id") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Width="100px"
                                        Wrap="true" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsARQueueReassign" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
                ROUND(TRUNC(SYSDATE) - paqt.followup_date)                                      ar_age
                , paqt.ar_balance
                , paqt.open_claims                                                                ClaimCount
                , pty.name || ' ' || pty.suffix || ', ' || pty.first_name || ' ' || pty.middle_initial                                           studentname
                , sii.stu_id      
                , g.name                                                                          schoolname
                , NVL(pic.vivature_payer_desc, ic.carrier_name) 					              pricarriername
                , paqt.followup_date                                      Followup_date  
                , DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', 'ATHLETIC', paqt.application_name )           application_name
                , pac.description                                                                 Category
                , paqt.stu_ins_info_id 
                , ou.username                                                                     Owner
                , stu.grp_id
                , paqt.org_usr_id
                , paqt.pm_ar_cat_id
                , paqt.application_name                                                           claimsource
                , paqt.UTAB_completed_flag                                                        usercompleteFlag
                , paqt.pm_ar_queue_txn_id 
       FROM
              pm_ar_queue_txns                      paqt
              JOIN student_insurance_info           sii         ON      ( sii.stu_ins_info_id = paqt.stu_ins_info_id )  
              JOIN students                         stu         ON      ( stu.stu_id = sii.stu_id)
              JOIN pm_ar_categories                 pac         ON      ( pac.pm_ar_cat_id = paqt.pm_ar_cat_id)
              JOIN groups                           g           ON      ( stu.grp_id = g.grp_id )
              JOIN organization_users               ou          ON      ( paqt.org_usr_id = ou.org_usr_id )
              JOIN parties                          pty         ON      ( stu.pty_id = pty.pty_id )
              LEFT JOIN insurance_carriers	        ic 		    ON	    ( sii.ins_car_id = ic.ins_car_id )
              LEFT JOIN pm_insurance_carriers	    pic 	    ON	    ( sii.pm_ins_car_id = pic.pm_ins_car_id )
    WHERE
		    paqt.ar_resp_id IS NULL                                          
            AND paqt.system_closed_flag = 'N'
		    AND pac.sys_defined_flag = 'N'
            AND (paqt.org_usr_id = :P_USER_ID )
ORDER BY 
        1 DESC, 2 DESC, 3 DESC, 4
 ">
                        <SelectParameters>
                            <asp:ControlParameter Name="P_USER_ID" ControlID="rcbUsers" DefaultValue="" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsUserFilter" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	                                    ou.username username
	                                    , ou.org_usr_id
                                    FROM   
                                          organization_users ou
                                    WHERE
	                                    ou.org_usr_id IN (
		                                    SELECT
			                                    t.org_usr_id
		                                    FROM
			                                    pm_ar_queue_txns	t
		                                    WHERE
			                                    t.ar_resp_id IS NULL
			                                    AND t.system_closed_flag = 'N'
		                                    )
	                                    OR ou.username IN user
                                    ORDER BY
                                          ou.username ">
                        <%--<SelectParameters>
                            <asp:Parameter Name="P_USER_NAME" Type="String" />
                        </SelectParameters>--%>
                    </asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsAssignUserFilter" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
                                          ou.username username
                                          , ou.org_usr_id
                                    FROM   
                                          organization_users ou
                                    WHERE
                                                    ou.active_flag = 'Y'
                                                    AND ou.org_usr_id &lt;&gt; :P_USER_ID 
                                                            AND TRUNC(SYSDATE) BETWEEN ou.effective_date AND NVL(ou.termination_date, TRUNC(SYSDATE) )
                                                    AND
                                        (
                                                      ou.username =  'ECS'
                                                               OR EXISTS (
                                                                    SELECT
                                                                            1
                                                                    FROM 
                                                                            amd_routing_rules  arr
                                                                    WHERE
                                                                            arr.org_usr_id = ou.org_usr_id
                                                                            AND arr.ar_user_flag = 'Y' 
                                                                        )
                                       )
                                    ORDER BY
                                          ou.username">
                        <SelectParameters>
                            <asp:ControlParameter Name="P_USER_ID" ControlID="rcbUsers" DefaultValue="0" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfSelectedTransaction" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
