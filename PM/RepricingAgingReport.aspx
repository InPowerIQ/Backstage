<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RepricingAgingReport.aspx.vb"
    Inherits="PM_RepricingAgingReport" %>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAging" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmRepricingApproveInvoice" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAging" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbAging" runat="server">
            <script type="text/javascript" language="javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                var alertFlag = "Yes";
                function pageLoad() {
                    $find("<%= rcbGroup.ClientID %>").get_inputDomElement().focus();
                    //To set the current server date as Default
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $find("<%= rdpAsofDate.ClientID%>").set_selectedDate(new Date(retDate));
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });
                }


                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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
                
                function rcbGroup_OnClientKeyPressing(sender, args) {
                    if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                        sender.showDropDown();
                    }
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroup_OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {

                            }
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
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    sender.get_items().clear();
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                        $find("<%= rtbGrpName.ClientID%>").set_value("");
                    }
                }
                //To get Report xls from new webservice
                function rbGenReport_OnClientClicking(sender, args) {
                    $find("<%=ralpAging.ClientID %>").show("<%=tblAging.ClientID %>");                    
                    var AsofDate = $find("<%= rdpAsofDate.ClientID %>").get_selectedDate();
                    if (AsofDate == null)
                        AsofDate = "";
                    else
                        AsofDate = AsofDate.format("MM-dd-yyyy");
                    var paramlist = "+P_GRP_ID=" + $find("<%= rcbGroup.ClientID %>").get_value() + "+P_AS_OF_DATE=" + AsofDate;
                    var RandomNum = Math.floor(1000 + Math.random() * 1000).toString();
                    PageMethods.RunAgingReport(paramlist, RunReportSuccess, RunReportFailure);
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
                    $find("<%=ralpAging.ClientID %>").hide("<%=tblAging.ClientID %>");
                    return false;
                }

                function RunReportFailure(retVal) {
                    $find("<%=ralpAging.ClientID %>").hide("<%=tblAging.ClientID %>");
                    alert(retVal.get_message());
                    return false;
                }

                //-----Serach group Code Starts---------------------------------//

                function imgFind_OnClientClicked(sender, args) {
                    var grid = $find("<%= rgFindGroup.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");                   
                    GrpEmptyGrid();
                    clearFilterGroups();
                    $find('<%= rwFindGroup.ClientID %>').show();
                    $telerik.findElement(filterRow[0], "grp_num").focus();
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

                function rgGrp_GridCreated(sender, args) {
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

                function rgGrp_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        BindrgGrouplist();
                        return false;
                    }
                }

                //-----rgFindGroup Bind Function Starts-----------------//

                function BindrgGrouplist() {
                    $find("<%=ralpAging.ClientID %>").show("<%=tblFindGroup.ClientID %>");
                    var masterTableView = $find("<%=rgFindGroup.ClientID %>").get_masterTableView();
                    var sortExpressions = $find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterCond = $find("<%= rgFindGroup.ClientID %>").get_masterTableView().get_filterExpressions();
                    PageMethods.GetGrouplist(sortExpressions.toString(), filterCond.toList(), GetExportBatchesSuccess, GetExportBatchesFailure);
                    return false;
                }

                function GetExportBatchesSuccess(result) {
                    var rgFindGroup = $find("<%=rgFindGroup.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgFindGroup.clearSelectedItems();
                            rgFindGroup.set_dataSource(result);
                            rgFindGroup.dataBind();
                            $find("<%=ralpAging.ClientID %>").hide("<%=tblFindGroup.ClientID %>");
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        GrpEmptyGrid();
                        $find("<%=ralpAging.ClientID %>").hide("<%=tblFindGroup.ClientID %>");
                    }
                    rgGrp_GridCreated($find("<%= rgFindGroup.ClientID %>"), '');
                    $find("<%=rwFindGroup.ClientID %>").show();
                    $find("<%=ralpAging.ClientID %>").hide("<%=tblFindGroup.ClientID %>");
                    return false;
                }

                function GetExportBatchesFailure(result) {
                    $find("<%=ralpAging.ClientID %>").hide("<%=tblFindGroup.ClientID %>");
                    alert(result.get_message());
                }

                //-----rgFindGroup Bind Function Ends-----------------//

                function GrpEmptyGrid() {
                    var rgFindGroup = $find("<%=rgFindGroup.ClientID %>").get_masterTableView();
                    rgFindGroup.set_virtualItemCount(0);
                    rgFindGroup.set_dataSource(new Array());
                    rgFindGroup.dataBind();
                    rgGrp_GridCreated($find("<%= rgFindGroup.ClientID %>"), '');
                    $find("<%= rwFindGroup.ClientID %>").set_height(170 + "px");
                    return false;
                }

                //-----rgFindGroup OnRowSelected Function. 

                function rgGrp_OnRowSelected(sender, args) {                   
                    var dataItem = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()];
                    $find("<%= rcbGroup.ClientID %>").set_text(dataItem.getDataKeyValue("grp_num"));
                    $find("<%= rcbGroup.ClientID %>").set_value(dataItem.getDataKeyValue("grp_id"));
                    $find("<%= rtbGrpName.ClientID%>").set_value(dataItem.getDataKeyValue("name"));
                    $find("<%= rwFindGroup.ClientID %>").close();                   
                }

                //-----Serach group Code Ends---------------------------------//

            </script>
        </telerik:RadScriptBlock>
        <table id="tblAging" style="white-space: nowrap" runat="server">
            <tr>
                <td valign="top" style="width: 20px;">
                    <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                        ToolTip="Search Groups" OnClientClick="return imgFind_OnClientClicked(this);" />                   
                </td>
                <td valign="top" style="width: 80px">
                    <asp:Label ID="lblGroup" runat="server" Text="Group Num :"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbGroup" runat="server" Width="160px" DropDownWidth="270px"
                        EmptyMessage="All Groups" AppendDataBoundItems="true" Height="200" EnableLoadOnDemand="true"
                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                        Filter="StartsWith" OnClientKeyPressing="rcbGroup_OnClientKeyPressing" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                        OnClientItemsRequested="rcbGroup_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                        OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" AutoPostBack="false"
                        TabIndex="1">
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 80px;">
                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                        </asp:Label>
                                    </td>
                                    <td align="left">
                                        <asp:Label ID="lblName" runat="server" Text="Name">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                                 <table>
                                     <tr>
                                         <td  align="left" style="width: 80px;">
                                             #= Text #
                                         </td>                                         
                                         <td align="left">
                                              #= Attributes.name # 
                                         </td>
                                     </tr>
                                 </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="../wsRepricingInv.asmx" Method="ActiveContractGrp">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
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
                <td>
                </td>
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
                    <telerik:RadButton ID="rbGenReport" runat="server" Text="Generate Report" AutoPostBack="false"
                        OnClientClicking="rbGenReport_OnClientClicking" TabIndex="3">
                    </telerik:RadButton>
                </td>
                <td>
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwFindGroup" runat="server" AutoSize="True" Behaviors="Move,Close"
            DestroyOnClose="true" Modal="True" Title="Group" KeepInScreenBounds="true" VisibleStatusbar="false">
            <ContentTemplate>
                <table id="tblFindGroup" runat="server">
                    <tr>
                        <td align="center">
                            <telerik:RadGrid ID="rgFindGroup" runat="server" AllowFilteringByColumn="true" AllowPaging="false"
                                AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                Width="500px" AllowMultiRowSelection="false">
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings ClientEvents-OnCommand="rgGrp_OnCommand" ClientEvents-OnRowSelected="rgGrp_OnRowSelected"
                                    ClientEvents-OnGridCreated="rgGrp_GridCreated">
                                    <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                                </ClientSettings>
                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                    TableLayout="Auto" ClientDataKeyNames="grp_id ,name, grp_num" Width="500px">
                                    <NoRecordsTemplate>
                                        <center>
                                            No records to display.</center>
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
                    <tr>
                        <td>
                            <telerik:RadAjaxLoadingPanel ID="ralpFindGrp" runat="server">
                            </telerik:RadAjaxLoadingPanel>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
