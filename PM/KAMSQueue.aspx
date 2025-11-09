<%@ Page Language="VB" AutoEventWireup="false" CodeFile="KAMSQueue.aspx.vb" Inherits="PM_KAMSQueue" %>

<%@ Register Src="~/Tools/ucKAMSClients.ascx" TagName="ucKAMSClients" TagPrefix="UC" %>
<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />    
</head>
<body>
    <form id="fmKAMSQueue" runat="server">
        <telerik:RadScriptManager ID="rsmKAMSQueue" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpKAMSQueue" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramKAMSQueue" runat="server" ClientEvents-OnResponseEnd="OnResponseEnd">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="imgKAMS">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="ucKAMSClients" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>            
             <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnFire">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblKAMSClientQueue" LoadingPanelID="ralpKAMSQueue" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>             
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblProcedureCode">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblKAMSClientQueue" LoadingPanelID="ralpKAMSQueue" />
                        <telerik:AjaxUpdatedControl ControlID="hfClaimId" />
                        <telerik:AjaxUpdatedControl ControlID="hfTrmtId" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rbSave">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblKAMSClientQueue" LoadingPanelID="ralpKAMSQueue" />
                        <telerik:AjaxUpdatedControl ControlID="hfClaimId" />
                        <telerik:AjaxUpdatedControl ControlID="hfTrmtId" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rbCancel">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblKAMSClientQueue" LoadingPanelID="ralpKAMSQueue" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbKAMSQueue" runat="server">
            <script>
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    alert(location.href);
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                window.onload =
                    function pageLoad() {
                        var tableView = $find("<%= rgKAMSQueue.ClientID %>").get_masterTableView();
                        tableView.filter("status", "NEW", "EqualTo");
                        BindQueues();
                    }

                function OnResponseEnd(sender, args) {
                    if (args.get_eventTarget().indexOf("btnFire") >= 0) {
                        $find("<%= ralpKAMSQueue.ClientID %>").hide("<%= tblKAMSQueue.ClientID %>");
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

                function tblKAMSQueue_onkeydown(sender, e) {
                    if (e.keyCode == 119) {
                        document.activeElement.blur();
                        setTimeout(function () { rbGetRecords.click(); }, 50);
                        return false;
                    }
                }

                function rbGetRecords_OnClientClicked(sender, args) {
                    BindQueues();
                }
                function ucKAMSClientBind() {                    
                    BindQueues();
                }
                function rgKAMSQueue_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    var decidedHt;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        browserWinHeight = window.innerHeight;
                    }
                    else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    }
                    else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }
                    decidedHt = browserWinHeight - 36;
                    decidedHt = decidedHt * 0.69;

                    if (decidedHt < 50)
                        decidedHt = 50;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgKAMSQueue.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgKAMSQueue.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgKAMSQueue.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgKAMSQueue.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindEmptyKAMSQueue() {
                    var rgKAMSQueue = $find("<%= rgKAMSQueue.ClientID %>").get_masterTableView();
                    rgKAMSQueue.clearSelectedItems();
                    rgKAMSQueue.set_virtualItemCount(0);
                    rgKAMSQueue.set_dataSource(new Array());
                    rgKAMSQueue.dataBind();
                    rgKAMSQueue_OnGridCreated($find("<%= rgKAMSQueue.ClientID%>"), '');
                }

                function rgKAMSQueue_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindQueues();
                        return false;
                    }
                }

                function rgKAMSQueue_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfKamsQueId.ClientID%>").value == args.get_item().get_dataItem().kams_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfKamsQueId.ClientID%>").value = "";
                    }
                }

                function BindQueues() {
                    $find("<%= ralpKAMSQueue.ClientID%>").show('<%= tblKAMSQueue.ClientID %>');
                    var rgQueues = $find("<%= rgKAMSQueue.ClientID %>").get_masterTableView();
                    PageMethods.GetQueue(rgQueues.get_currentPageIndex().toString(), rgQueues.get_pageSize().toString(), rgQueues.get_sortExpressions().toString(), rgQueues.get_filterExpressions().toList(), GetrgQueuesSuccess, GetrgQueuesFailure);
                    return false;
                }

                function GetrgQueuesSuccess(result) {
                    var rgKAMSQueue = $find("<%= rgKAMSQueue.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgKAMSQueue.set_virtualItemCount(result[0].RowCount);
                            rgKAMSQueue.set_dataSource(result);
                            rgKAMSQueue.clearSelectedItems();
                            rgKAMSQueue.dataBind();
                            rgKAMSQueue_OnGridCreated($find("<%= rgKAMSQueue.ClientID %>"), '');
                            if (rgKAMSQueue.get_selectedItems().length == 0)
                                rgKAMSQueue.selectItem(rgKAMSQueue.get_dataItems()[0].get_element());
                        }

                        else {
                            $find("<%= ralpKAMSQueue.ClientID %>").hide("<%= tblKAMSQueue.ClientID %>");
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyKAMSQueue();
                        $find("<%= ralpKAMSQueue.ClientID %>").hide("<%= tblKAMSQueue.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpKAMSQueue.ClientID %>").hide("<%= tblKAMSQueue.ClientID %>");
                }

                function GetrgQueuesFailure(result) {
                    $find("<%= ralpKAMSQueue.ClientID %>").hide("<%= tblKAMSQueue.ClientID %>");
                    alert(result.get_message());
                }

                function imgKAMS_OnClientClick(sender) { 
                    $find("<%= ralpKAMSQueue.ClientID %>").show("<%= tblKAMSQueue.ClientID %>");
                    var rgKAMSQueue = $find("<%= rgKAMSQueue.ClientID %>").get_masterTableView();
                    var rowindex = sender.parentElement.parentElement.rowIndex - 1;                    
                    $find("<%= ucKAMSClients.ClientID %>" + "_rwKAMSQueue").set_title("Clients");
                    document.getElementById("<%= hfKamsQueId.ClientID%>").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("kams_id");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfProvGrpId").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("grpId");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfBillStuId").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("stuid");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfKamsId").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("kams_id");                    
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfDOB").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("BirthDate");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfClaimId").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("ClaimId");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfptyid").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("ptyid");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfattid").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("attid");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfStudentName").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("StudentName");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfHcId").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("hc_id");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfHcName").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("hc_name");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfStudentId").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("student_id");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfAssessDate").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("assessment_date");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfKamsStatus").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("status");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfICDType").value = rgKAMSQueue.get_dataItems()[rowindex].getDataKeyValue("icd_type");
                    document.getElementById("<%= ucKAMSClients.ClientID %>" + "_hfDxMode").value = "";
                    rgKAMSQueue.clearSelectedItems();
                    rgKAMSQueue.get_dataItems()[rowindex].set_selected(true);
                    ucKAMSQueueClientBind();
                    return false;
                }

                function rbClearFilters_OnClientClicking(sender, args) {                    
                    var rgKAMSQueue = $find("<%= rgKAMSQueue.ClientID%>");
                    var filterRow = $telerik.$(rgKAMSQueue.get_element()).find(".rgFilterRow");
                    var assess_date = $telerik.findElement(filterRow[0], "assessment_date");
                    var studName = $telerik.findElement(filterRow[0], "StudentName");
                    var schName = $telerik.findElement(filterRow[0], "name");
                    var status = $telerik.findControl(filterRow[0], "Status");
                    var ClmId = $telerik.findElement(filterRow[0], "ClaimId");
                    rgKAMSQueue.get_masterTableView().get_filterExpressions().clear();
                    //if (status.get_value() != "NEW") {
                    status.findItemByText("NEW").select();
                    //}
                    assess_date.value = "";
                    schName.value = "";
                    studName.value = "";
                    ClmId.value = "";                    
                    clearSelRecord = true;                    
                    BindQueues();
                }

                function ViewStudentsbrowserWinHeight() {
                    browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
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
                }
            </script>
        </telerik:RadScriptBlock>
        <div id="divInsurance" runat="server">
            <table id="tblKAMSQueue" runat="server" style="table-layout: fixed" onkeydown="return tblKAMSQueue_onkeydown(this,event);">
                <tr>
                    <td align="right">
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadButton ID="rbGetRecords" runat="server" Text="Get KAMS Queue - F8" AutoPostBack="false" OnClientClicked="rbGetRecords_OnClientClicked">
                                    </telerik:RadButton>
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbClearFilters" runat="server" Text="Clear Filter" AutoPostBack="false" OnClientClicking="rbClearFilters_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tblKAMSQueueGrid" runat="server" style="table-layout: fixed; overflow: scroll;" width="100%">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgKAMSQueue" runat="server" AllowFilteringByColumn="true"
                                        PagerStyle-AlwaysVisible="true" PageSize="100" AllowSorting="true" AllowPaging="true">
                                        <ClientSettings Selecting-AllowRowSelect="true">
                                            <ClientEvents OnCommand="rgKAMSQueue_OnCommand" OnGridCreated="rgKAMSQueue_OnGridCreated" 
                                                OnRowDataBound="rgKAMSQueue_OnRowDataBound"/>
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        </ClientSettings>
                                        <GroupingSettings CaseSensitive="false" />
                                        <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" 
                                            ClientDataKeyNames="SchoolName, StudentName, status,stuid, student_id, BirthDate, DOB, grpId ,Claim,DOS,HcId,amd_trmt_hdr_id, ClaimId, kams_id,ptyid,attid, hc_id, hc_name, assessment_date, icd_type">
                                            <NoRecordsTemplate>
                                                No Records to Display.
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" UniqueName="clientColumn"
                                                Display="true" AllowSorting="false">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgKAMS" runat="server" ImageUrl="~/Picture/ClaimHold.png"
                                                        ToolTip="Clients" Width="18px" Height="18px" OnClientClick="return imgKAMS_OnClientClick(this);" />
                                                </ItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn HeaderText="Assessment Date" DataField="assessment_date" AutoPostBackOnFilter="true"
                                                    SortExpression="assessment_date" AllowFiltering="true" FilterControlAltText="Filter AssesmentDate column"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%" UniqueName="assessment_date">
                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="50px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Font-Bold="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="School Name" DataField="SchoolName" AutoPostBackOnFilter="true"
                                                    SortExpression="SchoolName" AllowFiltering="true" FilterControlAltText="Filter SchoolName column"
                                                    CurrentFilterFunction="Contains" FilterControlWidth="85%" UniqueName="name">
                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Font-Bold="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Student Name" DataField="StudentName" AutoPostBackOnFilter="true"
                                                    SortExpression="StudentName" AllowFiltering="true" FilterControlAltText="Filter StudentName column"
                                                    CurrentFilterFunction="Contains" FilterControlWidth="90%" UniqueName="StudentName">
                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px"
                                                        Wrap="false" />                                                    
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Font-Bold="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn HeaderText="Status" DataField="status"
                                                    SortExpression="status" UniqueName="status" FilterControlWidth="30%">
                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="50px"
                                                        Wrap="false" />
                                                    <FilterTemplate>
                                                        </script>
                                                        <telerik:RadComboBox ID="rcbStatus" runat="server" Filter="StartsWith"
                                                            AutoPostBack="false" MarkFirstMatch="true"
                                                            OnClientSelectedIndexChanged="rcbFlag_OnClientSelectedIndexChanged" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="ALL" />
                                                                <telerik:RadComboBoxItem Text="NEW" Value="NEW" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="COMPLETED" Value="COMPLETED" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbKAMSINQueue" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "ALL") {
                                                                        tableView.filter("status", args.get_item().get_value(), "NoFilter");
                                                                    }
                                                                    else {
                                                                        tableView.filter("status", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <ClientItemTemplate>
                                                        #= status #
                                                    </ClientItemTemplate>
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" Font-Bold="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn HeaderText="Claim#" DataField="ClaimId" AutoPostBackOnFilter="true"
                                                    SortExpression="ClaimId" AllowFiltering="true" FilterControlAltText="Filter ClaimId column"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%" UniqueName="ClaimId">
                                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="70px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Font-Bold="false" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfKamsQueId" runat="server" />
                    </td>
                </tr>
            </table>
            <table id="tblError" runat="server" style="vertical-align: top; width: 100%">
                   <tr>
                     <td align="center">
                         <asp:Label ID="lblError" runat="server" ForeColor="Red" BackColor="White">
                     </asp:Label>
                  </td>
                  </tr>
           </table>
        </div>
        <div id="divKAMSClients" runat="server">
            <UC:ucKAMSClients ID="ucKAMSClients" runat="server" />
        </div>
    </form>
</body>
</html>
