<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UnmatchedERA.aspx.vb" Inherits="PM_UnmatchedERA" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        #rgUnmatchedERA .rgExpand
        {
            background-color: transparent !important;
            border-color: transparent !important;
        }
        
        #rgUnmatchedERA .rgCollapse
        {
            background-color: transparent !important;
            border-color: transparent !important;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmUnMatchedERA" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUnMatchedERA" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramUnMatchedERA" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUnMatchedERA">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUnMatchedERA" LoadingPanelID="ralpUnMatchedERA" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbApproveInvoice" runat="server">
            <script type="text/javascript">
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

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgUnmatchedERA_OnGridCreated(sender, args) {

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

                function onRequestStart(sender, args) {

                    if (args.get_eventTarget().indexOf("lnkPreview") >= 0)
                        args.set_enableAjax(false);
                }

                function lnkShowHideFilter_OnClientClick(sender) {
                    if ($find("<%= rdpFromDate.ClientID%>").get_selectedDate() == null || $find("<%= rdpToDate.ClientID%>").get_selectedDate() == null) {
                        alert("Please select From Date and To Date");
                        return false;
                    }
                }

                function btnPreview_OnClientClick(sender, GroupIndex, PayeeName) {
                    var rgUnmatchedERA = $find("<%=rgUnmatchedERA.ClientID %>").get_masterTableView();
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function rbMatched_OnClientClicking(sender, args) {
                    var rgUnmatchedERA = $find("<%= rgUnmatchedERA.ClientID %>");
                    var RowIndex = sender.get_element().attributes["index"].value
                    rgUnmatchedERA.get_masterTableView().clearSelectedItems();
                    rgUnmatchedERA.get_masterTableView().get_dataItems()[RowIndex].set_selected(true);
                    var GrpIDdataKey = rgUnmatchedERA.get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpID");
                    if (GrpIDdataKey == "") {
                        if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                            alert("Please select Group");
                            args.set_cancel(true);
                        }
                        else {
                            var res = confirm("This process can not be reverted. Are you sure you want to change this ERA as 'MATCHED'?");
                            if (res == false) {
                                args.set_cancel(true);
                            }
                        }
                    }
                    else {
                        var res = confirm("This process can not be reverted. Are you sure you want to change this ERA as 'MATCHED'?");
                        if (res == false) {
                            args.set_cancel(true);
                        }
                        else {
                            document.getElementById("<%= hfGrpID.ClientID %>").value = rgUnmatchedERA.get_masterTableView().get_selectedItems()[0].getDataKeyValue("GrpID");
                        }
                    }
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroup_OnClientSelectedIndexChanging(sender, args) {
                    if (args.get_item() != null) {
                        args.get_item().set_text(args.get_item().get_attributes().getAttribute("name"));
                    }
                }

                function rcbGroup_OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert("Problem in getting Groups. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "40" || args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "9") {
                            args.get_domEvent().target.value = sender.get_highlightedItem().get_attributes().getAttribute("name");
                        }
                    }
                }
             
            </script>
        </telerik:RadScriptBlock>
        <table id="tblUnMatchedERA" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table runat="server">
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" AutoPostBack="false">
                                    <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblMandFromDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ErrorMessage="Please enter From Date"
                                    ControlToValidate="rdpFromDate" ForeColor="Red" Display="Dynamic" ValidationGroup="vgUnmatchedERA"
                                    Font-Size="8pt" Font-Names="verdana"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" AutoPostBack="false">
                                    <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblMandToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ErrorMessage="Please enter To Date"
                                    ControlToValidate="rdpToDate" ForeColor="Red" Display="Dynamic" ValidationGroup="vgUnmatchedERA"
                                    Font-Size="8pt" Font-Names="verdana"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgUnmatchedERA"
                                    ForeColor="Red" Type="Date" ControlToCompare="rdpFromDate" ErrorMessage="To Date should be <br>greater than From Date"></asp:CompareValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbGetERA" runat="server" Text="Get ERA" ValidationGroup="vgUnmatchedERA"
                                    TabIndex="3">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <table runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgUnmatchedERA" runat="server" AllowSorting="false" Width="100%"
                                    GroupingEnabled="true" AllowFilteringByColumn="false" GroupPanelPosition="Top"
                                    ResolvedRenderMode="Classic" ShowFooter="true">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="4"></Scrolling>
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgUnmatchedERA_OnGridCreated" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="ERAID" ClientDataKeyNames="PayeeID,PayeeName,GrpID"
                                        CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                        <GroupHeaderTemplate>
                                            <asp:LinkButton ID="lnkPreview" runat="server" Text="Preview ERA" ForeColor="Blue"
                                                OnClick="lnkPreview_OnClick" />
                                            <asp:Label ID="lblGrpHeader" runat="server" Text="&nbsp;&nbsp;&nbsp;&nbsp;Payee: "></asp:Label>
                                            <asp:Label ID="lblGrpName" runat="server" Text='<%#Bind("PayeeName") %>'></asp:Label>
                                        </GroupHeaderTemplate>
                                        <GroupByExpressions>
                                            <telerik:GridGroupByExpression>
                                                <GroupByFields>
                                                    <telerik:GridGroupByField FieldName="PayeeName" SortOrder="Ascending" />
                                                </GroupByFields>
                                                <SelectFields>
                                                    <telerik:GridGroupByField FieldName="PayeeID" />
                                                </SelectFields>
                                            </telerik:GridGroupByExpression>
                                        </GroupByExpressions>
                                        <CommandItemSettings ShowAddNewRecordButton="false" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblTitle" runat="server" Text="Unmatched ERAs"></asp:Label>
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkShowHideFilter_OnClientClick(this)">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap;" width="95%">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridDateTimeColumn DataField="ERADate" HeaderText="Check Date" DataFormatString="{0:MM-dd-yyyy}"
                                                FilterControlWidth="70%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                AutoPostBackOnFilter="true" PickerType="None" SortExpression="ERADate" FilterDateFormat="MM-dd-yyyy"
                                                UniqueName="ERADate" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                EnableTimeIndependentFiltering="true" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo"
                                                AndCurrentFilterFunction="EqualTo">
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn DataField="PayerID" FilterControlAltText="Filter PayerID column"
                                                AllowFiltering="true" HeaderText="Payer ID" SortExpression="PayerID" UniqueName="PayerID"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PayerName" FilterControlAltText="Filter PayerName column"
                                                AllowFiltering="true" HeaderText="Payer Name" SortExpression="PayerName" UniqueName="PayerName"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="PayeeName" FilterControlAltText="Filter PayeeName column"
                                                AllowFiltering="true" HeaderText="Payee Name" SortExpression="PayeeName" UniqueName="PayeeName"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%"
                                                FooterText="Total Amount" FooterStyle-Font-Bold="true" FooterStyle-HorizontalAlign="Right">
                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                                AllowFiltering="true" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                FilterControlWidth="75%" HeaderText="Amount" SortExpression="Amount" UniqueName="Amount"
                                                DataFormatString="{0:n2}" Aggregate="Sum" FooterStyle-HorizontalAlign="Right"
                                                FooterStyle-Font-Bold="true" FooterAggregateFormatString="{0:n2}">
                                                <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="120px" HorizontalAlign="Right" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="CheckNum" FilterControlAltText="Filter CheckNum column"
                                                AllowFiltering="true" HeaderText="Check #" SortExpression="CheckNum" UniqueName="CheckNum"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="Name" FilterControlAltText="Filter Name column"
                                                HeaderText="School" SortExpression="Name" UniqueName="Name" FilterControlWidth="80%"
                                                AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                DataType="System.String">
                                                <ItemTemplate>
                                                    <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" TabIndex="4"
                                                        Text='<%# Bind("Name") %>' EmptyMessage="" Width="275px" DropDownWidth="350px"
                                                        EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                        OnClientSelectedIndexChanging="rcbGroup_OnClientSelectedIndexChanging" OnClientKeyPressing="rcbGroup_OnClientKeyPressing"
                                                        OnClientSelectedIndexChanged="rcbGroup_SelectedIndexChanged" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                                        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" HighlightTemplatedItems="true">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 270px;">
                                                                        <asp:Label ID="lblGroupName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate> 
                                                                                        <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 80px;">
                                                                                                  #= Attributes.grpnum #  
                                                                                               </td>
                                                                                             <td align="left" >
                                                                                              #= Text #   
                                                                                             </td>
                                                                                            </tr>
                                                                                        </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetGroups">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblSchool" runat="server" SkinID="NoBold" Text='<%# Eval("name") %>'
                                                        Style="display: none"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="280px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="280px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn UniqueName="MatchedButton" AllowFiltering="false">
                                                <ItemTemplate>
                                                    <telerik:RadButton ID="rbMatched" runat="server" Text="Mark as Matched" CommandName="MarkAsMatched"
                                                        OnClientClicking="rbMatched_OnClientClicking">
                                                    </telerik:RadButton>
                                                </ItemTemplate>
                                                <HeaderStyle Width="120px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsUnmatchedERA" runat="server" ProviderName="System.Data.OracleClient">
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfGrpID" runat="server" />
    </div>
    </form>
</body>
</html>
