<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SearchNetwork.aspx.vb" Inherits="Enroll_SearchNetwork" %>

<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmSrchNet" runat="server">
    <telerik:RadScriptManager ID="rsmSearchNetwork" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpSearchNetwork" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramSearchNetwork" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblSrchNet">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblSrchNet" LoadingPanelID="ralpSearchNetwork" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbEnrollment" runat="server">
        <script type="text/javascript" language="javascript">
            var browserWinHeight;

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

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                    EmptyAddressGrid();
                    EmptyInsuredGrid();
                    EmptyNetworkGrid();
                    EmptyNotesGrid();
                }

                if ($telerik.findElement($find("<%= rgAddresses.ClientID%>").get_element(), "lnkShowFilter").innerHTML = "Hide Filter")
                    $telerik.findElement($find("<%= rgAddresses.ClientID%>").get_element(), "lnkShowFilter").click();
                if ($telerik.findElement($find("<%= rgInsured.ClientID%>").get_element(), "lnkInsShowFilter").innerHTML = "Hide Filter")
                    $telerik.findElement($find("<%= rgInsured.ClientID%>").get_element(), "lnkInsShowFilter").click();
                if ($telerik.findElement($find("<%= rgNetwork.ClientID%>").get_element(), "lnkNetShowFilter").innerHTML = "Hide Filter")
                    $telerik.findElement($find("<%= rgNetwork.ClientID%>").get_element(), "lnkNetShowFilter").click();
                if ($telerik.findElement($find("<%= rgNotes.ClientID%>").get_element(), "lnkNotShowFilter").innerHTML = "Hide Filter")
                    $telerik.findElement($find("<%= rgNotes.ClientID%>").get_element(), "lnkNotShowFilter").click();
            }

            function imgFind_OnClientClicked(sender) {
                ucPartySearch();
                return false;
            }

            function ucPartySearchReturn(ptyID, stuFlag, stuid, StudentId) {
                PageMethods.GetPartyDetails(ptyID, GetPartyDetailsSuccess, GetPartyDetailsFailure);
            }

            function GetPartyDetailsSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfSelectPtyID.ClientID %>").value = result.split("|")[1];
                    $find("<%= rtbSSN.ClientID%>").set_value(result.split("|")[2]);
                    $find("<%= rtbName.ClientID%>").set_value(result.split("|")[4]);
                    $find("<%= rtbFirstName.ClientID%>").set_value(result.split("|")[3]);
                    $find("<%= rtbDOB.ClientID%>").set_value(result.split("|")[5]);
                    BindAddressGrid();
                }
                else {
                    alert(result.split("|")[1]);
                }
            }

            function GetPartyDetailsFailure(result) {
                alert(result.get_message());
            }

            function EmptyAddressGrid() {
                var rgAddresses = $find("<%= rgAddresses.ClientID%>").get_masterTableView();
                rgAddresses.clearSelectedItems();
                rgAddresses.set_virtualItemCount(0);
                rgAddresses.set_dataSource(new Array());
                rgAddresses.dataBind();
                rgAddresses_OnGridCreated($find("<%= rgAddresses.ClientID %>"), '');
            }

            function BindAddressGrid() {
                var masterTableView = $find("<%= rgAddresses.ClientID%>").get_masterTableView();
                $find("<%=ralpSearchNetwork.ClientID %>").show("<%=tblSrchNet.ClientID %>");
                PageMethods.GetAddressesList(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetAddressesSuccess, GetAddressesFailure);
                return false;
            }

            function GetAddressesSuccess(AddressesList) {
                var rgAddresses = $find("<%= rgAddresses.ClientID%>").get_masterTableView();
                if (AddressesList.length > 0) {
                    if (AddressesList[0].ErrMsg == "SUCCESS") {
                        rgAddresses.set_dataSource(AddressesList);
                        rgAddresses.dataBind();
                        rgAddresses_OnGridCreated($find("<%= rgAddresses.ClientID %>"), '');
                        rgAddresses.selectItem(rgAddresses.get_dataItems()[0].get_element());
                        BindInsuredGrid();
                    }
                    else {
                        alert(AddressesList[0].ErrMsg);
                    }
                }
                else {
                    EmptyAddressGrid();
                }
                $find("<%=ralpSearchNetwork.ClientID %>").hide("<%=tblSrchNet.ClientID %>");
            }

            function GetAddressesFailure(result) {
                alert(result.get_message());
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
            }

            function Resizewindow() {
                browserWinHeight = document.body.clientHeight;
                if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }
            }

            function rgAddresses_OnGridCreated(sender, args) {
                Resizewindow();
                var otherCtrlHt = 52;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.1;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rgAddresses_OnCommand(sender, args) {
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select Party");
                        args.set_cancel(true);
                    }
                    else
                        BindAddressGrid();
                }
                args.set_cancel(true);
            }

            function rgAddresses_OnRowDataBound(sender, args) {
                var cbActive = args.get_item().findElement("cbActive");

                if (cbActive != null) {
                    if (args.get_dataItem()["Active_Flag"] == "Y")
                        cbActive.checked = true;
                    else
                        cbActive.checked = false;
                }
            }

            function imgAddRefresh_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                    alert("Please select Party");
                }
                else {
                    BindAddressGrid();
                }
                return false;
            }

            function lnkShowFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select Party");
                        return false;
                    }
                    else {
                        $find('<%= rgAddresses.ClientID%>').get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAddresses.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                    }
                }
                else {
                    $find('<%= rgAddresses.ClientID%>').get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgAddresses.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                    ClearAddFilter();
                }
                return false;
            }

            function lnkClearFilter_OnClientClick(sender) {
                ClearAddFilter();
                return false;
            }

            function ClearAddFilter() {
                var rgAddresses = $find("<%= rgAddresses.ClientID%>");
                var filterRow = $telerik.$(rgAddresses.get_element()).find(".rgFilterRow");
                var AddTypCode = $telerik.findElement(filterRow[0], "Add_Type_Code");
                var Address_1 = $telerik.findElement(filterRow[0], "Address_1");
                var Address_2 = $telerik.findElement(filterRow[0], "Address_2");
                var City = $telerik.findElement(filterRow[0], "City");
                var State = $telerik.findElement(filterRow[0], "State");
                var Zip = $telerik.findElement(filterRow[0], "Zip");
                var EffDate = $telerik.findElement(filterRow[0], "Effective_Date");
                var ActiveFlag = $telerik.findControl(filterRow[0], "rcbActiveFlag");
                var TermDate = $telerik.findElement(filterRow[0], "Termination_Date");

                rgAddresses.get_masterTableView().get_filterExpressions().clear();

                if (AddTypCode.value != "" || Address_1.value != "" || Address_2.value != "" || City.value != "" || State.value != "" || Zip.value != "" || EffDate.value != "" || ActiveFlag.get_value() != "All" || TermDate.value != "") {
                    if ($find("<%= rgAddresses.ClientID%>").get_masterTableView().get_selectedItems().length > 0)
                        BindAddressGrid();
                }

                AddTypCode.value = "";
                Address_1.value = "";
                Address_2.value = "";
                City.value = "";
                State.value = "";
                Zip.value = "";
                EffDate.value = "";
                if (ActiveFlag.get_value() != "All")
                    ActiveFlag.findItemByText("All").select();
                TermDate.value = "";
            }

            function rgInsured_OnGridCreated(sender, args) {
                Resizewindow();
                var otherCtrlHt = 450;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.70;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rgInsured_OnCommand(sender, args) {
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select Party");
                        args.set_cancel(true);
                    }
                    else
                        BindInsuredGrid();
                }
                args.set_cancel(true);
            }

            function rgInsured_OnRowSelected(sender, args) {
                BindNetworkGrid();
                BindNotesGrid();
                return false;
            }

            function EmptyInsuredGrid() {
                var rgInsured = $find("<%= rgInsured.ClientID%>").get_masterTableView();
                rgInsured.clearSelectedItems();
                rgInsured.set_virtualItemCount(0);
                rgInsured.set_dataSource(new Array());
                rgInsured.dataBind();
                rgInsured_OnGridCreated($find("<%= rgInsured.ClientID %>"), '');
            }

            function BindInsuredGrid() {
                var masterTableView = $find("<%= rgInsured.ClientID%>").get_masterTableView();
                $find("<%=ralpSearchNetwork.ClientID %>").show("<%=tblSrchNet.ClientID %>");
                PageMethods.GetInsuredList(document.getElementById("<%= hfSelectPtyID.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetInsuredSuccess, GetInsuredFailure);
                return false;
            }

            function GetInsuredSuccess(InsuredList) {
                var rgInsured = $find("<%= rgInsured.ClientID%>").get_masterTableView();
                if (InsuredList.length > 0) {
                    if (InsuredList[0].ErrMsg == "SUCCESS") {
                        rgInsured.set_virtualItemCount(InsuredList[0].RowCount);
                        rgInsured.set_dataSource(InsuredList);
                        rgInsured.dataBind();
                        rgInsured_OnGridCreated($find("<%= rgInsured.ClientID %>"), '');
                        rgInsured.selectItem(rgInsured.get_dataItems()[0].get_element());
                        $find("<%=ralpSearchNetwork.ClientID %>").hide("<%=tblSrchNet.ClientID %>");
                    }
                    else {
                        alert(InsuredList[0].ErrMsg);
                    }
                }
                else {
                    EmptyInsuredGrid();
                }
                $find("<%=ralpSearchNetwork.ClientID %>").hide("<%=tblSrchNet.ClientID %>");
            }

            function GetInsuredFailure(result) {
                alert(result.get_message());
            }

            function lnkInsShowFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select Party");
                        return false;
                    }
                    else {
                        $find('<%= rgInsured.ClientID%>').get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgInsured.ClientID%>").get_element(), "lnkInsClearFilter").style.display = "";
                    }
                }
                else {
                    $find('<%= rgInsured.ClientID%>').get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgInsured.ClientID%>").get_element(), "lnkInsClearFilter").style.display = "none";
                    ClearInsFilter();
                }
                return false;
            }

            function lnkInsClearFilter_OnClientClick(sender) {
                ClearInsFilter();
                return false;
            }

            function imgInsRefresh_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                    alert("Please select Party");
                }
                else
                    BindInsuredGrid();
                return false;
            }

            function ClearInsFilter() {
                var rgInsured = $find("<%= rgInsured.ClientID%>");
                var filterRow = $telerik.$(rgInsured.get_element()).find(".rgFilterRow");
                var RelCode = $telerik.findElement(filterRow[0], "Rel_Code");
                var Name = $telerik.findElement(filterRow[0], "Name");
                var FirstName = $telerik.findElement(filterRow[0], "FirstName");
                var DOB = $telerik.findElement(filterRow[0], "DOB");
                var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
                var Network = $telerik.findElement(filterRow[0], "Network");
                var EffDate = $telerik.findElement(filterRow[0], "EffDate");
                var TermDate = $telerik.findElement(filterRow[0], "TermDate");
                var GrpName = $telerik.findElement(filterRow[0], "GrpName");

                rgInsured.get_masterTableView().get_filterExpressions().clear();

                if (RelCode.value != "" || Name.value != "" || FirstName.value != "" || DOB.value != "" || GrpNum.value != "" || Network.value != "" || EffDate.value != "" || TermDate.value != "" || GrpName.value != "") {
                    if ($find("<%= rgInsured.ClientID%>").get_masterTableView().get_selectedItems().length > 0)
                        BindInsuredGrid();
                }

                RelCode.value = "";
                Name.value = "";
                FirstName.value = "";
                DOB.value = "";
                GrpNum.value = "";
                Network.value = "";
                EffDate.value = "";
                TermDate.value = "";
                GrpName.value = "";
            }

            function rgNetwork_OnGridCreated(sender, args) {
                Resizewindow();
                var otherCtrlHt = 480;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.70;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rgNetwork_OnCommand(sender, args) {
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select Party");
                        args.set_cancel(true);
                    }
                    else
                        BindNetworkGrid();
                }
                args.set_cancel(true);
            }

            function EmptyNetworkGrid() {
                var rgNetwork = $find("<%= rgNetwork.ClientID%>").get_masterTableView();
                rgNetwork.clearSelectedItems();
                rgNetwork.set_virtualItemCount(0);
                rgNetwork.set_dataSource(new Array());
                rgNetwork.dataBind();
                rgNetwork_OnGridCreated($find("<%= rgNetwork.ClientID %>"), '');
            }

            function BindNetworkGrid() {
                var masterTableView = $find("<%= rgNetwork.ClientID%>").get_masterTableView();
                $find("<%=ralpSearchNetwork.ClientID %>").show("<%=tblSrchNet.ClientID %>");
                PageMethods.GetNetworkList($find("<%= rgInsured.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PtyID"), masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetNetworkListSuccess, GetNetworkListFailure);
                return false;
            }

            function GetNetworkListSuccess(NetworkList) {
                var rgNetwork = $find("<%= rgNetwork.ClientID%>").get_masterTableView();
                if (NetworkList.length > 0) {
                    if (NetworkList[0].ErrMsg == "SUCCESS") {
                        rgNetwork.set_virtualItemCount(NetworkList[0].RowCount);
                        rgNetwork.set_dataSource(NetworkList);
                        rgNetwork.dataBind();
                        rgNetwork_OnGridCreated($find("<%= rgNetwork.ClientID %>"), '');
                        rgNetwork.selectItem(rgNetwork.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(NetworkList[0].ErrMsg);
                    }
                }
                else {
                    EmptyNetworkGrid();
                }
                $find("<%=ralpSearchNetwork.ClientID %>").hide("<%=tblSrchNet.ClientID %>");
            }

            function GetNetworkListFailure(result) {
                alert(result.get_message());
            }

            function lnkNetClearFilter_OnClientClick(sender) {
                ClearNetFilter();
                return false;
            }

            function lnkNetShowFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select Party");
                        return false;
                    }
                    else {
                        $find('<%= rgNetwork.ClientID%>').get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgNetwork.ClientID%>").get_element(), "lnkNetClearFilter").style.display = "";
                    }
                }
                else {
                    $find('<%= rgNetwork.ClientID%>').get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgNetwork.ClientID%>").get_element(), "lnkNetClearFilter").style.display = "none";
                    ClearNetFilter();
                }
                return false;
            }

            function ClearNetFilter() {
                var rgNetwork = $find("<%= rgNetwork.ClientID%>");
                var filterRow = $telerik.$(rgNetwork.get_element()).find(".rgFilterRow");
                var Network = $telerik.findElement(filterRow[0], "Network");
                var EffDate = $telerik.findElement(filterRow[0], "EffDate");
                var TermDate = $telerik.findElement(filterRow[0], "TermDate");
                var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
                var GrpName = $telerik.findElement(filterRow[0], "GrpName");

                rgNetwork.get_masterTableView().get_filterExpressions().clear();

                if (Network.value != "" || EffDate.value != "" || TermDate.value != "" || GrpNum.value != "" || GrpName.value != "") {
                    if ($find("<%= rgInsured.ClientID%>").get_masterTableView().get_selectedItems().length > 0)
                        BindNetworkGrid();
                }

                Network.value = "";
                EffDate.value = "";
                TermDate.value = "";
                GrpNum.value = "";
                GrpName = "";
            }

            function imgNetRefresh_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                    alert("Please select Party");
                }
                else
                    BindNetworkGrid();
                return false;
            }


            function rgNotes_OnCommand(sender, args) {
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select Party");
                        args.set_cancel(true);
                    }
                    else
                        BindNotesGrid();
                }
                args.set_cancel(true);
            }

            function rgNotes_OnRowDataBound(sender, args) {
                var comment;
                var lblComment = args.get_item().findElement("lblComment");
                comment = args.get_dataItem()["Comments"];
                if (comment.length > 40) {
                    lblComment.innerHTML = comment.substring(0, 40);
                    args.get_item().findElement("lnkComment").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    args.get_item().findElement("lnkComment").style.visibility = "visible";
                }
                else {
                    lblComment.innerHTML = args.get_dataItem()["Comments"];
                    args.get_item().findElement("lnkComment").style.visibility = "hidden";
                }
            }

            function lnkComment_OnClientClick(sender) {
                var rgNotes = $find("<%= rgNotes.ClientID%>");
                rgNotes.get_masterTableView().clearSelectedItems();
                rgNotes.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                var comment = rgNotes.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].get_dataItem()["Comments"];
                document.getElementById("rwShowMessage_C_lblMessage").innerHTML = comment;
                $find("<%=rwShowMessage.ClientID %>").show();
                $find("<%= rwShowMessage.ClientID %>").set_height(document.getElementById("<%= tblDispMessage.ClientID %>").clientHeight + 50);
                $find("<%= rwShowMessage.ClientID %>").set_width(document.getElementById("<%= tblDispMessage.ClientID %>").clientWidth + 20);
                return false;
            }

            function EmptyNotesGrid() {
                var rgNotes = $find("<%= rgNotes.ClientID%>").get_masterTableView();
                rgNotes.clearSelectedItems();
                rgNotes.set_virtualItemCount(0);
                rgNotes.set_dataSource(new Array());
                rgNotes.dataBind();
                rgNetwork_OnGridCreated($find("<%= rgNotes.ClientID %>"), '');
            }

            function BindNotesGrid() {
                var masterTableView = $find("<%= rgNotes.ClientID%>").get_masterTableView();
                $find("<%=ralpSearchNetwork.ClientID %>").show("<%=tblSrchNet.ClientID %>");
                PageMethods.GetNotesList($find("<%= rgInsured.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PtyID"), masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetNotesListSuccess, GetNotesListFailure);
                return false;
            }

            function GetNotesListSuccess(NotesList) {
                var rgNotes = $find("<%= rgNotes.ClientID%>").get_masterTableView();
                if (NotesList.length > 0) {
                    if (NotesList[0].ErrMsg == "SUCCESS") {
                        rgNotes.set_virtualItemCount(NotesList[0].RowCount);
                        rgNotes.set_dataSource(NotesList);
                        rgNotes.dataBind();
                        rgNetwork_OnGridCreated($find("<%= rgNotes.ClientID %>"), '');
                        rgNotes.selectItem(rgNotes.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(NotesList[0].ErrMsg);
                    }
                }
                else {
                    EmptyNotesGrid();
                }
                $find("<%=ralpSearchNetwork.ClientID %>").hide("<%=tblSrchNet.ClientID %>");
            }

            function GetNotesListFailure(result) {
                alert(result.get_message());
            }

            function lnkNotClearFilter_OnClientClick(sender) {
                ClearNotFilter();
                return false;
            }

            function lnkNotShowFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                        alert("Please select Party");
                        return false;
                    }
                    else {
                        $find('<%= rgNotes.ClientID%>').get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgNotes.ClientID%>").get_element(), "lnkNotClearFilter").style.display = "";
                    }
                }
                else {
                    $find('<%= rgNotes.ClientID%>').get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgNotes.ClientID%>").get_element(), "lnkNotClearFilter").style.display = "none";
                    ClearNotFilter();
                }
                return false;
            }

            function ClearNotFilter() {
                var rgNotes = $find("<%= rgNotes.ClientID%>");
                var filterRow = $telerik.$(rgNotes.get_element()).find(".rgFilterRow");
                var NotTypCode = $telerik.findElement(filterRow[0], "NotTypCode");
                var Comment = $telerik.findElement(filterRow[0], "Comments");
                var EffDate = $telerik.findElement(filterRow[0], "EffDate");
                var TermDate = $telerik.findElement(filterRow[0], "TermDate");

                rgNotes.get_masterTableView().get_filterExpressions().clear();

                if (NotTypCode.value != "" || Comment.value != "" || EffDate.value != "" || TermDate.value != "") {
                    if ($find("<%= rgInsured.ClientID%>").get_masterTableView().get_selectedItems().length > 0)
                        BindNotesGrid();
                }
                NotTypCode.value = "";
                Comment.value = "";
                EffDate.value = "";
                TermDate.value = "";
            }

            function imgNotRefresh_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelectPtyID.ClientID %>").value == "") {
                    alert("Please select Party");
                }
                else
                    BindNotesGrid();
                return false;

            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblSrchNet" runat="server" style="table-layout: fixed;">
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                        </td>
                        <td>
                            <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                        </td>
                        <td>
                            <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                        </td>
                        <td>
                            <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                        </td>
                        <td>
                            <asp:Label ID="lblDOB" runat="server" Text="DOB"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                ToolTip="Search Employee" OnClientClick="return imgFind_OnClientClicked(this);" />
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbSSN" runat="server" Width="120px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbName" runat="server" Width="180px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="180px" ReadOnly="true"
                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbDOB" runat="server" Width="100px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                </table>
                <table runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgAddresses" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                Width="100%" AllowFilteringByColumn="true" AllowSorting="true" PageSize="100">
                                <ClientSettings EnablePostBackOnRowClick="false">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                    <ClientEvents OnGridCreated="rgAddresses_OnGridCreated" OnRowDataBound="rgAddresses_OnRowDataBound"
                                        OnCommand="rgAddresses_OnCommand" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="false" Width="100%" CommandItemDisplay="Top"
                                    AllowMultiColumnSorting="true" PageSize="100" AllowSorting="true">
                                    <CommandItemSettings RefreshText="" />
                                    <CommandItemTemplate>
                                        <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblAddTit" runat="server" Text="Addresses" SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                        OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                        OnClientClick="return lnkShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgAddRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgAddRefresh_OnClientClick(this)" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn DataField="Add_Type_Code" FilterControlAltText="Filter Add_Type_Code  column"
                                            CurrentFilterFunction="StartsWith" HeaderText="Type" SortExpression="Add_Type_Code"
                                            AutoPostBackOnFilter="true" UniqueName="Add_Type_Code" FilterControlWidth="70%">
                                            <HeaderStyle Width="130px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="130px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Address_1" FilterControlAltText="Filter Address_1  column"
                                            HeaderText="Address" SortExpression="Address_1" UniqueName="Address_1" AutoPostBackOnFilter="true"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                            <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Address_2" FilterControlAltText="Filter Address_2  column"
                                            HeaderText="Address 2" SortExpression="Address_2" UniqueName="Address_2" AutoPostBackOnFilter="true"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                            <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="City" FilterControlAltText="Filter City  column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="City" SortExpression="City" UniqueName="City">
                                            <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="State" FilterControlAltText="Filter State  column"
                                            HeaderText="State" SortExpression="State" UniqueName="State" AutoPostBackOnFilter="true"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                            <HeaderStyle Width="70px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="70px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Zip" FilterControlAltText="Filter Zip  column"
                                            HeaderText="Zip" SortExpression="Zip" UniqueName="Zip" AutoPostBackOnFilter="true"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                            <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridDateTimeColumn DataField="Effective_Date" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                            FilterControlWidth="70%" HeaderStyle-Width="100px" DataType="System.DateTime"
                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                            SortExpression="Effective_Date" FilterDateFormat="MM-dd-yyyy" UniqueName="Effective_Date"
                                            ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="150px"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                            ItemStyle-Wrap="false">
                                        </telerik:GridDateTimeColumn>
                                        <telerik:GridTemplateColumn DataField="Active_Flag" FilterControlAltText="Filter Active_Flag column"
                                            HeaderText="Active?" SortExpression="Active_Flag" UniqueName="Active_Flag" FilterControlWidth="35px"
                                            AutoPostBackOnFilter="true">
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbActive" runat="server" Enabled="false" />
                                            </ItemTemplate>
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbActiveFlag" runat="server" Width="50px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Active_Flag").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbActiveFlag_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbActiveFlag" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbActiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("Active_Flag", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("Active_Flag", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridDateTimeColumn DataField="Termination_Date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                            FilterControlWidth="70%" HeaderStyle-Width="100px" DataType="System.DateTime"
                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                            SortExpression="Termination_Date" FilterDateFormat="MM-dd-yyyy" UniqueName="Termination_Date"
                                            ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="150px"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                            ItemStyle-Wrap="false">
                                        </telerik:GridDateTimeColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
                <table runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgInsured" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                Width="100%" AllowFilteringByColumn="true" AllowSorting="true" AllowPaging="true"
                                PagerStyle-AlwaysVisible="true" PageSize="10">
                                <PagerStyle Mode="NextPrevAndNumeric" />
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings EnablePostBackOnRowClick="false">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                    <ClientEvents OnGridCreated="rgInsured_OnGridCreated" OnCommand="rgInsured_OnCommand"
                                        OnRowSelected="rgInsured_OnRowSelected" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="false" Width="100%" CommandItemDisplay="Top"
                                    ClientDataKeyNames="PtyID" AllowSorting="true" AllowMultiColumnSorting="true">
                                    <CommandItemSettings RefreshText="" />
                                    <CommandItemTemplate>
                                        <table id="tblInsCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblInsTit" runat="server" Text="Insured" SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkInsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                        OnClientClick="return lnkInsClearFilter_OnClientClick(this);">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkInsShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                        OnClientClick="return lnkInsShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgInsRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgInsRefresh_OnClientClick(this)" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn DataField="Rel_Code" FilterControlAltText="Filter Rel_Code  column"
                                            HeaderText="Relationship" SortExpression="Rel_Code" UniqueName="Rel_Code" CurrentFilterFunction="StartsWith"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                            <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name  column"
                                            HeaderText="Name" SortExpression="Name" UniqueName="Name" CurrentFilterFunction="StartsWith"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                            <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="FirstName" FilterControlAltText="Filter FirstName  column"
                                            HeaderText="First Name" SortExpression="FirstName" UniqueName="FirstName" CurrentFilterFunction="StartsWith"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                            <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridDateTimeColumn DataField="DOB" HeaderText="DOB" DataFormatString="{0:MM-dd-yyyy}"
                                            FilterControlWidth="70%" HeaderStyle-Width="150px" DataType="System.DateTime"
                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                            SortExpression="DOB" FilterDateFormat="MM-dd-yyyy" UniqueName="DOB" ItemStyle-HorizontalAlign="Center"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                        </telerik:GridDateTimeColumn>                                        
                                        <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter GrpNum  column"
                                            HeaderText="Group" SortExpression="GrpNum" UniqueName="GrpNum" CurrentFilterFunction="StartsWith"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                            <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Network" FilterControlAltText="Filter Network  column"
                                            HeaderText="Network" SortExpression="Network" UniqueName="Network" CurrentFilterFunction="StartsWith"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                            <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridDateTimeColumn DataField="EffDate" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                            FilterControlWidth="70%" HeaderStyle-Width="150px" DataType="System.DateTime"
                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                            SortExpression="EffDate" FilterDateFormat="MM-dd-yyyy" UniqueName="EffDate" ItemStyle-HorizontalAlign="Center"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                        </telerik:GridDateTimeColumn>
                                        <telerik:GridDateTimeColumn DataField="TermDate" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                            FilterControlWidth="70%" HeaderStyle-Width="150px" DataType="System.DateTime"
                                            AutoPostBackOnFilter="true" PickerType="None" SortExpression="TermDate" CurrentFilterFunction="EqualTo"
                                            FilterDateFormat="MM-dd-yyyy" UniqueName="TermDate" ItemStyle-HorizontalAlign="Center"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                            HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                        </telerik:GridDateTimeColumn>
                                        <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter GrpName  column"
                                            HeaderText="Group Name" SortExpression="GrpName" UniqueName="GrpName" CurrentFilterFunction="StartsWith"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                            <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                            <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
                <table>
                    <tr>
                        <td valign="top">
                            <table runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td runat="server" width="50%" valign="top">
                                        <telerik:RadGrid ID="rgNetwork" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                            Width="100%" AllowFilteringByColumn="true" AllowSorting="true" AllowPaging="true"
                                            PagerStyle-AlwaysVisible="true" PageSize="10" PagerStyle-PageButtonCount="3">
                                            <PagerStyle Mode="NextPrevAndNumeric" />
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                <ClientEvents OnGridCreated="rgNetwork_OnGridCreated" OnCommand="rgNetwork_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false" Width="100%" CommandItemDisplay="Top"
                                                AllowSorting="true" AllowMultiColumnSorting="true">
                                                <CommandItemSettings RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table id="tblNetCmItmTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap;">
                                                                <asp:Label ID="lblNetTit" runat="server" Text="Networks" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkNetClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkNetClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkNetShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lnkNetShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgNetRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgNetRefresh_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="Network" FilterControlAltText="Filter Network  column"
                                                        HeaderText="Network" SortExpression="Network" UniqueName="Network" CurrentFilterFunction="StartsWith"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridDateTimeColumn DataField="EffDate" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                        FilterControlWidth="70%" HeaderStyle-Width="150px" DataType="System.DateTime"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                        SortExpression="EffDate" FilterDateFormat="MM-dd-yyyy" UniqueName="EffDate" ItemStyle-HorizontalAlign="Center"
                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="TermDate" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                        FilterControlWidth="70%" HeaderStyle-Width="150px" DataType="System.DateTime"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                        SortExpression="TermDate" FilterDateFormat="MM-dd-yyyy" UniqueName="TermDate"
                                                        ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="150px"
                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-Wrap="false">
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridBoundColumn DataField="GrpNum" FilterControlAltText="Filter GrpNum  column"
                                                        HeaderText="Grp Num" SortExpression="GrpNum" UniqueName="GrpNum" CurrentFilterFunction="StartsWith"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter GrpName  column"
                                                        HeaderText="Grp Name" SortExpression="GrpName" UniqueName="GrpName" CurrentFilterFunction="StartsWith"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="300px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </td>
                        <td valign="top">
                            <table runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td runat="server" width="50%" valign="top">
                                        <telerik:RadGrid ID="rgNotes" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                            Width="100%" AllowFilteringByColumn="true" AllowSorting="true" AllowPaging="true"
                                            PagerStyle-AlwaysVisible="true" PageSize="10" PagerStyle-PageButtonCount="3">
                                            <PagerStyle Mode="NextPrevAndNumeric" />
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                                                <ClientEvents OnGridCreated="rgNetwork_OnGridCreated" OnCommand="rgNotes_OnCommand"
                                                    OnRowDataBound="rgNotes_OnRowDataBound" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false" Width="100%" CommandItemDisplay="Top"
                                                AllowSorting="true" AllowMultiColumnSorting="true" ClientDataKeyNames="Comments">
                                                <CommandItemSettings RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table id="tblNetCmItmTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td style="white-space: nowrap;">
                                                                <asp:Label ID="lblNotTit" runat="server" Text="Group Notes" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkNotClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkNotClearFilter_OnClientClick(this);">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkNotShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    OnClientClick="return lnkNotShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgNotRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgNotRefresh_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="NotTypCode" FilterControlAltText="Filter NotTypCode  column"
                                                        HeaderText="Type" SortExpression="NotTypCode" UniqueName="NotTypCode" CurrentFilterFunction="StartsWith"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="Comments" FilterControlAltText="Filter Comments  column"
                                                        HeaderText="Comments" SortExpression="Comments" UniqueName="Comments" CurrentFilterFunction="StartsWith"
                                                        FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblComment" runat="server" SkinID="NoBold"></asp:Label>
                                                            <asp:LinkButton ID="lnkComment" runat="server" ForeColor="Blue" Text="..." OnClientClick="return lnkComment_OnClientClick(this);"></asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Width="320px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                        <ItemStyle Width="320px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridDateTimeColumn DataField="EffDate" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                        FilterControlWidth="70%" HeaderStyle-Width="150px" DataType="System.DateTime"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                        SortExpression="EffDate" FilterDateFormat="MM-dd-yyyy" UniqueName="EffDate" ItemStyle-HorizontalAlign="Center"
                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center"
                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                                    </telerik:GridDateTimeColumn>
                                                    <telerik:GridDateTimeColumn DataField="TermDate" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                        FilterControlWidth="70%" HeaderStyle-Width="150px" DataType="System.DateTime"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                        SortExpression="TermDate" FilterDateFormat="MM-dd-yyyy" UniqueName="TermDate"
                                                        ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="150px"
                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                        ItemStyle-Wrap="false">
                                                    </telerik:GridDateTimeColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadWindow ID="rwShowMessage" runat="server" VisibleStatusbar="false" Title="Message"
                    KeepInScreenBounds="true" Behaviors="Close,Move" Modal="true">
                    <ContentTemplate>
                        <table id="tblDispMessage" runat="server" width="800px">
                            <tr>
                                <td runat="server" style="padding: 10px">
                                    <asp:Label ID="lblMessage" runat="server" SkinID="NoBold"></asp:Label>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
            </td>
        </tr>
        <tr>
            <td>
                <UC:ucPartySearch ID="ucPartySearch" runat="server" />
                <asp:HiddenField ID="hfSelectPtyID" runat="server" />
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
