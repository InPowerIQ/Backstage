<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NotesQuery.aspx.vb" Inherits="ReportsMenu_NotesQuery" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmNotesQuery" runat="server">       
    <telerik:RadScriptManager ID="rsmNotesQuery" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
   <telerik:RadAjaxLoadingPanel ID="ralpNotesQuery" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramNotesQuery" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblNotesQuery">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblNotesQuery" LoadingPanelID="ralpNotesQuery" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbScriptblck" runat="server">
        <script type="text/javascript">
            function pageLoad() {
                if ($find("<%= rgNotes.ClientID %>").get_masterTableView().get_dataItems().length == 0) {                    
                    EmptyNoteDetails();
                    $telerik.findElement($find("<%= rgNotes.ClientID %>").get_element(), "lnkShowFilter").click();
                }
            }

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

            function rgNotes_OnGridCreated(sender, args) {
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

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHt = browserWinHeight - 200;
                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 5 + "px";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function BindNotes() {
                $find("<%=ralpNotesQuery.ClientID %>").show("<%=tblNotesQuery.ClientID %>");
                var type, fromdate, todate;
                if ($find("rcbType").get_selectedItem() == null) {
                    type = null;
                }
                else {
                    type = $find("<%= rcbType.ClientID %>").get_selectedItem().get_value();
                }
                if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() == null) {
                    fromdate = null;
                }
                else {
                    fromdate = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM/dd/yyyy");
                }
                if ($find("<%= rdpTo.ClientID %>").get_selectedDate() == null) {
                    todate = null;
                }
                else {
                    todate = $find("<%= rdpTo.ClientID %>").get_selectedDate().format("MM/dd/yyyy");
                }
                var rgNotes = $find("<%= rgNotes.ClientID %>").get_masterTableView();
                var sortExpressions = $find("<%= rgNotes.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpressions = $find("<%= rgNotes.ClientID %>").get_masterTableView().get_filterExpressions();               
                PageMethods.GetNotesDetails(type, fromdate, todate, rgNotes.get_currentPageIndex(), rgNotes.get_pageSize(), sortExpressions.toString(), filterExpressions.toList(), GetNotesSuccess, GetNotesFailure);
                return false;
            }

            function GetNotesSuccess(GetNotes) {               
                var rgNotes = $find("<%= rgNotes.ClientID %>").get_masterTableView();
                if (GetNotes.length > 0) {
                    if (GetNotes[0].ErrMsg == "SUCCESS") {
                        rgNotes.set_virtualItemCount(GetNotes[0].RowCount);
                        rgNotes.set_dataSource(GetNotes);
                        rgNotes.dataBind();
                        rgNotes_OnGridCreated($find("<%=rgNotes.ClientID %>"), "");
                        rgNotes.selectItem(rgNotes.get_dataItems()[0].get_element());
                        if ($find("<%= rcbType.ClientID %>").get_text() == "CM")
                            $find("<%= rbPrint.ClientID %>").set_enabled(true);
                        else
                            $find("<%= rbPrint.ClientID %>").set_enabled(false);
                    }
                    else {
                        alert(GetNotes[0].ErrMsg);
                    }
                }
                else {
                    EmptyNoteDetails();
                }
                $find("<%=ralpNotesQuery.ClientID %>").hide("<%=tblNotesQuery.ClientID %>");
            }

            function GetNotesFailure(result) {
                alert(result.get_message());
            }

            function EmptyNoteDetails() {
                var rgNotes = $find("<%= rgNotes.ClientID%>").get_masterTableView();
                rgNotes.clearSelectedItems();
                rgNotes.set_virtualItemCount(0);
                rgNotes.set_dataSource(new Array());
                rgNotes.dataBind();
                rgNotes_OnGridCreated($find("<%=rgNotes.ClientID %>"), "");
                $find("<%= rtbComments.ClientID %>").set_value("");
                $find("<%= rbPrint.ClientID %>").set_enabled(false);
                $find("<%=ralpNotesQuery.ClientID %>").hide("<%=tblNotesQuery.ClientID %>");
            }

            function rgNotes_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    BindNotes();
                }
                else {
                    EmptyNoteDetails();
                }
            }


            function lnkShowFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgNotes.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgNotes.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgNotes.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";                    
                    $telerik.findElement($find("<%= rgNotes.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                    ClearNotesFilter();
                }
                return false;
            }

            function lnkClearFilter_OnClientClick(sender, args) {
                ClearNotesFilter();
                return false;
            }

            function ClearNotesFilter() {
                var rgNotes = $find("<%= rgNotes.ClientID %>");
                var filterRow = $telerik.$(rgNotes.get_element()).find(".rgFilterRow");
                var not_type_code = $telerik.findElement(filterRow[0], "not_type_code");
                var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                var name = $telerik.findElement(filterRow[0], "name");
                var first_name = $telerik.findElement(filterRow[0], "first_name");
                var birth_date = $telerik.findElement(filterRow[0], "birth_date");
                var effective_date = $telerik.findElement(filterRow[0], "effective_date");
                var termination_date = $telerik.findElement(filterRow[0], "termination_date");
                var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                var grp_name = $telerik.findElement(filterRow[0], "grp_name");
                var claim_ref = $telerik.findElement(filterRow[0], "claim_ref");
                var not_action_type = $telerik.findElement(filterRow[0], "not_action_type");


                rgNotes.get_masterTableView().get_filterExpressions().clear();

                if (not_type_code.value != "" || fid_ssn.value != "" || name.value != "" || first_name.value != "" || birth_date.value != "" || effective_date.value != "" || termination_date.value != "" || grp_num.value != "" || grp_name.value != "" || claim_ref.value != "" || not_action_type.value != "") {
                    BindNotes();
                }

                not_type_code.value = "";
                fid_ssn.value = "";
                name.value = "";
                first_name.value = "";
                birth_date.value = ""
                effective_date.value = "";
                termination_date.value = "";
                grp_num.value = "";
                grp_name.value = "";
                claim_ref.value = "";
                not_action_type.value = "";
                return false;
            }

            function rbGetNotes_OnClientClicked(sender, args) {
                if ($find("rcbType").get_selectedItem() != null) {                  
                    BindNotes();
                }
            }

            function rgNotes_OnRowSelected(sender, args) {
                var comments = $find("<%= rgNotes.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("comments");                
                $find("<%= rtbComments.ClientID %>").set_value(comments);
            }

            function imgRefresh_OnClientClick(sender) {
                BindNotes();
                return false;
            }
            function rcbType_OnClientSelectedIndexChanged(sender) {
                $find("<%= rbPrint.ClientID %>").set_enabled(false);
            }

            function rbPrint_OnClientClicked(sender, args) {                             
                $find("<%=ralpNotesQuery.ClientID %>").show("<%=tblNotesQuery.ClientID %>");
                var trdxParam = "+P_NOT_ID=" + $find("<%= rgNotes.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("not_id");
                PageMethods.RunNotesQueryReport(trdxParam, RunReportSuccess, RunReportFailure);
            }

            function RunReportSuccess(retval) {                
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                    return false;
                }
                $find("<%=ralpNotesQuery.ClientID %>").hide("<%=tblNotesQuery.ClientID %>");
            }

            function RunReportFailure(retval) {
                $find("<%=ralpNotesQuery.ClientID %>").hide("<%=tblNotesQuery.ClientID %>");
                alert(retval.get_message());
            }
        </script>
    </telerik:RadScriptBlock>
   <div>
        <table>
            <tr>
                <td valign="top" width="50px" align="left">
                    <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                </td>
                <td valign="top" width="200px" align="left">
                    <telerik:RadComboBox ID="rcbType" runat="server" AppendDataBoundItems="true" Width="180px"
                        TabIndex="1" DropDownWidth="600px" EnableLoadOnDemand="true" DataTextField="not_type_code"
                        DataValueField="not_type_id" MarkFirstMatch="true" DataSourceID="sdsType" HighlightTemplatedItems="true"
                        Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbType_OnClientSelectedIndexChanged">
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 150px;" valign="top">
                                        <asp:Label ID="lblCode" runat="server" Text="Code"></asp:Label>
                                    </td>
                                    <td align="left" style="width: 400px;" valign="top">
                                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ItemTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 150px;" valign="top">
                                        <asp:Label ID="lblCodeItm" runat="server" SkinID="NoBold" Text='<%# Eval("not_type_code") %>'></asp:Label>
                                    </td>
                                    <td align="left" style="width: 400px;" valign="top">
                                        <asp:Label ID="lblDescriptionItm" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </ItemTemplate>
                    </telerik:RadComboBox>
                    <asp:Label ID="lblMantype" runat="server" SkinID="NoBold" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvFromdate" runat="server" ErrorMessage="<br/>Please select Type"
                        ForeColor="Red" ControlToValidate="rcbType" Display="Dynamic" ValidationGroup="valNotesQuery"
                        Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                    </asp:RequiredFieldValidator>
                </td>
                <td valign="top" width="70px" align="left">
                    <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                </td>
                <td valign="top" width="120px" align="left">
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                        DateInput-DisplayDateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="105px">
                        <DateInput ID="diFromDate" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td valign="top" width="60px" align="left">
                    <asp:Label ID="lblTo" runat="server" Text="To Date"></asp:Label>
                </td>
                <td valign="top" width="120px" align="left">
                    <telerik:RadDatePicker ID="rdpTo" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                        DateInput-DisplayDateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="105px">
                        <DateInput ID="diTo" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td valign="top">
                    <telerik:RadButton ID="rbGetNotes" runat="server" TabIndex="4" AutoPostBack="false"
                        Text="Get Notes" OnClientClicked="rbGetNotes_OnClientClicked" ToolTip="Enter value for Get Notes" ValidationGroup="valNotesQuery">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <table id="tblNotesQuery" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgNotes" runat="server" HeaderStyle-Font-Bold="true" AllowSorting="True"
                                    AllowFilteringByColumn="true" Width="100%" EnableViewState="false" AllowPaging="true"
                                    PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-Visible="true" PagerStyle-PageButtonCount="15"
                                    PageSize="10" PagerStyle-AlwaysVisible="true">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <ClientEvents OnRowSelected="rgNotes_OnRowSelected" OnGridCreated="rgNotes_OnGridCreated"
                                            OnCommand="rgNotes_OnCommand" />
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="not_type_id,comments,not_id"
                                        ClientDataKeyNames="not_type_id,comments,not_id" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                        <CommandItemSettings ShowAddNewRecordButton="false" />
                                        <CommandItemTemplate>
                                            <table id="tblQueCmdItmTmplate" runat="server" width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap;">
                                                        <asp:Label ID="lblNotes" runat="server" Text="Notes"></asp:Label>
                                                    </td>
                                                    <td align="right" style="width: 4.5%; white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="width: 3.8%; white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkShowFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 1%;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="not_type_code" FilterControlAltText="Filter not_type_code  column"
                                                AutoPostBackOnFilter="true" HeaderText="Note Type" SortExpression="not_type_code"
                                                UniqueName="not_type_code" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="fid_ssn" FilterControlAltText="Filter fid_ssn  column"
                                                AutoPostBackOnFilter="true" HeaderText="SSN" SortExpression="fid_ssn" UniqueName="fid_ssn"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name  column"
                                                AutoPostBackOnFilter="true" HeaderText="Last Name" SortExpression="name" UniqueName="name"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="first_name" FilterControlAltText="Filter first_name  column"
                                                AutoPostBackOnFilter="true" HeaderText="First Name" SortExpression="first_name"
                                                UniqueName="first_name" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="birth_date" HeaderText="DOB" FilterControlAltText="Filter birth_date column"
                                                SortExpression="birth_date" UniqueName="birth_date" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="effective_date" HeaderText="Eff Date" FilterControlAltText="Filter effective_date column"
                                                SortExpression="effective_date" UniqueName="effective_date" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}"
                                                HeaderStyle-Width="120px" ItemStyle-Width="120px" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="termination_date" HeaderText="Termination Date"
                                                FilterControlAltText="Filter termination_date column" SortExpression="termination_date"
                                                UniqueName="termination_date" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                                HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-Width="120px"
                                                ItemStyle-Width="120px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                AutoPostBackOnFilter="true" HeaderText="Group Num" SortExpression="grp_num" UniqueName="grp_num"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grp_name" FilterControlAltText="Filter grp_name column"
                                                AutoPostBackOnFilter="true" HeaderText="Name" SortExpression="grp_name" UniqueName="grp_name"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Width="350px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="350px" HorizontalAlign="Left" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="claim_ref" FilterControlAltText="Filter claim_ref  column"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Claim Ref"
                                                FilterControlWidth="70%" SortExpression="claim_ref" UniqueName="claim_ref">
                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="not_action_type" FilterControlAltText="Filter not_action_type column"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Note Action"
                                                FilterControlWidth="70%" SortExpression="not_action_type" UniqueName="not_action_type">
                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="created_by" FilterControlAltText="Filter created_by  column"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Created By"
                                                FilterControlWidth="70%" SortExpression="created_by" UniqueName="created_by">
                                                <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                                <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="comments" UniqueName="comments" FilterControlAltText="comments"
                                                Visible="false">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblComment" runat="server" Text='<%# Eval("comments") %>'>
                                                    </asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Wrap="false" />
                                                <ItemStyle Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <table id="tblDescription" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <asp:Label ID="lblComments" runat="server" Text="Comments"></asp:Label>
                                <br />
                                <telerik:RadTextBox ID="rtbComments" runat="server" Width="70%" Resize="Horizontal"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" TextMode="MultiLine"
                                    BorderColor="Black" onkeydown="PreventBackSpaceTemp(this, event);" Height="130px">
                                </telerik:RadTextBox>                               
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbPrint" runat="server" TabIndex="5" AutoPostBack="false"
                                    Text="Print" OnClientClicked="rbPrint_OnClientClicked" Enabled="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:SqlDataSource ID="sdsGetNotes" runat="server" ProviderName="System.Data.OracleClient">
                    </asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsType" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	nt.not_type_code
	, nt.not_type_id
    , nt.description
FROM
	notes_types nt
ORDER BY
	not_type_code"></asp:SqlDataSource>                               
                </td>
            </tr>
        </table>
       <asp:HiddenField ID="hfReportName" runat="server" Value="" />
       <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
   </div>
    </form>
</body>
</html>
