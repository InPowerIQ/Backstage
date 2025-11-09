<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdhocAgingReport.aspx.vb" Inherits="PM_AdhocAgingReport" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid"
    TagPrefix="UC" %>
<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formAdhocAgingReport" runat="server">
        <telerik:RadScriptManager ID="rsmRepricingApproveInvoice" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAdhocAging" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbAdhocAging" runat="server">
            <script type="text/javascript">

                function pageLoad() { 
                    //To set the current server date as Default
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $find("<%= rdpAsofDate.ClientID%>").set_selectedDate(new Date(retDate));
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });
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

                function imgFindGroups_OnClientClicked(sender, args) {
                    var grid = $find("<%= rgFindGroup.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    BindGrpEmptyGrid();
                    clearFilterGroups();
                    $find("<%= rwFindGroup.ClientID%>").show();
                    $telerik.findElement(filterRow[0], "grp_num").focus();
                    return false;
                }
                
                function rcbAdhocGroups_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function rcbAdhocGroups_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                        $find("<%= rtbGrpName.ClientID%>").set_value("");
                    }
                }

                function rbGenAdhocAgingReport_OnClientClicking(sender, args) {                                                                       
                    $find("<%= ralpAdhocAging.ClientID%>").show("<%= tblAdhocAging.ClientID%>");
                    var AsofDate = $find("<%= rdpAsofDate.ClientID%>").get_selectedDate();
                    if (AsofDate == null)
                        AsofDate = ""
                    else
                        AsofDate = AsofDate.format("MM-dd-yyyy");                   
                    var paramList = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() + "+P_AS_OF_DATE=" + AsofDate;
                    PageMethods.RunAdhocAgingRpt(paramList, RunReportSuccess, RunReportFailure);
                    return false;
                }

                function RunReportSuccess(retVal) {                    
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[0]);
                    }
                    $find("<%= ralpAdhocAging.ClientID%>").hide("<%= tblAdhocAging.ClientID%>");
                    return false;
                }

                function RunReportFailure(retVal) {
                    $find("<%= ralpAdhocAging.ClientID%>").hide("<%= tblAdhocAging.ClientID%>");
                    alert(retVal.get_message());
                    return false;
                }

                function rgFindGroup_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindrgGroup();
                        return false;
                    }
                }

                function rgFindGroup_OnRowSelected(sender, args) {
                    var dataItem = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()];                    
                    $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").set_text(dataItem.getDataKeyValue("grp_num"));
                    $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").set_value(dataItem.getDataKeyValue("grp_id"));
                    $find("<%= rtbGrpName.ClientID%>").set_value(dataItem.getDataKeyValue("name"));
                    $find("<%= rwFindGroup.ClientID %>").close();
                }

                function rgFindGroup_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (scrollArea != null) {
                        if (150 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = dataHeight + "px";
                        }
                    }
                }

                function BindrgGroup() {
                    $find("<%=ralpAdhocAging.ClientID %>").show("<%=tblFindGroup.ClientID %>");
                    var masterTableView = $find("<%=rgFindGroup.ClientID %>").get_masterTableView();
                    var sortExpressions = $find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterCond = $find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_filterExpressions();
                    PageMethods.GetGrouplist(sortExpressions.toString(), filterCond.toList(), GetGrouplistSuccess, GetGrouplistFailure);
                    return false;
                }

                function GetGrouplistSuccess(result) {
                    var rgFindGroup = $find("<%=rgFindGroup.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgFindGroup.clearSelectedItems();
                            rgFindGroup.set_dataSource(result);
                            rgFindGroup.dataBind();
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindGrpEmptyGrid();
                    }
                    rgFindGroup_OnGridCreated($find("<%= rgFindGroup.ClientID%>"), '');
                    $find("<%= rwFindGroup.ClientID%>").show();
                    $find("<%=ralpAdhocAging.ClientID %>").hide("<%=tblFindGroup.ClientID %>");
                    return false;
                }

                function GetGrouplistFailure(result) {
                    $find("<%=ralpAdhocAging.ClientID %>").hide("<%=tblFindGroup.ClientID %>");
                    alert(result.get_message());
                }

                function BindGrpEmptyGrid(sender, args) {
                    var rgFindGroup = $find("<%=rgFindGroup.ClientID %>").get_masterTableView();
                    rgFindGroup.set_virtualItemCount(0);
                    rgFindGroup.set_dataSource(new Array());
                    rgFindGroup.dataBind();
                    rgFindGroup_OnGridCreated($find("<%= rgFindGroup.ClientID %>"), '');
                    $find("<%= rwFindGroup.ClientID %>").set_height(170 + "px");
                    return false;
                }

                function clearFilterGroups() {
                    var rgFindGroup = $find("<%= rgFindGroup.ClientID %>");
                    var filterRow = $telerik.$(rgFindGroup.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "grp_num").value = ""
                    $telerik.findElement(filterRow[0], "name").value = ""
                    rgFindGroup.get_masterTableView().get_filterExpressions().clear();
                    return false;
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblAdhocAging" style="white-space: nowrap" runat="server">
                <tr>
                    <td valign="top" style="width: 20px;">
                        <asp:ImageButton ID="imgFindGroups" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Groups" OnClientClick="return imgFindGroups_OnClientClicked(this);" />
                    </td>
                    <td valign="top" style="width: 80px">
                        <asp:Label ID="lblGroup" runat="server" Text="Group Num :"></asp:Label>
                    </td>
                    <td valign="top">                       
                        <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" Visible="true"/>
                    </td>
                    <td valign="top" style="padding-left: 20px">
                        <asp:Label ID="lblName" runat="server" Text="Group Name :"></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td></td>
                    <td height="30px">
                        <asp:Label ID="lblAsOfDate" runat="server" Text="As of Date : "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpAsofDate" runat="server" Width="100px" MinDate="01-01-1900"
                            MaxDate="01-01-3000">
                            <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event)" DateInput-DateFormat="MM-dd-yyyy"
                                DisplayDateFormat="MM-dd-yyyy" TabIndex="2">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                </tr>
                <tr>
                    <td valign="top" colspan="5" align="center">
                        <telerik:RadButton ID="rbGenAdhocAgingReport" runat="server" Text="Generate Report" AutoPostBack="false"
                            OnClientClicking="rbGenAdhocAgingReport_OnClientClicking" TabIndex="3">
                        </telerik:RadButton>
                    </td>
                    <td>
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwFindGroup" runat="server" AutoSize="true" Behaviors="Move,Close" DestroyOnClose="true" Modal="true"
                Title="Group" KeepInScreenBounds="true" VisibleStatusbar="false">
                <ContentTemplate>
                    <table id="tblFindGroup" runat="server">
                        <tr>
                            <td align="center">
                                <telerik:RadGrid ID="rgFindGroup" runat="server" AllowFilteringByColumn="true" AllowPaging="false"
                                    AllowSorting="true" AutoGenerateColumns="false" GridLines="None" 
                                    Width="517px" AllowMultiRowSelection="false">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings ClientEvents-OnCommand="rgFindGroup_OnCommand" ClientEvents-OnRowSelected="rgFindGroup_OnRowSelected"
                                        ClientEvents-OnGridCreated="rgFindGroup_OnGridCreated">
                                        <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                        TableLayout="Auto" Width="500px" ClientDataKeyNames="grp_id, grp_num, name">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.
                                            </center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group Num" UniqueName="grp_num"
                                                AllowFiltering="true" SortExpression="grp_num" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                FilterControlWidth="70px" HeaderStyle-HorizontalAlign="Center" ItemStyle-Wrap="false"
                                                HeaderStyle-Width="100px" ItemStyle-Width="100px" CurrentFilterFunction="StartsWith"
                                                FilterControlAltText="Filter grp_num column" AndCurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Name" DataField="name" UniqueName="name" SortExpression="name"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                                AutoPostBackOnFilter="true" HeaderStyle-Width="300px" ItemStyle-Width="300px"
                                                FilterControlAltText="Filter name column" HeaderStyle-HorizontalAlign="Center"
                                                FilterControlWidth="290px" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                        <EditFormSettings>
                                            <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                            </EditColumn>
                                        </EditFormSettings>
                                    </MasterTableView>
                                    <HeaderContextMenu EnableImageSprites="true" CssClass="GridContextMenu GridContextMenu_Default">
                                    </HeaderContextMenu>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>
