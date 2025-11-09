<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewRepricingInvoice.aspx.vb" Inherits="PM_ViewRepricingInvoice" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmViewRepricingInvoice" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmInvoiceReceipts" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpViewRepricingInvoice" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock runat="server">
                <script type="text/javascript">
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        BindEmptyRepLocGrid();
                        $find("<%= rcbAppGroup.ClientID %>").get_inputDomElement().focus();
                        var rgViewRepricingInvoice = $find("<%= rgViewRepricingInvoice.ClientID %>");
                        rgViewRepricingInvoice.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgViewRepricingInvoice.get_element(), "lnkClearFilter").style.display = "none";
                        $find("<%= rdpFromDate.ClientID %>").get_dateInput().focus();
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

                    function rgViewRepricingInvoice_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindrgViewRepricingInvoice();
                            return false;
                        }
                    }

                    function lnkShowHideFilter_OnClientClick(sender) {
                        if (($find("<%= rdpFromDate.ClientID%>").get_selectedDate() == null) && ($find("<%= rdpToDate.ClientID%>").get_selectedDate() == null)) {
                            alert("Please select From Date and To Date");
                            return false;
                        }
                        else {
                            var rgViewRepricingInvoice = $find("<%= rgViewRepricingInvoice.ClientID %>");
                            if (sender.innerHTML == "Show Filter") {
                                $find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgViewRepricingInvoice.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                                rgViewRepricingInvoice_OnGridCreated($find("<%= rgViewRepricingInvoice.ClientID %>"), '');
                            }
                            else {
                                $find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView().hideFilterItem();
                                sender.innerHTML = "Show Filter";
                                $telerik.findElement($find("<%= rgViewRepricingInvoice.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                                ClearFilter();
                            }
                            return false;
                        }
                    }


                    function BindEmptyRepLocGrid() {
                        var rgViewRepricingInvoice = $find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView();
                        rgViewRepricingInvoice.clearSelectedItems();
                        rgViewRepricingInvoice.set_virtualItemCount(0);
                        rgViewRepricingInvoice.set_dataSource(new Array());
                        rgViewRepricingInvoice.dataBind();
                        rgViewRepricingInvoice_OnGridCreated($find("<%= rgViewRepricingInvoice.ClientID %>"), '');
                        return false;
                    }

                    function rgViewRepricingInvoice_OnRowDataBound(sender, args) {
                        var masterTableView = sender.get_masterTableView();
                        var lnkView = args.get_item().findElement("lnkView");
                        if (lnkView != null) {
                            args.get_item().findElement("lnkView").style.cursor = "";
                            args.get_item().findElement("lnkView").style.textDecoration = "underline";
                            args.get_item().findElement("lnkView").style.color = "blue";
                        }
                        var lnkDetails = args.get_item().findElement("lnkDetails");
                        if (lnkDetails != null) {
                            args.get_item().findElement("lnkDetails").style.cursor = "";
                            args.get_item().findElement("lnkDetails").style.textDecoration = "underline";
                            args.get_item().findElement("lnkDetails").style.color = "blue";
                        }
                    }

                    function rgViewRepricingInvoice_OnGridCreated(sender, args) {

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
                        var scrollArea = $find("<%= rgViewRepricingInvoice.ClientID %>").GridDataDiv;
                        var provdecidedHt = browserWinHeight * 0.9;
                        var decideHeight = 200;
                        var lnkShowHideFilter = $telerik.findElement($find("<% =rgViewRepricingInvoice.ClientID %>").get_element(), "lnkShowHideFilter")

                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + "px";
                                $find("<%= rgViewRepricingInvoice.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgViewRepricingInvoice.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }

                            else {
                                scrollArea.style.height = provdecidedHt + "px";
                                $find("<%= rgViewRepricingInvoice.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgViewRepricingInvoice.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                if (lnkShowHideFilter.innerHTML == "Hide Filter") {
                                    scrollArea.style.height = (browserWinHeight - decideHeight - 34) + "px";
                                }
                                else {
                                    scrollArea.style.height = browserWinHeight - decideHeight + "px";
                                }
                            }
                        }
                    }

                    function rbGetInvoice_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgViewRepGroup")) {
                            args.set_cancel(true);
                            return false;
                        }
                        BindrgViewRepricingInvoice();
                    }

                    //Bind Function
                    function BindrgViewRepricingInvoice() {
                        if ($telerik.findElement($find("<%= rgViewRepricingInvoice.ClientID %>").get_element(), "cbShowAll").checked == true) {
                            var flag = "Y";
                        }
                        else {
                            var flag = "N";
                        }
                        var GrpId = $find("<%= rcbAppGroup.ClientID %>").get_value();

                        if (($find("<%= rdpFromDate.ClientID%>").get_selectedDate() != null) && ($find("<%= rdpToDate.ClientID%>").get_selectedDate() != null)) {
                            $find("<%= ralpViewRepricingInvoice.ClientID %>").show("<%= tblViewRepricingInvoice.ClientID %>");
                            var masterTableView = $find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView();
                            PageMethods.GetViewRepricingInvoice(GrpId, $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy"), $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy"), flag, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetViewRepricingInvoiceSuccess, GetViewRepricingInvoiceFailure);
                        }
                        return false;
                    }

                    function GetViewRepricingInvoiceSuccess(ViewRepricingInvoiceList) {
                        var rgViewRepricingInvoice = $find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView();
                        if (ViewRepricingInvoiceList.length > 0) {
                            if (ViewRepricingInvoiceList[0].ErrMsg == "SUCCESS") {
                                rgViewRepricingInvoice.set_virtualItemCount(ViewRepricingInvoiceList[0].ViewRepRowCount);
                                rgViewRepricingInvoice.set_dataSource(ViewRepricingInvoiceList);
                                rgViewRepricingInvoice.dataBind();
                                rgViewRepricingInvoice_OnGridCreated($find("<%= rgViewRepricingInvoice.ClientID %>"), '');
                                rgViewRepricingInvoice.selectItem(rgViewRepricingInvoice.get_dataItems()[0].get_element());
                            }
                            else {
                                alert(ViewRepricingInvoiceList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyRepLocGrid();
                        }
                        $find("<%= ralpViewRepricingInvoice.ClientID %>").hide("<%= tblViewRepricingInvoice.ClientID %>");
                        return false;
                    }

                    function GetViewRepricingInvoiceFailure(result) {
                        $find("<%= ralpViewRepricingInvoice.ClientID %>").hide("<%= tblViewRepricingInvoice.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function lnkGetViewRepricing_OnClientClicking(sender, args) {
                        if (($find("<%= rdpFromDate.ClientID%>").get_selectedDate() == null) && ($find("<%= rdpToDate.ClientID%>").get_selectedDate() == null)) {
                            alert("Please select From Date and To Date");
                            return false;
                        }
                        if ($find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                            alert("Please enter some filter criteria");
                        }
                        else {
                            BindrgViewRepricingInvoice();
                        }
                        return false;
                    }

                    function lnkClearFilter_OnClientClick(sender) {
                        var rgViewRepricingInvoice = $find("<%= rgViewRepricingInvoice.ClientID %>");
                        ClearFilter();
                        return false;
                    }

                    function ClearFilter() {
                        var rgViewRepricingInvoice = $find("<%= rgViewRepricingInvoice.ClientID %>");
                        var filterRow = $telerik.$(rgViewRepricingInvoice.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "INV_ID").value = "";
                        $telerik.findElement(filterRow[0], "INVOICE_DATE").value = "";
                        $telerik.findElement(filterRow[0], "INVOICE_AMOUNT").value = "";
                        $telerik.findElement(filterRow[0], "WRITEOFF_AMOUNT").value = "";
                        $telerik.findElement(filterRow[0], "GRP_NUM").value = "";
                        $telerik.findElement(filterRow[0], "NAME").value = "";
                        $telerik.findElement(filterRow[0], "APPLIED_AMOUNT").value = "";
                        $telerik.findElement(filterRow[0], "OPEN_AMOUNT").value = "";
                        var rcbstatus = $telerik.findControl(filterRow[0], "rcbstatus");
                        if (rcbstatus.get_value() != "ALL")
                            rcbstatus.findItemByText("ALL").select();
                        rgViewRepricingInvoice.get_masterTableView().get_filterExpressions().clear();
                        BindrgViewRepricingInvoice();
                        return false;
                    }

                    function rgViewRepricingInvoice_onkeydown(sender, event) {
                        if (event.keyCode == 119) {
                            event.preventDefault();
                            if (document.activeElement.className == "riTextBox riFocused riHover")
                                document.activeElement.control.get_element().blur();
                            if (document.activeElement.className == "rgFilterBox")
                                document.activeElement.blur();
                            setTimeout(function () { $telerik.findElement($find("<%= rgViewRepricingInvoice.ClientID %>").get_element(), "lnkGetViewRepricing").click(); }, 200);
                        }
                        return false;
                    }

                    function imgRefresh_OnClientClick(sender) {
                        if (($find("<%= rdpFromDate.ClientID%>").get_selectedDate() == null) && ($find("<%= rdpToDate.ClientID%>").get_selectedDate() == null)) {
                            alert("Please select From Date and To Date");
                            return false;
                        }
                        else {
                            BindrgViewRepricingInvoice();
                        }
                        return false;
                    }

                    function cbShowAll_onclick(sender) {
                        if (($find("<%= rdpFromDate.ClientID%>").get_selectedDate() == null) && ($find("<%= rdpToDate.ClientID%>").get_selectedDate() == null)) {
                            alert("Please select From Date and To Date");
                            return false;
                        }
                        else {
                            BindrgViewRepricingInvoice();
                        }
                    }

                    //View Link
                    function lnkView_OnClientClick(sender) {
                        var rgViewRepricingInvoice = $find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView();
                        var rowindex = sender.parentNode.parentNode.rowIndex;
                        if (rgViewRepricingInvoice.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                            if (rgViewRepricingInvoice.get_dataItems().length > 0) {
                                rgViewRepricingInvoice.clearSelectedItems();
                                rgViewRepricingInvoice.selectItem(rowindex - 1);
                            }
                        }

                        $find("<%= ralpViewRepricingInvoice.ClientID %>").show("<%= tblViewRepricingInvoice.ClientID %>");
                        var RepinvId = $find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("INV_ID");
                        var newDate = new Date($find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("INVOICE_DATE"));
                        var InvDate = newDate.format("MMM-yyyy");                      
                        var paramlist = "+P_REPR_INV_ID=" + RepinvId;   
                        var destFileFormat = "pdf";
                        var destFileName = "RepricingInvoice";
                        PageMethods.RunTelerikReport(paramlist,destFileFormat,destFileName, RunReportSuccess, RunReportFailure);
                        return false;

                    }

                    //Details Link
                    function lnkDetails_OnClientClick(sender) {
                        var rgViewRepricingInvoice = $find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView();
                        var rowindex = sender.parentNode.parentNode.rowIndex;
                        if (rgViewRepricingInvoice.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                            if (rgViewRepricingInvoice.get_dataItems().length > 0) {
                                rgViewRepricingInvoice.clearSelectedItems();
                                rgViewRepricingInvoice.selectItem(rowindex - 1);
                            }
                        }
                        $find("<%= ralpViewRepricingInvoice.ClientID %>").show("<%= tblViewRepricingInvoice.ClientID %>");
                        var RepinvId = $find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("INV_ID");
                        var newDate = new Date($find("<%= rgViewRepricingInvoice.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("INVOICE_DATE"));
                        var InvDate = newDate.format("MMM-yyyy");
                        var paramlist = "+p_repr_inv_id=" + RepinvId;    
                        var destFileFormat = "xlsx";
                        var destFileName = "RepricingDetailsXls";
                        PageMethods.RunTelerikReport(paramlist,destFileFormat,destFileName, RunReportSuccess, RunReportFailure);
                        return false;
                    }

                    function RunReportSuccess(retVal) {
                        if (retVal.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                            $find("<%=rbFile.ClientID %>").click();
                        }
                        else {
                            $find("<%= ralpViewRepricingInvoice.ClientID %>").hide("<%= tblViewRepricingInvoice.ClientID %>");
                            alert(retVal.split("|")[0]);
                            return false;
                        }
                        $find("<%= ralpViewRepricingInvoice.ClientID %>").hide("<%= tblViewRepricingInvoice.ClientID %>");
                    }

                    function RunReportFailure(retVal) {
                        $find("<%= ralpViewRepricingInvoice.ClientID %>").hide("<%= tblViewRepricingInvoice.ClientID %>");
                        alert(retVal.get_message());
                    }

                    // OnClientKeyPressing
                    function OnClientKeyPressing(sender, args) {
                        if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                            sender.showDropDown();
                        }
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.get_highlightedItem().select();
                            }
                        }
                    }

                    // Group - Requesting
                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcb_OnClientItemsRequested(sender, args) {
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
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function rcbAppGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                    }

                    function rcbAppGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("");
                        }
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblViewRepricingInvoice" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <table width="1100px">
                            <tr>
                                <td valign="top" style="width: 60px;">
                                    <asp:Label ID="lblFromDate" runat="server" Text="From Date">
                                    </asp:Label>
                                </td>
                                <td valign="top" style="width: 120px;">
                                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px">
                                        <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblrdpFromDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </td>
                                <td valign="top" style="width: 52px;">
                                    <asp:Label ID="lblToDate" runat="server" Text="To Date">
                                    </asp:Label>
                                </td>
                                <td valign="top" style="width: 125px;">
                                    <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px">
                                        <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblrdpToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </td>
                                <td valign="top" style="width: 50px;">
                                    <asp:Label ID="lblGrpNum" Text="Group #" runat="server"></asp:Label>
                                </td>
                                <td valign="top" style="width: 130px;">
                                    <telerik:RadComboBox ID="rcbAppGroup" EmptyMessage="All Groups" runat="server" AppendDataBoundItems="true" TabIndex="3"
                                        OnClientKeyPressing="OnClientKeyPressing" Width="120px" DropDownWidth="350px"
                                        EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true"
                                        AutoPostBack="false" HighlightTemplatedItems="true" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                        OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientDropDownClosed="rcbAppGroup_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbAppGroup_OnClientSelectedIndexChanged" DataValueField="grp_id" DataTextField="grp_num">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 100px;">
                                                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 230px;">
                                                        <asp:Label ID="lblGroupName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 100px;">
                                                                            #= Text #
                                                                        </td>                                                                        
                                                                        <td align="left" style="width: 230px;">
                                                                            #= Attributes.name # 
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="../wsRepricingInv.asmx" Method="ActiveContractGrp">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="top" style="width: 310px;">
                                    <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px">
                                    </telerik:RadTextBox>
                                </td>
                                <td valign="top">
                                    <telerik:RadButton ID="rbGetInvoice" runat="server" TabIndex="4" AutoPostBack="false" ToolTip="Get Invoice" Width="100px"
                                        Text="Get Invoices" OnClientClicking="rbGetInvoice_OnClientClicking" ValidationGroup="vgViewRepGroup">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top" style="width: 100px;" colspan="2">
                                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ErrorMessage="Please select From Date"
                                        Display="Dynamic" ControlToValidate="rdpFromDate" ForeColor="Red" ValidationGroup="vgViewRepGroup"></asp:RequiredFieldValidator>
                                </td>
                                <td style="width: 100px;" colspan="3">
                                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ErrorMessage="Please select To Date"
                                        Display="Dynamic" ControlToValidate="rdpToDate" ForeColor="Red" ValidationGroup="vgViewRepGroup"></asp:RequiredFieldValidator>
                                    <asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpFromDate"
                                        ValidationGroup="vgViewRepGroup" ErrorMessage="To Date should be greater than From Date. "
                                        ForeColor="Red" ControlToValidate="rdpToDate" Operator="GreaterThanEqual" Display="Dynamic"></asp:CompareValidator>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgViewRepricingInvoice" runat="server" AllowFilteringByColumn="true" AllowSorting="true" AllowPaging="true"
                            PageSize="50" PagerStyle-AlwaysVisible="true" onkeydown="rgViewRepricingInvoice_onkeydown(this,event);" Width="100%">
                            <ClientSettings>
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnCommand="rgViewRepricingInvoice_OnCommand" OnGridCreated="rgViewRepricingInvoice_OnGridCreated"
                                    OnRowDataBound="rgViewRepricingInvoice_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView TableLayout="Fixed" Width="100%" ClientDataKeyNames="INV_ID,INVOICE_DATE,GRP_NUM" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                <NoRecordsTemplate>
                                    No records to display.
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table runat="server" width="100%">
                                        <tr>
                                            <td style="white-space: nowrap; width: 205px;">
                                                <asp:Label ID="lblInvoice" runat="server" Text="Invoices" />
                                            </td>
                                            <td style="width: 70%" align="center">
                                                <asp:LinkButton ID="lnkGetViewRepricing" runat="server" ToolTip="Get Invoices (F8)" Text="Get Invoices (F8)"
                                                    OnClientClick="return lnkGetViewRepricing_OnClientClicking(this);"
                                                    AutoPostBack="false" CommandName="Rebind">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="10px" style="white-space: nowrap; height: 12px">
                                                <asp:CheckBox ID="cbShowAll" runat="server" AutoPostBack="false" onclick="return cbShowAll_onclick(this);" />
                                            </td>
                                            <td valign="top" align="right" width="45px" style="white-space: nowrap;">
                                                <asp:Label ID="lblShowAll" runat="server" Text="Show Canceled Invoices" SkinID="NoBold"></asp:Label>
                                            </td>
                                            <td width="30px"></td>
                                            <td valign="top" style="white-space: nowrap; width: 80px;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td valign="top" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridTemplateColumn AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkView" runat="server" Text="View" ForeColor="Blue" OnClientClick="return lnkView_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </ItemTemplate>
                                        <HeaderStyle Width="25px" HorizontalAlign="Center" />
                                        <ItemStyle Width="25px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn AllowFiltering="false" UniqueName="Export">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkDetails" runat="server" Text="Details" ForeColor="Blue" OnClientClick="return lnkDetails_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </ItemTemplate>
                                        <HeaderStyle Width="25px" HorizontalAlign="Center" />
                                        <ItemStyle Width="25px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column" HeaderText="Group #"
                                        SortExpression="GRP_NUM" UniqueName="GRP_NUM" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                        FilterControlWidth="65px">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="50px" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="NAME" FilterControlAltText="Filter NAME column" HeaderText="Group Name"
                                        SortExpression="NAME" UniqueName="NAME" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                        FilterControlWidth="160px">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="90px" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="INV_ID" FilterControlAltText="Filter INV_ID column" HeaderText="Invoice #"
                                        SortExpression="INV_ID" UniqueName="INV_ID" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                        FilterControlWidth="65px">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="50px" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridDateTimeColumn FilterControlWidth="75px" FilterControlAltText="Filter INVOICE_DATE column"
                                        DataField="INVOICE_DATE" AutoPostBackOnFilter="true" HeaderText="Invoice Date"
                                        UniqueName="INVOICE_DATE" CurrentFilterFunction="EqualTo" SortExpression="INVOICE_DATE"
                                        DataFormatString="{0:MM-dd-yyyy}" FilterDateFormat="MM-dd-yyyy"
                                        DataType="System.DateTime" PickerType="None">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" />
                                        <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Center" Width="50px" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn DataField="INV_STATUS" FilterControlAltText="Filter INV_STATUS column" HeaderText="Status"
                                        SortExpression="INV_STATUS" UniqueName="INV_STATUS" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbstatus" runat="server" Filter="StartsWith" AutoPostBack="false"
                                                MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbstatus_OnClientSelectedIndexChanged"
                                                Width="100px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("INV_STATUS").CurrentFilterValue %>'>
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="APPROVED" Value="APPROVED" />
                                                    <telerik:RadComboBoxItem runat="server" Text="CANCELLED" Value="CANCELLED" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbstatus" runat="server">
                                                <script type="text/javascript">
                                                    function rcbstatus_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "ALL")
                                                            tableView.filter("INV_STATUS", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("INV_STATUS", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="50px" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="INVOICE_AMOUNT" DataType="System.Decimal"
                                        FilterControlAltText="Filter INVOICE_AMOUNT column" HeaderText="Invoice Amount" SortExpression="INVOICE_AMOUNT"
                                        UniqueName="INVOICE_AMOUNT" FilterControlWidth="80px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="55px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="55px" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="WRITEOFF_AMOUNT" DataType="System.Decimal"
                                        FilterControlAltText="Filter WRITEOFF_AMOUNT column" HeaderText="Writeoff Amount"
                                        SortExpression="WRITEOFF_AMOUNT" UniqueName="WRITEOFF_AMOUNT" FilterControlWidth="70px"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="55px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="55px" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="APPLIED_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter APPLIED_AMOUNT column"
                                        HeaderText="Applied Amount" SortExpression="APPLIED_AMOUNT" UniqueName="APPLIED_AMOUNT" FilterControlWidth="70px"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="55px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="55px" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="OPEN_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter OPEN_AMOUNT column"
                                        HeaderText="Open Amount" SortExpression="OPEN_AMOUNT" UniqueName="OPEN_AMOUNT" FilterControlWidth="70px"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="55px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="55px" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
