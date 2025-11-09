<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RepricingContractSetup.aspx.vb"
    Inherits="PM_RepricingContractSetup" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmContract" runat="server">
        <telerik:RadScriptManager ID="rsmCallFire" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPMRepriContract" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPMContract" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblRepricingContract">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblRepricingContract" LoadingPanelID="ralpPMRepriContract" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbRepricingContract" runat="server">
            <script type="text/javascript" language="javascript">

                // Redirect to welcome screen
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
                    BindEmptyrgContract();

                    var rgContract = $find("<%= rgContract.ClientID %>");
                rgContract.get_masterTableView().hideFilterItem();
                $telerik.findElement(rgContract.get_element(), "lnkClearFilter").style.display = "none";
            }


            function rgContract_OnGridcreated(sender, args) {
                var browserWinHeight;

                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                }
                else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                }
                else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }
                var decidedHt = browserWinHeight - 50;
                decidedHt = decidedHt * 0.75;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var lnkShowHideFilter = $telerik.findElement($find("<% =rgContract.ClientID %>").get_element(), "lnkShowHideFilter")
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgContract.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgContract.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        if (lnkShowHideFilter.innerHTML == "Hide Filter") {
                            scrollArea.style.height = (decidedHt - 34) + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                        $find("<%= rgContract.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgContract.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rbFind_OnClientClicked(sender, args) {
                ucSearchGroup("g.school_flag='Y' ", "N");
                return false;
            }

            function ucSearchGroupResult(GrpNum, grp_id, ACA_REPORT_BASIS, grpname, context) {
                document.getElementById("<%= hfGroupId.ClientID %>").value = grp_id;
                $find("<%= rcbGroup.ClientID%>").set_text(GrpNum);
                $find("<%= rtbName.ClientID%>").set_value(grpname);
                $find("<%= rcbGroup.ClientID%>").clearItems();
                BindrgContract();
            }

            function lnkGetRecord_OnClientClick(sender) {
                BindrgContract();
                return false;
            }

            function rgContract_OnkeyDown(evt) {
                if (evt.keyCode == 119) {
                    document.activeElement.blur();
                    setTimeout(function () { BindrgContract() }, 50);
                }
            }

            function rgContract_OnCommand(sender, args) {
                args.set_cancel(true);
                if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                    alert("Please select a Group");
                    return false;
                }
                else {
                    var selectedItemIndex = "";
                    var editedIndex = args.get_commandArgument();
                    var rgContract = $find("<%= rgContract.ClientID %>");

                    if (args.get_commandName() == "Sort") {
                        BindrgContract();
                    }

                    if (args.get_commandName() == "Edit") {
                        var rgContract = $find("<%= rgContract.ClientID %>").get_masterTableView();
                        rgContract.clearSelectedItems();
                        rgContract.get_dataItems()[editedIndex].set_selected(true);

                        document.getElementById("<%=hfReprContract.ClientID%>").value = $find("<%= rgContract.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_rep_con_id");
                        $find("<%= rdpEffdate.ClientID %>").set_selectedDate(new Date(rgContract.get_dataItems()[editedIndex].get_dataItem()["contract_from_date"]));
                        $find("<%= rdpTermDate.ClientID %>").set_selectedDate(new Date(rgContract.get_dataItems()[editedIndex].get_dataItem()["contract_to_date"]));
                        $find("<%= rntbFeePerg.ClientID %>").set_value(rgContract.get_dataItems()[editedIndex].get_dataItem()["fee_percentage"]);
                        $find("<%= rtbRecName.ClientID %>").set_value(rgContract.get_dataItems()[editedIndex].get_dataItem()["payee_name"]);
                        $find("<%= rtbRecAddress.ClientID %>").set_value(rgContract.get_dataItems()[editedIndex].get_dataItem()["payee_address"]);
                        $find("<%= rtbMemo.ClientID %>").set_value(rgContract.get_dataItems()[editedIndex].get_dataItem()["memo"]);
                        $find("<%= rtbErrorEmail.ClientID %>").set_value(rgContract.get_dataItems()[editedIndex].get_dataItem()["error_recipient_email"]);
                        $find("<%= rtbInvEmail.ClientID %>").set_value(rgContract.get_dataItems()[editedIndex].get_dataItem()["invoice_recipient_email"]);

                        Mode = "Edit";
                        $find("<%= rwrepricingcontract.ClientID %>").set_title("Edit Contract");
                        $find("<%= rwrepricingcontract.ClientID%>").show();
                        $find("<%= rdpEffdate.ClientID %>").get_dateInput().focus();
                        Page_ClientValidate("vgContract");
                        return false;
                    }

                    if (args.get_commandName() == "Delete") {
                        Mode = "DELETE";
                        var rgContract = $find("<%= rgContract.ClientID %>").get_masterTableView();
                        rgContract.clearSelectedItems();
                        rgContract.get_dataItems()[editedIndex].set_selected(true);
                        if (confirm("Are you sure you want to delete the contract from " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("contract_from_date") + " to " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("contract_to_date") + "?")) {
                            $find("<%= ralpPMRepriContract.ClientID %>").show("<%= rwrepricingcontract.ClientID %>_C");
                            PageMethods.InsRepricingContract(document.getElementById("<%= hfGroupId.ClientID %>").value, sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_rep_con_id"), "",
                                        "", "", "", "", "", "", "", "DELETE", InsRepricingContractSuccess, InsRepricingContractFailure);
                        }
                        else {
                            $find("<%= ralpPMRepriContract.ClientID%>").hide("<%= tblRepricingContract.ClientID%>");
                        }
                    }
                }
            }


            function rgContract_OnRowDataBound(sender, args) {
                if (document.getElementById("<%= hfReprContract.ClientID%>").value == args.get_item().get_dataItem().grp_rep_con_id) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                    document.getElementById("<%= hfReprContract.ClientID%>").value = "";
                }
            }

            function BindEmptyrgContract() {
                var rgContract = $find("<%= rgContract.ClientID %>").get_masterTableView();
                rgContract.clearSelectedItems();
                rgContract.set_virtualItemCount(0);
                rgContract.set_dataSource(new Array());
                rgContract.dataBind();
                rgContract_OnGridcreated($find("<%= rgContract.ClientID %>"), '');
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

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbGroup_OnClientDropDownOpening(sender, args) {
                sender.requestItems(sender.get_text());
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                    BindEmptyrgContract();
                }
            }

            function rcbGroup_OnClientKeyPressing(sender, args) {
                if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                    sender.showDropDown();
                }
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "10") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_value();
                    $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    BindrgContract();
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());


                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function lnkAddContract_OnClientClick(sender, args) {
                Mode = "INSERT";
                if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                    alert("Please select a Group");
                    return false;
                }
                else {
                    document.getElementById("<%= hfReprContract.ClientID%>").value = "";
                    $find("<%= rdpEffdate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate("");
                    $find("<%= rntbFeePerg.ClientID %>").set_value("");
                    $find("<%= rtbRecName.ClientID %>").set_value("");
                    $find("<%= rtbRecAddress.ClientID %>").set_value("");
                    $find("<%= rtbMemo.ClientID %>").set_value("");
                    $find("<%= rtbErrorEmail.ClientID %>").set_value("");
                    $find("<%= rtbInvEmail.ClientID %>").set_value("");

                    $find("<%= rwrepricingcontract.ClientID%>").set_title("Add Contract");
                    $find("<%= rwrepricingcontract.ClientID%>").show();
                    $find("<%= rdpEffdate.ClientID %>").get_dateInput().focus();
                }
                return false;
            }

            function imgRefreshRepContract_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                    alert("Please Select a Group");
                }
                else {
                    BindrgContract();
                }
                return false;
            }

            function lnkRepContractShowFilter_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgContract.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgContract.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                    rgContract_OnGridcreated($find("<%= rgContract.ClientID %>"), '');
                }
                else {
                    $find("<%= rgContract.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgContract.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                    ClearFilterContract();
                }
                return false;
            }

            function lnkRepContractClearFilter_OnClientClick(sender, args) {
                var rgContract = $find("<%= rgContract.ClientID %>");
                ClearFilterContract();
                return false;
            }

            function ClearFilterContract(sender, args) {
                var rgContract = $find("<%= rgContract.ClientID%>");
                var filterRow = $telerik.$(rgContract.get_element()).find(".rgFilterRow");
                var contract_from_date = $telerik.findElement(filterRow[0], "contract_from_date");
                var contract_to_date = $telerik.findElement(filterRow[0], "contract_to_date");
                var fee_percentage = $telerik.findElement(filterRow[0], "fee_percentage");
                var payee_name = $telerik.findElement(filterRow[0], "payee_name");
                var payee_address = $telerik.findElement(filterRow[0], "payee_address");
                var memo = $telerik.findElement(filterRow[0], "memo");
                var error_recipient_email = $telerik.findElement(filterRow[0], "error_recipient_email");
                var invoice_recipient_email = $telerik.findElement(filterRow[0], "invoice_recipient_email");

                rgContract.get_masterTableView().get_filterExpressions().clear();

                contract_from_date.value = "";
                contract_to_date.value = "";
                fee_percentage.value = "";
                payee_name.value = "";
                payee_address.value = "";
                memo.value = "";
                error_recipient_email.value = "";
                invoice_recipient_email.value = "";


                if (document.getElementById("<%= hfGroupId.ClientID %>").value != "") {
                    BindrgContract();
                }
            }

            function rdpEffdate_DateSelected(sender, args) {
                if (sender.get_selectedDate() != null) {
                    var contract_from_date = new Date(sender.get_selectedDate());
                    var contract_to_date = $find(sender.get_id().replace("rdpEffdate", "rdpTermDate"));
                    contract_to_date.set_selectedDate(new Date(contract_from_date.getFullYear() + 1, contract_from_date.getMonth(), contract_from_date.getDate() - 1));
                }
            }

            function rbRepSave_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgContract")) {
                    args.set_cancel(true);
                    return false;
                }
                else {
                    var grp_id = document.getElementById("<%= hfGroupId.ClientID %>").value;
                    var grp_rep_con_id = document.getElementById("<%= hfReprContract.ClientID %>").value;

                    var contract_to_date = $find("<%= rdpTermDate.ClientID %>").get_selectedDate();
                    var contract_from_date = $find("<%= rdpEffdate.ClientID %>").get_selectedDate();
                    if (contract_from_date != null) {

                        if (Page_ClientValidate("vgContract")) {

                            if (new Date(contract_from_date.getFullYear() + 1, contract_from_date.getMonth(), contract_from_date.getDate() - 1).format("MM/dd/yyyy") != contract_to_date.format("MM/dd/yyyy")) {

                                var confirmPeriod = confirm("Contract period not equal to one year. Are you sure you want to continue?");
                                if (confirmPeriod) {
                                    args.set_cancel(false);

                                }
                                else {

                                    args.set_cancel(true);
                                    return false;
                                }

                            }
                        }
                    }

                    var fee_percentage = $find("<%= rntbFeePerg.ClientID %>").get_value();
                    var payee_name = $find("<%= rtbRecName.ClientID %>").get_value();
                    var payee_address = $find("<%= rtbRecAddress.ClientID %>").get_value();
                    var memo = $find("<%= rtbMemo.ClientID %>").get_value();
                    var error_recipient_email = $find("<%= rtbErrorEmail.ClientID %>").get_value();
                    var invoice_recipient_email = $find("<%= rtbInvEmail.ClientID %>").get_value();

                    $find("<%= ralpPMRepriContract.ClientID %>").show("<%= rwRepricingContract.ClientID %>_C");

                    if (Mode == "INSERT") {
                        PageMethods.InsRepricingContract(grp_id, grp_rep_con_id, contract_from_date.format("MM-dd-yyyy"),
                    contract_to_date.format("MM-dd-yyyy"), fee_percentage, payee_name, payee_address, memo, error_recipient_email, invoice_recipient_email, "INSERT", InsRepricingContractSuccess, InsRepricingContractFailure);
                    }

                    else {
                        PageMethods.InsRepricingContract(grp_id, grp_rep_con_id, contract_from_date.format("MM-dd-yyyy"),
                    contract_to_date.format("MM-dd-yyyy"), fee_percentage, payee_name, payee_address, memo, error_recipient_email, invoice_recipient_email, "UPDATE", InsRepricingContractSuccess, InsRepricingContractFailure);

                    }
                }
                return false;
            }

            function rbRepCancel_OnClientClicked(sender, args) {
                $find("<%= rdpEffdate.ClientID %>").clear();
                $find("<%= rdptermdate.ClientID %>").clear();
                $find("<%= rntbFeePerg.ClientID %>").clear();
                $find("<%= rtbRecName.ClientID %>").clear();
                $find("<%= rtbRecAddress.ClientID %>").clear();
                $find("<%= rtbMemo.ClientID %>").clear();
                $find("<%= rtbErrorEmail.ClientID %>").clear();
                $find("<%= rtbInvEmail.ClientID %>").clear();

                $find("<%= rwRepricingContract.ClientID%>").close();
            }

            function InsRepricingContractSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= rwRepricingContract.ClientID%>").close();
                    document.getElementById("<%= hfReprContract.ClientID%>").value = result.split("|")[1];
                    BindrgContract();
                }
                else {
                    alert(result.split("|")[1]);
                }
                $find("<%= ralpPMRepriContract.ClientID%>").hide("<%= rwRepricingContract.ClientID%>_C");
            }

            function InsRepricingContractFailure(result) {
                alert(result.get_message());
                $find("<%= ralpPMRepriContract.ClientID%>").hide("<%= rwRepricingContract.ClientID%>_C");
            }

            function BindrgContract() {
                if (document.getElementById("<%= hfGroupId.ClientID %>").value != "") {
                    $find("<%= ralpPMRepriContract.ClientID%>").show("<%= tblRepricingContract.ClientID%>");
                    PageMethods.GetRepricingContract(document.getElementById("<%= hfGroupId.ClientID %>").value,
                            $find("<%= rgContract.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                            $find("<%= rgContract.ClientID%>").get_masterTableView().get_filterExpressions().toList(),
                            GetRepricingContractSuccess, GetRepricingContractFailure);
                }
                else {
                    BindEmptyrgContract();
                }
                return false;
            }

            function GetRepricingContractSuccess(RepricingContractlist) {
                var rgContract = $find("<%= rgContract.ClientID%>").get_masterTableView();
                if (RepricingContractlist.length > 0) {
                    if (RepricingContractlist[0].ErrMsg == "SUCCESS") {
                        rgContract.set_dataSource(RepricingContractlist);
                        rgContract.clearSelectedItems();
                        rgContract.dataBind();
                        rgContract_OnGridcreated($find("<%= rgContract.ClientID%>"), '');
                        if (rgContract.get_selectedItems().length == 0)
                            rgContract.selectItem(rgContract.get_dataItems()[0].get_element());
                    }

                    else {
                        alert(RepricingContractlist[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyrgContract();
                    $find("<%= ralpPMRepriContract.ClientID%>").hide("<%= tblRepricingContract.ClientID%>");
                    return false;
                }
                $find("<%= ralpPMRepriContract.ClientID%>").hide("<%= tblRepricingContract.ClientID%>");
            }

            function GetRepricingContractFailure(RepricingContractlist) {
                $find("<%= ralpPMRepriContract.ClientID%>").hide("<%= tblRepricingContract.ClientID%>");
                alert(RepricingContractlist.get_message());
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



            </script>
        </telerik:RadScriptBlock>
        <div id="divPMContract" runat="server">
            <table id="tblRepricingContract" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <fieldset>
                            <table>
                                <tr>
                                    <td style="width: 0px">
                                        <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Groups" OnClientClick="return rbFind_OnClientClicked(this);" />
                                    </td>
                                    <td align="center" style="width: 10%; white-space: nowrap">
                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                    </td>
                                    <td valign="top" width="320px" colspan="1">
                                        <telerik:RadComboBox ID="rcbGroup" runat="server" Width="300px" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                            AppendDataBoundItems="true" EmptyMessage="All Groups" HighlightTemplatedItems="true"
                                            OnClientDropDownOpening="rcbGroup_OnClientDropDownOpening" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                            OnClientKeyPressing="rcbGroup_OnClientKeyPressing" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                                            EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                            MarkFirstMatch="true" AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true"
                                            Filter="Contains">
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
                                            <WebServiceSettings Path="~/wsRepricingInv.asmx" Method="GetGroups">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td align="center" style="width: 10%; white-space: nowrap">
                                        <asp:Label ID="lblName" runat="server" Text=" Group Name"></asp:Label>
                                    </td>
                                    <td style="width: 40%">
                                        <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                                    </td>
                                </tr>
                            </table>
                        </fieldset>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgContract" runat="server" GridLines="none" AllowFilteringByColumn="true"
                            Width="100%" AllowSorting="true" AutoGenerateColumns="false" OnkeyDown="rgContract_OnkeyDown(event);">
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <ClientEvents OnCommand="rgContract_OnCommand" OnGridCreated="rgContract_OnGridcreated"
                                    OnRowDataBound="rgContract_OnRowDataBound" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" ScrollHeight="100px" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="vgContract" />
                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="grp_rep_con_id,contract_from_date,contract_to_date,fee_percentage,payee_name,payee_address,memo"
                                CommandItemDisplay="Top" Width="100%" AllowMultiColumnSorting="true" TableLayout="Fixed">
                                <NoRecordsTemplate>
                                    No Records to Display.
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblRepCont" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 1%">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Contract" OnClientClick="return lnkAddContract_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap; width: 48%;">
                                                <asp:LinkButton ID="lnkAddContract" runat="server" Text="Add Contract" SkinID="NoBold"
                                                    OnClientClick="return lnkAddContract_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td style="white-space: nowrap;" align="center">
                                                <asp:LinkButton ID="lnkGetRecord" runat="server" Text="Get Repricing Contracts (F8)"
                                                    AutoPostBack="true" OnClientClick="return lnkGetRecord_OnClientClick(this)" ToolTip="Get Repricing Contracts (F8)">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="88%">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkRepContractClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="90%" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkRepContractShowFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="5%" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    ToolTip="Refresh" OnClientClick="return imgRefreshRepContract_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Edit" UniqueName="EditCommandColumn"
                                        Text="Edit">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="13px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="13px" Wrap="false" />
                                    </telerik:GridButtonColumn>
                                    <telerik:GridDateTimeColumn DataField="contract_from_date" FilterControlAltText="Filter contract_from_date column"
                                        FilterDateFormat="MM-dd-yyyy" HeaderText="Effective Date" SortExpression="contract_from_date"
                                        UniqueName="contract_from_date" AutoPostBackOnFilter="true" FilterControlWidth="78px"
                                        CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                        DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="50px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridDateTimeColumn DataField="contract_to_date" FilterControlAltText="Filter contract_to_date column"
                                        FilterDateFormat="MM-dd-yyyy" HeaderText="Termination Date" SortExpression="contract_to_date"
                                        UniqueName="contract_to_date" AutoPostBackOnFilter="true" FilterControlWidth="80px"
                                        CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                        DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="50px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn DataField="fee_percentage" FilterControlAltText="Filter fee_percentage column"
                                        HeaderText="FEE %" SortExpression="fee_percentage" UniqueName="fee_percentage"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="20px">
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="27px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="27px" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="payee_name" FilterControlAltText="Filter payee_name column"
                                        FilterControlWidth="80px" HeaderText="Recipient Name" SortExpression="payee_name"
                                        CurrentFilterFunction="StartsWith" UniqueName="payee_name" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="55px" />
                                        <ItemStyle VerticalAlign="Top" Width="50px" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="payee_address" FilterControlAltText="Filter payee_address column"
                                        FilterControlWidth="176px" HeaderText="Recipient Address" SortExpression="payee_address"
                                        CurrentFilterFunction="StartsWith" UniqueName="payee_address" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="100px" />
                                        <ItemStyle VerticalAlign="Top" Width="80px" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="error_recipient_email" FilterControlAltText="Filter error_recipient_email column"
                                        FilterControlWidth="146px" HeaderText="Error Recipient(s) Email" SortExpression="error_recipient_email"
                                        CurrentFilterFunction="StartsWith" UniqueName="error_recipient_email" AutoPostBackOnFilter="true"
                                        AllowSorting="false">
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="80px" />
                                        <ItemStyle VerticalAlign="Top" Width="100px" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="invoice_recipient_email" FilterControlAltText="Filter invoice_recipient_email column"
                                        FilterControlWidth="119px" HeaderText="Invoice Recipient(s) Email" SortExpression="invoice_recipient_email"
                                        UniqueName="invoice_recipient_email" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                        AllowSorting="false">
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="70px" />
                                        <ItemStyle VerticalAlign="Top" Width="70px" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="memo" FilterControlWidth="143px" FilterControlAltText="Filter memo column"
                                        AutoPostBackOnFilter="true" HeaderText="Memo" UniqueName="memo" CurrentFilterFunction="StartsWith"
                                        SortExpression="memo">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" />
                                        <ItemStyle VerticalAlign="Top" Width="80px" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn FilterControlAltText="Filter column column" ButtonType="ImageButton"
                                        UniqueName="DeleteColumn" CommandName="Delete" Text="Delete">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="18px" Wrap="True" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="18px" Wrap="True" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwRepricingContract" runat="server" VisibleStatusbar="false"
                            Width="690px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Close,Move"
                            KeepInScreenBounds="true" Height="370px">
                            <ContentTemplate>
                                <table id="tblRepContract" runat="server">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 110px; white-space: nowrap;">
                                                        <asp:Label ID="lblEffDate" runat="server" Text="Effective Date: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 120px; white-space: nowrap;">
                                                        <telerik:RadDatePicker ID="rdpEffdate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                            Width="100px" MaxDate="3000-01-01" ClientEvents-OnDateSelected="rdpEffdate_DateSelected">
                                                            <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="1" LabelWidth="40%">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblReqEffDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvEffdate" runat="server" ControlToValidate="rdpEffdate"
                                                            Width="100px" Display="Dynamic" ErrorMessage="<br/>Please select Effective Date"
                                                            ValidationGroup="vgContract" ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="width: 104px; white-space: nowrap;">
                                                        <asp:Label ID="lblTermDat" runat="server" Text="Termination Date: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 180px; white-space: nowrap;">
                                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" Culture="en-US" MinDate="1800-01-01"
                                                            Width="100px" MaxDate="3000-01-01">
                                                            <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="2" LabelWidth="40%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblReqTermdate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvTermDate" runat="server" ControlToValidate="rdpTermdate"
                                                            Display="Dynamic" ErrorMessage="<br/>Please select Termination Date" ValidationGroup="vgContract"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                        <asp:CompareValidator ID="cvTermDate" runat="server" Type="Date" ControlToValidate="rdpTermDate"
                                                            ControlToCompare="rdpEffdate" ValidationGroup="vgContract" Operator="GreaterThan"
                                                            ErrorMessage="<br/>Termination Date should be greater</br>than Effective Date"
                                                            Display="Dynamic" Font-Bold="false" ForeColor="Red">
                                                        </asp:CompareValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="width: 110px; white-space: nowrap;">
                                                        <asp:Label ID="lblFeePer" runat="server" Text="FEE %: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 160px; white-space: nowrap;">
                                                        <telerik:RadNumericTextBox ID="rntbFeePerg" Width="43px" runat="server" TabIndex="3"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" />
                                                        <asp:Label ID="lblFeePerg" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvFeePerg" runat="server" ControlToValidate="rntbFeePerg"
                                                            Display="Dynamic" ErrorMessage="<br/>Please enter Fee Percentage" ValidationGroup="vgContract"
                                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="width: 100px; white-space: nowrap;">
                                                        <asp:Label ID="lblRecName" runat="server" Text="Recipient Name: "></asp:Label>
                                                    </td>
                                                    <td valign="top" style="white-space: nowrap;">
                                                        <telerik:RadTextBox ID="rtbRecName" runat="server" Width="183px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="255" TabIndex="4" Style="text-transform: uppercase;">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblMandRecName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </br>
                                                    <asp:RequiredFieldValidator ID="rfvRecName" runat="server" ControlToValidate="rtbRecName"
                                                        Display="Dynamic" ErrorMessage="Please enter Recipient Name" ValidationGroup="vgContract"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="width: 110px; white-space: nowrap;">
                                                        <asp:Label ID="lblRecAddrress" runat="server" Text="Recipient Address: "></asp:Label>
                                                    </td>
                                                    <td colspan="3" valign="top" style="white-space: nowrap;">
                                                        <telerik:RadTextBox ID="rtbRecAddress" runat="server" Width="474px" TextMode="MultiLine"
                                                            MaxLength="4000" TabIndex="5">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblMandRecAddress" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </br>
                                                    <asp:RequiredFieldValidator ID="rfvRecAddress" runat="server" ControlToValidate="rtbRecAddress"
                                                        Display="Dynamic" ErrorMessage="Please enter Recipient Address" ValidationGroup="vgContract"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="width: 110px; white-space: nowrap;">
                                                        <asp:Label ID="lblErrorEmail" runat="server" Text="Error Recipient(s) Email: "></asp:Label>
                                                        </br>
                                                    <asp:Label ID="lblErrorEmailId" runat="server" Text="(Add comma to separate multiple email)" SkinID="Bold" forecolor="red" Font-Name="segoe ui" Font-Size="8"></asp:Label>
                                                    </td>
                                                    <td colspan="3" valign="top" style="width: 160px; white-space: nowrap;">
                                                        <telerik:RadTextBox ID="rtbErrorEmail" runat="server" Width="474px" TextMode="MultiLine"
                                                            TabIndex="6">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvErrorEmail" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </br> 
                                                    <asp:RequiredFieldValidator ID="rfvErrorEmail" runat="server" ControlToValidate="rtbErrorEmail"
                                                        Display="Dynamic" ErrorMessage="Please enter  Error Recipient(s) Email" ValidationGroup="vgContract"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>

                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="width: 100px; white-space: nowrap;">
                                                        <asp:Label ID="lblInvEmail" runat="server" Text="Invoice Recipient(s) Email: "></asp:Label>
                                                        </br>
                                                    <asp:Label ID="lblInvEmailId" runat="server" Text="(Add comma to separate multiple email)" SkinID="Bold" forecolor="red" Font-Name="segoe ui" Font-Size="8"></asp:Label>
                                                    </td>
                                                    <td colspan="3" valign="top" style="white-space: nowrap;">
                                                        <telerik:RadTextBox ID="rtbInvEmail" runat="server" Width="474px" TextMode="MultiLine"
                                                            TabIndex="7">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvInvEmail" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </br>
                                                    <asp:RequiredFieldValidator ID="rfvInvEmail" runat="server" ControlToValidate="rtbInvEmail"
                                                        Display="Dynamic" ErrorMessage="Please enter Invoice Recipient(s) Email" ValidationGroup="vgContract"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="width: 110px; white-space: nowrap;">
                                                        <asp:Label ID="lblMemo" runat="server" Text="Memo: "></asp:Label>
                                                    </td>
                                                    <td colspan="3" valign="top" style="width: 420px; white-space: nowrap;">
                                                        <telerik:RadTextBox ID="rtbMemo" runat="server" TextMode="MultiLine" Width="474px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            TabIndex="8" MaxLength="4000">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr align="center">
                                                    <td width="230px"></td>
                                                    <td colspan="4" align="center" valign="top">
                                                        <telerik:RadButton ID="rbRepSave" runat="server" Text="Save" AutoPostBack="false"
                                                            TabIndex="9" Width="100px" ValidationGroup="valRepriContract" OnClientClicking="rbRepSave_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbRepCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                            TabIndex="10" Width="100px" CausesValidation="false" OnClientClicked="rbRepCancel_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfGroupId" runat="server" />
                        <asp:HiddenField ID="hfReprContract" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
