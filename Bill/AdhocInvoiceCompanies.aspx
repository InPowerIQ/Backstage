<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdhocInvoiceCompanies.aspx.vb" Inherits="Account_Company" %>

<!DOCTYPE html PUBLIC "//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formAdhocInvoiceCompanies" runat="server">
        <telerik:RadScriptManager ID="rsmAdhocInvoiceCompanies" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAdhocInvoiceCompanies" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampAdhocInvoiceCompanies" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnHidden">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="divLogo" LoadingPanelID="ralpAdhocInvoiceCompanies" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbAdhocInvoiceCompanies" runat="server">
            <script type="text/javascript">

                var browserWinHeight;

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    if ($find("<%=rgAdhocInvoiceCompanies.ClientID%>") != null) {
                        if ($telerik.findElement($find("<%=rgAdhocInvoiceCompanies.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%=rgAdhocInvoiceCompanies.ClientID%>").get_element(), "lnkShowHideFilter").click();
                        }
                    }
                    if (document.getElementById("<%=hfBlobFile.ClientID%>").value == "Y") {
                        rbsave();
                    }
                    if (!$find("<%= rwAdhocInvoiceCompanies.ClientID%>").isVisible())
                        BindRecordAdhocInvoiceCompanies();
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

                function rgAdhocInvoiceCompanies_OnCommand(sender, args) {

                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindRecordAdhocInvoiceCompanies();
                    }
                    if (args.get_commandName() == "Edit") {                        
                        var rgAdhocInvoiceCompanies = $find("<%= rgAdhocInvoiceCompanies.ClientID %>").get_masterTableView();
                        var editedIndex = args.get_commandArgument();
                        document.getElementById("<%= hfAdhocCompanyID.ClientID%>").value = rgAdhocInvoiceCompanies.get_dataItems()[editedIndex].get_dataItem()["adh_inv_comp_id"];
                        rgAdhocInvoiceCompanies.clearSelectedItems();
                        rgAdhocInvoiceCompanies.get_dataItems()[editedIndex].set_selected(true);
                        $find("<%= rtbCompanyName.ClientID %>").set_value(rgAdhocInvoiceCompanies.get_dataItems()[editedIndex].get_dataItem()["company_name"]);
                        $find("<%= rtbMailingAddress.ClientID %>").set_value(rgAdhocInvoiceCompanies.get_dataItems()[editedIndex].get_dataItem()["mailing_address_textbox"]);
                        $find("<%= rtbPayableTo.ClientID %>").set_value(rgAdhocInvoiceCompanies.get_dataItems()[editedIndex].get_dataItem()["payable_to_textbox"]);

                        if (rgAdhocInvoiceCompanies.get_dataItems()[editedIndex].get_dataItem()["contact_name"] == null)
                            $find("<%= rtbContactName.ClientID %>").set_value("");
                        else
                            $find("<%= rtbContactName.ClientID %>").set_value(rgAdhocInvoiceCompanies.get_dataItems()[editedIndex].get_dataItem()["contact_name"]);

                        if (rgAdhocInvoiceCompanies.get_dataItems()[editedIndex].get_dataItem()["contact_number"] == null)
                            $find("<%= rtbContactNumber.ClientID %>").set_value("");
                        else
                            $find("<%= rtbContactNumber.ClientID %>").set_value(rgAdhocInvoiceCompanies.get_dataItems()[editedIndex].get_dataItem()["contact_number"]);

                         if (rgAdhocInvoiceCompanies.get_dataItems()[editedIndex].get_dataItem()["logo"][0] == "") {
                            document.getElementById("<%= tdRadAsynUpload.ClientID%>").style.display = "";
                            document.getElementById("<%= tdLinkButton.ClientID%>").style.display = "none";
                        } else {
                            document.getElementById("<%= tdRadAsynUpload.ClientID%>").style.display = "none";
                            document.getElementById("<%= tdLinkButton.ClientID%>").style.display = "";
                        }

                        $find("<%=rwAdhocInvoiceCompanies.ClientID %>").set_title("Edit - " + rgAdhocInvoiceCompanies.get_selectedItems()[0].getDataKeyValue("company_name"));
                        $find("<%=rwAdhocInvoiceCompanies.ClientID %>").show();                       
                        $find("<%=rtbCompanyName.ClientID %>").focus();
                    }
                    if (args.get_commandName() == "Delete") {

                        var adh_inv_comp_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("adh_inv_comp_id");
                        var company_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("company_name");
                        if (confirm("Are you sure you want to delete this Company - " + company_name + "?")) {
                            PageMethods.ManageAdhocInvoiceCompaniesDetails("DELETE", "", "", "", "", "", "", adh_inv_comp_id, GetAddRecordAdhocInvoiceCompaniesSuccess, GetAddRecordAdhocInvoiceCompaniesFailure);

                        }
                    }
                }

                function rgAdhocInvoiceCompanies_OnGridCreated(sender, args) {

                    if (typeof (window.innerWidth) == 'number') {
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
                    if ($telerik.findElement($find("<%= rgAdhocInvoiceCompanies.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML == "Show Filter") {
                         decidedHt = browserWinHeight * 0.72;
                     }
                     else {
                         decidedHt = browserWinHeight - 36;
                         decidedHt = decidedHt * 0.69;
                     }

                     if (decidedHt < 50)
                         decidedHt = 50;
                     var scrollArea = $find("<%=rgAdhocInvoiceCompanies.ClientID %>").GridDataDiv;
                     var dataHeight = $find("<%=rgAdhocInvoiceCompanies.ClientID %>").get_masterTableView().get_element().clientHeight;
                     if (scrollArea != null) {

                         if (decidedHt > dataHeight) {
                             scrollArea.style.height = dataHeight + 17 + "px";
                             $find("<%= rgAdhocInvoiceCompanies.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAdhocInvoiceCompanies.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgAdhocInvoiceCompanies.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAdhocInvoiceCompanies.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgAdhocInvoiceCompanies_OnRowDataBound(sender, args) {

                    if (document.getElementById("<%= hfAdhocCompanyID.ClientID%>").value == args.get_dataItem()["adh_inv_comp_id"]) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }

                    var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                    var lnkLogo = args.get_item().findElement("lnkLogo");
                    if (args.get_item().get_dataItem().logo[0] != "") {
                        if (args.get_item().get_dataItem().logo.length > 0) {
                            if (lnkLogo != null) {
                                lnkLogo.style.display = "";
                            }
                        }
                    }
                    else {
                        lnkLogo.style.display = "None";
                    }
                }

                function BindEmptyAdhocInvoiceCompanies() {

                    var masterTableView = $find("<%= rgAdhocInvoiceCompanies.ClientID%>").get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgAdhocInvoiceCompanies_OnGridCreated($find("<%=rgAdhocInvoiceCompanies.ClientID %>"), '');
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    clearFilterAdhocInvoiceCompanies();
                    return false;
                }

                function lnkShowHideFilter_OnClientClick(sender) {

                    if (sender.innerHTML == "Show Filter") {
                        $find("<%=rgAdhocInvoiceCompanies.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%=rgAdhocInvoiceCompanies.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%=rgAdhocInvoiceCompanies.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%=rgAdhocInvoiceCompanies.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        clearFilterAdhocInvoiceCompanies();
                    }
                    return false;
                }

                function clearFilterAdhocInvoiceCompanies() {

                    var rgAdhocInvoiceCompanies = $find("<%=rgAdhocInvoiceCompanies.ClientID%>");
                    var filterRow = $telerik.$(rgAdhocInvoiceCompanies.get_element()).find(".rgFilterRow");
                    var company_name = $telerik.findElement(filterRow[0], "company_name");
                    var mailing_address = $telerik.findElement(filterRow[0], "mailing_address");
                    var payable_to = $telerik.findElement(filterRow[0], "payable_to");
                    var contact_name = $telerik.findElement(filterRow[0], "contact_name");
                    var contact_number = $telerik.findElement(filterRow[0], "contact_number");
                    rgAdhocInvoiceCompanies.get_masterTableView().get_filterExpressions().clear();
                    if (company_name.value != "" || mailing_address.value != "" || payable_to.value != "" || contact_name.value != "" || contact_number.value != "") {
                        BindRecordAdhocInvoiceCompanies();
                    }
                    company_name.value = "";
                    mailing_address.value = "";
                    payable_to.value = "";
                    contact_name.value = "";
                    contact_number.value = "";
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    BindRecordAdhocInvoiceCompanies();
                    return false;
                }

                function BindRecordAdhocInvoiceCompanies() {
                    $find("<%=ralpAdhocInvoiceCompanies.ClientID %>").show("<%=tblAdhocInvoiceCompanies.ClientID %>");
                    var masterTableView = $find("<%=rgAdhocInvoiceCompanies.ClientID%>").get_masterTableView();
                    PageMethods.GetAdhocInvoiceCompaniesRecord(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetAdhocInvoiceCompaniesRecordSuccess, GetAdhocInvoiceCompaniesRecordFailure);
                    return false;

                }

                function GetAdhocInvoiceCompaniesRecordSuccess(result) {
                    var rgAdhocInvoiceCompanies = $find("<%= rgAdhocInvoiceCompanies.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgAdhocInvoiceCompanies.set_virtualItemCount(result[0].RowCount);
                            rgAdhocInvoiceCompanies.set_dataSource(result);
                            rgAdhocInvoiceCompanies.clearSelectedItems();
                            rgAdhocInvoiceCompanies.dataBind();
                            if (document.getElementById("<%= hfAdhocCompanyID.ClientID %>").value == "")
                                rgAdhocInvoiceCompanies.selectItem(rgAdhocInvoiceCompanies.get_dataItems()[0].get_element());
                            else if (rgAdhocInvoiceCompanies.get_selectedItems().length == 0)
                                rgAdhocInvoiceCompanies.selectItem(rgAdhocInvoiceCompanies.get_dataItems()[0].get_element());
                            else
                                document.getElementById("<%= hfAdhocCompanyID.ClientID %>").value = "";
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyAdhocInvoiceCompanies();
                    }
                    rgAdhocInvoiceCompanies_OnGridCreated($find("<%= rgAdhocInvoiceCompanies.ClientID%>"), '');
                    $find("<%=ralpAdhocInvoiceCompanies.ClientID %>").hide("<%=tblAdhocInvoiceCompanies.ClientID %>");
                    return false;
                }

                function GetAdhocInvoiceCompaniesRecordFailure(result) {
                    $find("<%=ralpAdhocInvoiceCompanies.ClientID %>").hide("<%=tblAdhocInvoiceCompanies.ClientID %>");
                    alert(result[0].ErrMsg);
                    return false;
                }

                function AddAdhocInvoiceCompaniesRecord_OnClientClick(sender, args) {
                    document.getElementById("<%=hfAdhocCompanyID.ClientID%>").value = "";
                    $find("<%=rtbCompanyName.ClientID%>").set_value("");
                    $find("<%=rtbMailingAddress.ClientID%>").set_value("");
                    $find("<%=rauLogo.ClientID%>").value = "";
                    $find("<%=rtbPayableTo.ClientID%>").set_value("");
                    $find("<%=rtbContactName.ClientID%>").set_value("");
                    $find("<%=rtbContactNumber.ClientID%>").set_value("");
                    var masterTableView = $find("<%=rgAdhocInvoiceCompanies.ClientID%>").get_masterTableView();
                    $find("<%= rwAdhocInvoiceCompanies.ClientID%>").set_title("Add Company");
                    $find("<%= rauLogo.ClientID%>").set_visible(true);
                    document.getElementById("<%= tdRadAsynUpload.ClientID%>").style.display = "";
                    document.getElementById("<%= tdLinkButton.ClientID%>").style.display = "none";
                    $find("<%=rwAdhocInvoiceCompanies.ClientID%>").show();
                    $telerik.findControl(document, "rtbCompanyName").focus();
                    return false;
                }

                function rbSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgAdhocInvoiceCompanies")) {
                        args.set_cancel(true);
                    }
                    else {
                        var upload = $find("<%= rauLogo.ClientID %>");
                        if (upload.getUploadedFiles().length == 0) {
                            if (document.getElementById("<%= hfFileName.ClientID%>").value != "LOGO_DEL")
                                document.getElementById("<%= hfFileName.ClientID%>").value = "";
                            rbsave();
                        }
                        else {
                            $find("<%= rbLogo.ClientID%>").click();
                        }
                    }
                }

                function rbsave() {
                    var mode = "";
                    $find("<%=ralpAdhocInvoiceCompanies.ClientID %>").show("<%=rwAdhocInvoiceCompanies.ClientID %>");
                    var company_name = $telerik.findControl(document, "rtbCompanyName").get_value();
                    var mailing_address = $telerik.findControl(document, "rtbMailingAddress").get_value();
                    var logo = document.getElementById("<%=hfFileName.ClientID%>").value;
                    var payable_to = $telerik.findControl(document, "rtbPayableTo").get_value();
                    var contact_name = $telerik.findControl(document, "rtbContactName").get_value();
                    var contact_number = $telerik.findControl(document, "rtbContactNumber").get_value();
                    if (document.getElementById("<%=hfAdhocCompanyID.ClientID%>").value == "")
                        mode = "INSERT";
                    else
                        mode = "UPDATE";
                    PageMethods.ManageAdhocInvoiceCompaniesDetails(mode, company_name, mailing_address, payable_to, logo, contact_name, contact_number,
                        document.getElementById("<%=hfAdhocCompanyID.ClientID%>").value, GetAddRecordAdhocInvoiceCompaniesSuccess, GetAddRecordAdhocInvoiceCompaniesFailure);
                    return false;
                }
                function GetAddRecordAdhocInvoiceCompaniesSuccess(result) {

                    $find("<%=ralpAdhocInvoiceCompanies.ClientID %>").hide("<%=rwAdhocInvoiceCompanies.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfAdhocCompanyID.ClientID%>").value = result.split("|")[1];
                        document.getElementById("<%=hfBlobFile.ClientID%>").value = "N";
                        $find("<%=rwAdhocInvoiceCompanies.ClientID%>").close();
                        BindRecordAdhocInvoiceCompanies();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function GetAddRecordAdhocInvoiceCompaniesFailure(result) {
                    $find("<%=ralpAdhocInvoiceCompanies.ClientID %>").hide("<%=tblAdhocInvoiceCompanies.ClientID %>");
                    alert(result.get_message());
                }

                function rbCancel_OnClientClicked(sender, args) {
                    $find("<%=rwAdhocInvoiceCompanies.ClientID %>").close();
                    return false;
                }

                function rauLogo_OnClientFileUploadFailed(sender, args) {
                    alert("Problem while uploading. Please contact Administrator");
                }

                function lnkLogo_OnClientClick(sender, id) {
                    var rgAdhocInvoiceCompanies = $find("<%= rgAdhocInvoiceCompanies.ClientID%>").get_masterTableView();
                    if (id == "lnkLogo") {
                        var index = sender.parentElement.parentElement.rowIndex - 1;
                        rgAdhocInvoiceCompanies.clearSelectedItems();
                        rgAdhocInvoiceCompanies.get_dataItems()[index].set_selected(true);
                    }
                    document.getElementById("<%= hfSelectedCompID.ClientID%>").value = rgAdhocInvoiceCompanies.get_selectedItems()[0].getDataKeyValue("adh_inv_comp_id");
                    $find("<%=rwLogo.ClientID%>").show();
                    $find("<%=rwLogo.ClientID%>").set_title("Logo - " + rgAdhocInvoiceCompanies.get_selectedItems()[0].getDataKeyValue("company_name"));
                    document.getElementById("<%=btnHidden.ClientID%>").click();
                    return false;
                }

                function imgDel_OnClientClick(sender) {
                    document.getElementById("<%= hfFileName.ClientID%>").value = "LOGO_DEL";
                    document.getElementById("<%= tdLinkButton.ClientID%>").style.display = "none";
                    document.getElementById("<%= tdRadAsynUpload.ClientID%>").style.display = "";
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblAdhocInvoiceCompanies" runat="server" style="table-layout: fixed" width="100%">
                <tr>
                    <td style="width: 50px; vertical-align: top;">
                        <telerik:RadGrid ID="rgAdhocInvoiceCompanies" runat="server" AllowMultiColumnSorting="true" GridLines="None"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                            Width="100%" AllowSorting="true" PageSize="50" AllowPaging="true">
                            <PagerStyle AlwaysVisible="true" />
                            <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnGridCreated="rgAdhocInvoiceCompanies_OnGridCreated" OnCommand="rgAdhocInvoiceCompanies_OnCommand"
                                    OnRowDataBound="rgAdhocInvoiceCompanies_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true" ClientDataKeyNames="adh_inv_comp_id, company_name, mailing_address, payable_to, logo, contact_name, contact_number"
                                TableLayout="Fixed">
                                <NoRecordsTemplate>
                                    <center>
                                        No Records to Display
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table style="width: 100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="ibAddCompany" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    OnClientClick="return AddAdhocInvoiceCompaniesRecord_OnClientClick(this);" ToolTip="Add Company" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbAddCompany" runat="server" OnClientClick="return AddAdhocInvoiceCompaniesRecord_OnClientClick(this);"
                                                    Text="Add Company " ToolTip="Add Company" SkinID="NoBold"></asp:LinkButton>

                                            </td>
                                            <td align="right" style="white-space: nowrap">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px;">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);"></asp:ImageButton>
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton"
                                        UniqueName="EditCommandColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="30px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn AllowSorting="true" HeaderText="Company Name" FilterControlWidth="70%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="company_name">
                                        <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="90px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn AllowSorting="true" HeaderText="Mailing Address" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" DataField="mailing_address">
                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn AllowSorting="true" HeaderText="Payable To" FilterControlWidth="70%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="payable_to">
                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="true" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn AllowSorting="true" HeaderText="Logo" DataField="logo"
                                        UniqueName="imgLogo" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnkLogo" runat="server" ForeColor="blue" Text="View" OnClientClick="return lnkLogo_OnClientClick(this,'lnkLogo')">
                                            </asp:LinkButton>
                                        </ItemTemplate>
                                        <HeaderStyle Width="45px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="45px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn AllowSorting="true" HeaderText="Contact Name" FilterControlWidth="70%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataField="contact_name">
                                        <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="90px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn AllowSorting="true" HeaderText="Contact Number" FilterControlWidth="70%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataField="contact_number">
                                        <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="90px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                        ConfirmTextFormatString="Are you sure you want to delete this Company Details - {0}?">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwAdhocInvoiceCompanies" runat="server" Modal="true" VisibleStatusbar="false" Behaviors="Move,Close" Width="700px"
                            KeepInScreenBounds="true" Height="290px">
                            <ContentTemplate>
                                <table>
                                    <tr>
                                        <td style="white-space: nowrap;" align="left" valign="top">
                                            <asp:Label ID="lblCompanyName" runat="server" Text="Company Name: "></asp:Label>
                                        </td>
                                        <td colspan="3" style="white-space: nowrap" align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbCompanyName" runat="server" TabIndex="1" Width="533px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" Style="text-transform: uppercase;">
                                            </telerik:RadTextBox>

                                            <asp:Label ID="lblCompNameVal" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvCompanyName" runat="server" Display="Dynamic"
                                                ErrorMessage="</br> Please enter Company Name" ForeColor="Red" ValidationGroup="vgAdhocInvoiceCompanies"
                                                ControlToValidate="rtbCompanyName">
                                            </asp:RequiredFieldValidator>

                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top" style="white-space: nowrap;">
                                            <asp:Label ID="lblMailingAddress" runat="server" Text="Mailing Address: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="white-space: nowrap; width: 230px;">
                                            <telerik:RadTextBox ID="rtbMailingAddress" runat="server" TabIndex="2" Width="200px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                MaxLength="255" Style="text-transform: uppercase;" TextMode="MultiLine" Wrap="true" Height="70px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblMailVal" runat="server" ForeColor="Red" Text="*" SkinID="custom" Style="vertical-align: top;">
                                            </asp:Label>

                                            <asp:RequiredFieldValidator ID="rfvMailingAddress" runat="server" Display="Dynamic" Width="300px"
                                                ErrorMessage="</br> Please enter Mailing Address " ForeColor="Red" ValidationGroup="vgAdhocInvoiceCompanies"
                                                ControlToValidate="rtbMailingAddress">
                                            </asp:RequiredFieldValidator>

                                        </td>
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblPayableTo" runat="server" Text="Payable To: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbPayableTo" runat="server" TabIndex="3" Width="200px" onkeydown="PreventBackSpaceTemp(this, event);" TextMode="MultiLine"
                                                MaxLength="255" Style="text-transform: uppercase;" Height="70px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblPayToVal" runat="server" ForeColor="Red" Text="*" SkinID="custom" Style="vertical-align: top;">
                                            </asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvPayableTo" runat="server" Display="Dynamic"
                                                ErrorMessage="</br>Please enter Payable To " ForeColor="Red" ValidationGroup="vgAdhocInvoiceCompanies"
                                                ControlToValidate="rtbPayableTo">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblContactName" runat="server" Text="Contact Name: "></asp:Label>
                                        </td>
                                        <td style="white-space: nowrap" align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbContactName" runat="server" TabIndex="5" Width="200px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td align="left" valign="top" style="white-space: nowrap">
                                            <asp:Label ID="lblContactNumber" runat="server" Text="Contact Number: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbContactNumber" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="6" Width="200px" MaxLength="60" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top">
                                            <asp:Label ID="Logo" runat="server" Text="Logo: "></asp:Label>
                                        </td>
                                        <td colspan="2" id="tdRadAsynUpload" runat="server" align="left" valign="top" style="display: none">
                                            <telerik:RadAsyncUpload ID="rauLogo" runat="server" OnClientValidationFailed="rauLogo_OnClientFileUploadFailed"
                                                Localization-Select="Add Logo" TabIndex="4" MaxFileInputsCount="1" Width="300px"
                                                ToolTip="Click to upload Logo">
                                            </telerik:RadAsyncUpload>
                                        </td>
                                        <td id="tdLinkButton" runat="server" align="left" valign="top" style="display: none">
                                            <asp:LinkButton ID="lnkDelLogo" runat="server" ForeColor="blue" Text="Logo" Width="40px" OnClientClick="return lnkLogo_OnClientClick(this,'lnkDelLogo');"></asp:LinkButton>
                                            <asp:ImageButton ID="imgDel" runat="server" ImageUrl="~/Picture/Delete.gif" ToolTip="Delete Logo" Style="vertical-align: middle;" OnClientClick="return imgDel_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4" align="center" style="padding-top: 20px">
                                            <telerik:RadButton ID="rbAdhocInvoiceCompaniesSave" runat="server" Text="Save" AutoPostBack="false"
                                                ToolTip="Save" TabIndex="7" Width="65px" OnClientClicking="rbSave_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbAdhocInvoiceCompaniesCancel" runat="server" Text="Cancel" TabIndex="8" AutoPostBack="false" ToolTip="Cancel" Width="65px"
                                                OnClientClicked="rbCancel_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfAdhocCompanyID" runat="server" />
                        <asp:HiddenField ID="hfFileName" runat="server" />
                        <asp:HiddenField ID="hfBlobFile" runat="server" Value="N" />
                        <asp:HiddenField ID="hfSelectedCompID" runat="server" Value="" />
                        <telerik:RadButton ID="rbLogo" runat="server" Style="display: none" OnClick="rbLogo_Click"></telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwLogo" runat="server" Modal="true" VisibleStatusbar="false" AutoSize="true"
                            KeepInScreenBounds="true" Behaviors="Move,close">
                            <ContentTemplate>
                                <div id="divLogo" runat="server">
                                    <telerik:RadBinaryImage ID="rbiImgLogo" runat="server" Height="200" Width="200" AutoAdjustImageControlSize="false" />
                                </div>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <asp:Button ID="btnHidden" runat="server" Style="display: none" />
        </div>
    </form>
</body>
</html>
