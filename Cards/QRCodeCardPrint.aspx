<%@ Page Language="VB" AutoEventWireup="false" CodeFile="QRCodeCardPrint.aspx.vb" Inherits="Cards_QRCodeCardPrint" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<!DOCTYPE html >

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        .tdPadding {
            padding-left: 0px !important;
        }
    </style>
</head>
<body>
    <form id="frmQRCodeCardPrint" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmQRCodeCardPrint" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpQRCodeCardPrint" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <%--   <telerik:RadAjaxManager ID="ramRules" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpQRCodeCardPrint" />
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                        </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>--%>
            <telerik:RadScriptBlock ID="rsbQRCodeCardPrint" runat="server">
                <script type="text/javascript" lang="javascript">
                    var browserWinHeight;
                    var alertFlag;
                    var removeItemVal = true;

                    function RedirectToWelcomeScreen() {
                        var url = location.href;
                        var urlparts = url.split("/");
                        var refloc = '';
                        if (urlparts[2].substr(9, 1) == ":") {
                            refloc = "/" + urparts[3];
                        }
                        window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                    }

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        $find("<%= ralpQRCodeCardPrint.ClientID  %>").show("<%= tblMainQRCodeCardPrint.ClientID %>");
                        BindEmptyQRCodeCardPrint();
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

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" && args.get_domEvent().keyCode == "13") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbHdrGroup_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function rcbHdrGroup_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbHdrGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            BindEmptyQRCodeCardPrint();
                        }
                    }

                    function rcbHdrGroup_OnClientSelectedIndexChanged(sender, args) {
                        ClearListItems();
                    }

                    function rcbSports_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function rcbSports_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function ClearListItems() {
                        $find("<%= rlbCardItems.ClientID%>").get_items().clear();
                        $find("<%= rlbCardItems.ClientID %>").commitChanges();
                        $find("<%= rbPrintCards.ClientID%>").set_text("Print (0)");
                    }

                    function rcbSports_OnClientSelectedIndexChanged(sender, args) {
                        ClearListItems();
                    }

                    function rbGetRecord_OnClientClicking(sender, args) {
                        if ($find("<%= rcbHdrGroup.ClientID %>").get_value() == "") {
                            ValidatorEnable(rfvQRCodeCardGrp, true);
                            return false;
                        }
                        $find("<%= ralpQRCodeCardPrint.ClientID  %>").show("<%= tblMainQRCodeCardPrint.ClientID %>");
                        BindQRCodeCardPrint();
                        $find("<%= ralpQRCodeCardPrint.ClientID  %>").hide("<%= tblMainQRCodeCardPrint.ClientID %>");
                    }

                    function BindQRCodeCardPrint() {
                        $find("<%= ralpQRCodeCardPrint.ClientID  %>").show("<%= tblMainQRCodeCardPrint.ClientID %>");
                        var rgQRCodePrint = $find("<%= rgQRCodePrint.ClientID%>").get_masterTableView();
                        removeItemVal = false;
                        if ($find("<%=rlbCardItems.ClientID %>").get_items().get_count() == 0) {
                            rgQRCodePrint.clearSelectedItems();
                        }
                        PageMethods.GetQRCodePrint($find("<%= rcbHdrGroup.ClientID %>").get_value(), $find("<%= rcbSports.ClientID %>").get_value(),
                            rgQRCodePrint.get_currentPageIndex(), rgQRCodePrint.get_pageSize(),
                            rgQRCodePrint.get_sortExpressions().toString(), rgQRCodePrint.get_filterExpressions().toList(),
                            GetQRCodeCardPrintSuccess, GetQRCodeCardPrintFailure);
                        return false;
                    }

                    function GetQRCodeCardPrintSuccess(result) {
                        var rgQRCodePrint = $find("<%= rgQRCodePrint.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgQRCodePrint.set_virtualItemCount(result[0].RowCount);
                                rgQRCodePrint.set_dataSource(result);
                                rgQRCodePrint.dataBind();
                                var rlbCardItems = $find("<%=rlbCardItems.ClientID %>");
                                if (rlbCardItems.get_items().get_count() != 0) {
                                    removeItemval = false;
                                    rgQRCodePrint.clearSelectedItems();
                                    for (dataItem = 0; dataItem < rgQRCodePrint.get_dataItems().length; dataItem++) {
                                        if (rlbCardItems.findItemByValue(rgQRCodePrint.get_dataItems()[dataItem].get_dataItem().stu_id) != null) {
                                            rgQRCodePrint.get_dataItems()[dataItem].set_selected(true);
                                        }
                                    }
                                }
                                removeItemval = true;
                            }
                            else {
                                $find("<%= ralpQRCodeCardPrint.ClientID %>").hide("<%= tblMainQRCodeCardPrint.ClientID %>");
                                alert(result[0].ErrMsg);
                                return false;
                            }
                        }
                        else {
                            BindEmptyQRCodeCardPrint();
                            $find("<%= ralpQRCodeCardPrint.ClientID %>").hide("<%= tblMainQRCodeCardPrint.ClientID %>");
                        }
                        rgQRCodePrint_OnGridCreated($find("<%= rgQRCodePrint.ClientID%>"), '');
                        $find("<%= ralpQRCodeCardPrint.ClientID %>").hide("<%= tblMainQRCodeCardPrint.ClientID %>");
                    }

                    function GetQRCodeCardPrintFailure(result) {
                        $find("<%= ralpQRCodeCardPrint.ClientID %>").hide("<%= tblMainQRCodeCardPrint.ClientID %>");
                        alert(result.get_message());
                    }

                    function BindEmptyQRCodeCardPrint() {
                        var rgQRCodePrint = $find("<%= rgQRCodePrint.ClientID %>").get_masterTableView();
                        rgQRCodePrint.set_virtualItemCount(0);
                        rgQRCodePrint.clearSelectedItems();
                        rgQRCodePrint.set_dataSource(new Array());
                        rgQRCodePrint.dataBind();
                        rgQRCodePrint_OnGridCreated($find("<%= rgQRCodePrint.ClientID%>"), '');
                        $find("<%= ralpQRCodeCardPrint.ClientID %>").hide("<%= tblMainQRCodeCardPrint.ClientID %>");
                    }


                    function rgQRCodePrint_OnGridCreated(sender, args) {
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
                        browserWinHeight = (browserWinHeight - 30);

                        var scrollArea = sender.GridDataDiv;
                        var provdecidedHt = browserWinHeight * 0.62;

                        if (provdecidedHt < 50)
                            provdecidedHt = 50;

                        if (scrollArea != null) {
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = provdecidedHt + "px";
                            }
                        }
                    }

                    function rgQRCodePrint_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if ($find("<%= rgQRCodePrint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Filter") {
                                BindQRCodeCardPrint();
                            }
                        }
                        return false;
                    }

                    // Added by Keerthiga K.A., Santhosh S -- Begin
                    function rgQRCodePrint_OnRowSelected(sender, args) {
                        if (removeItemval) {
                            var rlbCardItems = $find("<%= rlbCardItems.ClientID%>");
                            var button = $find("<%= rbPrintCards.ClientID%>");
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text("");
                            item.set_value(args.get_item().get_dataItem().stu_id);
                            rlbCardItems.trackChanges();
                            rlbCardItems.get_items().add(item);
                            rlbCardItems.commitChanges();
                            if (rlbCardItems.get_items().get_count() != 0) {
                                button.set_text("Print (" + rlbCardItems.get_items().get_count() + ")");
                            }
                        }
                    }

                    function rgQRCodePrint_OnRowDeselected(sender, args) {
                        if (removeItemval) {
                            var rlbCardItems = $find("<%= rlbCardItems.ClientID %>");
                            var button = $find("<%= rbPrintCards.ClientID%>");
                            var removeItem = rlbCardItems.findItemByValue(args.get_item().get_dataItem().stu_id);
                            if (removeItem != null) {
                                rlbCardItems.trackChanges();
                                rlbCardItems.get_items().remove(removeItem);
                                rlbCardItems.commitChanges();
                                if (rlbCardItems.get_items().get_count() != 0) {
                                    button.set_text("Print (" + rlbCardItems.get_items().get_count() + ")");
                                }
                                else {
                                    button.set_text("Print (0)");
                                }
                            }

                        }
                    }
                    // Added by Keerthiga K.A., Santhosh S -- End

                    function lnkQRCardPrintClearSelection_OnClientClick(sender, args) {
                         var rgQRCodePrint = $find("<%= rgQRCodePrint.ClientID %>");
                        rgQRCodePrint.get_masterTableView().clearSelectedItems();
                        ClearListItems();
                         return false;
                    }

                    function lnkQRCardPrintClearFilter_OnClientClick(sender, args) {
                        $find("<%= ralpQRCodeCardPrint.ClientID %>").show("<%= tblMainQRCodeCardPrint.ClientID %>");
                        ClearQRCode();
                        return false;
                    }

                    function ClearQRCode() {
                        var rgQRCodePrint = $find("<%= rgQRCodePrint.ClientID %>");
                        var filterRow = $telerik.$(rgQRCodePrint.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "stu_name").value = "";
                        $telerik.findElement(filterRow[0], "student_id").value = "";
                        $telerik.findElement(filterRow[0], "dob").value = "";
                        $telerik.findElement(filterRow[0], "sport").value = "";
                        $telerik.findElement(filterRow[0], "pos_description").value = "";
                        rgQRCodePrint.get_masterTableView().get_filterExpressions().clear();
                        if ($find("<%= rgQRCodePrint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            BindQRCodeCardPrint();
                        }
                        else {
                            BindEmptyQRCodeCardPrint();
                        }
                        $find("<%= ralpQRCodeCardPrint.ClientID %>").hide("<%= tblMainQRCodeCardPrint.ClientID %>");
                        return false;
                    }

                    function imgQRCodeCardPrintRefresh_OnClientClick(sender, args) {
                        if ($find("<%= rgQRCodePrint.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            BindQRCodeCardPrint();
                        }
                        else {
                            BindEmptyQRCodeCardPrint();
                        }
                        return false;
                    }

                    function rbPrintCards_OnClientClicking() {
                        var stuId = "";
                        var RepStuId = "";
                        var rlbSelCardItems = $find("<%= rlbCardItems.ClientID %>").get_items();
                        if (rlbSelCardItems.get_count() == 0) {
                            alert("Please select atleast one student to print");
                            return false;
                        }
                        else if (rlbSelCardItems.get_count() > 200) {
                            alert("You cannot print cards for more than 200 students");
                            return false;
                        }
                        else {
                            for (var dataItem = 0; dataItem < rlbSelCardItems.get_count(); dataItem++) {
                                stuId = rlbSelCardItems.getItem(dataItem).get_value();
                                if ((RepStuId != null) && (RepStuId != "")) {
                                    RepStuId += ",";
                                }
                                RepStuId += stuId;
                            }

                            $find("<%= ralpQRCodeCardPrint.ClientID  %>").show("<%= tblMainQRCodeCardPrint.ClientID %>");
                            var GrpId = $find("<%= rcbHdrGroup.ClientID%>").get_value();
                            var sport_id = $find("<%= rcbSports.ClientID%>").get_value();
                            var paramlist = "";
                            paramlist = "+P_STU_ID_LIST=" + RepStuId + "+P_GRP_ID=" + GrpId + "+P_SPORT_ID=" + sport_id + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value;
                            PageMethods.RunQRCodePrintReport(paramlist, GetReportFileNameSuccess, GetReportFileNameFailure)
                        }
                    }


                    function GetReportFileNameSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();

                        }
                        else {
                            alert(retval.split("|")[1]);
                            return false;
                        }

                        $find("<%= ralpQRCodeCardPrint.ClientID  %>").hide("<%= tblMainQRCodeCardPrint.ClientID %>");
                    }


                    function GetReportFileNameFailure(retVal) {
                        $find("<%= ralpQRCodeCardPrint.ClientID  %>").hide("<%= tblMainQRCodeCardPrint.ClientID %>");
                        alert(retVal.get_message());
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblMainQRCodeCardPrint" runat="server" width="100%">
                <tr>
                    <td>
                        <table id="tblQRCodeCardPrint" runat="server" width="70%">
                            <tr>
                                <td style="width: 40px; vertical-align: top;">
                                    <asp:Label ID="lblSchool" runat="server" Text="Group: ">
                                    </asp:Label>
                                </td>
                                <td style="width: 80px;">
                                    <telerik:RadComboBox ID="rcbHdrGroup" runat="server" DropDownWidth="340px" EnableLoadOnDemand="true"
                                        MarkFirstMatch="true" AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true"
                                        EmptyMessage="Select" HighlightTemplatedItems="true" Width="200px" DataValueField="grp_id" Filter="StartsWith"
                                        DataTextField="grp_num" OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequested="rcbHdrGroup_OnClientItemsRequested"
                                        OnClientItemsRequesting="rcbHdrGroup_OnClientItemsRequesting"
                                        OnClientDropDownClosed="rcbHdrGroup_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbHdrGroup_OnClientSelectedIndexChanged">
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
                                            <td align="left" style="width: 80px;">
                                                #= Text #
                                              </td>
                                              <td align="left" >
                                                    #= Attributes.name #     
                                               </td>
                                               
                                       </tr>
                                 </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="QRCodeCardPrint.aspx" Method="GetGroup">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblGrpMan" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    </br>
                    <asp:RequiredFieldValidator ID="rfvQRCodeCardGrp" runat="server" Display="Dynamic" ValidationGroup="vgQRCodeGrp"
                        ControlToValidate="rcbHdrGroup" ErrorMessage="Please select Group"
                        ForeColor="Red">
                    </asp:RequiredFieldValidator>
                                </td>
                                <td style="width: 40px; vertical-align: top;">
                                    <asp:Label ID="lblOwner" runat="server" Text="Sport: ">
                                    </asp:Label>
                                </td>
                                <td valign="top" style="width: 150px">
                                    <telerik:RadComboBox ID="rcbSports" runat="server" DataValueField="sport_id" DataTextField="description"
                                        EmptyMessage="All Sports" Width="200px" AutoPostBack="false" AppendDataBoundItems="true" Filter="StartsWith"
                                        OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="400px" EnableLoadOnDemand="true"
                                        MarkFirstMatch="true" OnClientItemsRequested="rcbSports_OnClientItemsRequested" OnClientItemsRequesting="rcbSports_OnClientItemsRequesting"
                                        EnableTextSelection="true" ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbSports_OnClientSelectedIndexChanged">
                                        <ClientItemTemplate>
                                            #= Text #
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="QRCodeCardPrint.aspx" Method="GetSports">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td style="width: 220px; vertical-align: top;">
                                    <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record" AutoPostBack="false"
                                        OnClientClicking="rbGetRecord_OnClientClicking">
                                    </telerik:RadButton>
                                    <asp:Label ID="lblError" runat="server"></asp:Label>
                                </td>
                            </tr>
                        </table>
                        <table id="tblgrid" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgQRCodePrint" runat="server" Width="70%" GridLines="None" AllowMultiRowSelection="true"
                                        AllowFilteringByColumn="true" AllowSorting="true" PageSize="50" AllowPaging="true">
                                        <ClientSettings Selecting-AllowRowSelect="true" Selecting-UseClientSelectColumnOnly="true">
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" FrozenColumnsCount="4" />
                                            <ClientEvents OnGridCreated="rgQRCodePrint_OnGridCreated" OnCommand="rgQRCodePrint_OnCommand" OnRowSelected="rgQRCodePrint_OnRowSelected"
                                                OnRowDeselected="rgQRCodePrint_OnRowDeselected" />
                                        </ClientSettings>
                                        <GroupingSettings CaseSensitive="false" />
                                        <MasterTableView AutoGenerateColumns="false" PageSize="50" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                            PagerStyle-PageSizes="10,20,50,100,200" AllowMultiColumnSorting="true" CommandItemDisplay="Top" ClientDataKeyNames="stu_id,ptyId,sport_id">
                                            <NoRecordsTemplate>
                                                <div style="text-align: left">
                                                    No records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblCmdItmQRCode" runat="server" width="100%">
                                                    <tr>
                                                        <td align="right" style="width: 98%; white-space: nowrap; vertical-align: top;">
                                                            <asp:LinkButton ID="lnkQRCardPrintClearSelection" runat="server" Text="Clear Selection" CommandName="ClearSelection"
                                                                OnClientClick="return lnkQRCardPrintClearSelection_OnClientClick(this);" />
                                                        </td>
                                                        <td align="right" style="width: 98%; white-space: nowrap; vertical-align: top;">
                                                            <asp:LinkButton ID="lnkQRCardPrintClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkQRCardPrintClearFilter_OnClientClick(this);" />
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; vertical-align: top;">
                                                            <asp:ImageButton ID="imgQRCodeCardPrintRefresh" runat="server" ToolTip="Refresh" Width="18px" Height="18px" ImageUrl="~/picture/Refresh.png"
                                                                OnClientClick="return imgQRCodeCardPrintRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridClientSelectColumn UniqueName="Sel" HeaderStyle-HorizontalAlign="Center" ItemStyle-Width="10px"
                                                    ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="25px" ItemStyle-VerticalAlign="Top">
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridBoundColumn DataField="stu_name" FilterControlAltText="Filter stu_name column"
                                                    HeaderText="Student Name" SortExpression="stu_name" AutoPostBackOnFilter="true" FilterControlWidth="87%"
                                                    UniqueName="stu_name" AllowFiltering="true" CurrentFilterFunction="Contains">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true"
                                                        Width="100px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="student_id" FilterControlAltText="Filter student_id column"
                                                    HeaderText="Student ID" SortExpression="student_id" AutoPostBackOnFilter="true" FilterControlWidth="87%"
                                                    UniqueName="student_id" AllowFiltering="true" CurrentFilterFunction="StartsWith"
                                                    AllowSorting="true">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true"
                                                        Width="100px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="dob" ItemStyle-Wrap="true"
                                                    FilterControlAltText="Filter dob column" AllowSorting="true" HeaderText="DOB"
                                                    SortExpression="dob" UniqueName="dob" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="80%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="70px" Wrap="true" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="70px" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="sport" FilterControlAltText="Filter sport column"
                                                    AllowSorting="true" HeaderText="Sport" SortExpression="sport" UniqueName="sport"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="100px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="pos_description" FilterControlAltText="Filter pos_description column"
                                                    AllowSorting="true" HeaderText="Sport Position" SortExpression="pos_description" UniqueName="pos_description"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="100px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadListBox ID="rlbCardItems" runat="server" Style="display: none; vertical-align: middle;">
                                    </telerik:RadListBox>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table id="tblPrintCard" runat="server" width="70%">
                                        <tr>
                                            <td align="center" width="11%">
                                                <telerik:RadButton ID="rbPrintCards" runat="server" Text="Print (0)" OnClientClicking="rbPrintCards_OnClientClicking"
                                                    AutoPostBack="false">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;"></telerik:RadButton>
                                                <asp:HiddenField ID="hfReportName" runat="server" />
                                                <asp:HiddenField ID="hfLogoPath" runat="server" />
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>

                        </table>
                    </td>
                </tr>
            </table>
        </div>
        <div id="divAttachment" runat="server">
            <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
        </div>
    </form>
</body>
</html>
