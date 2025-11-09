<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RepricingGenerateInvoice.aspx.vb" Inherits="PM_RepricingGenerateInvoice" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmRepricingGenInvoice" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmGenBilling" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralGenerateInvoice" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbGenInvoice" runat="server">
                <script type="text/javascript" language="javascript">

                    var alertFlag = "YES", command;
                    var TotInvAmt = "";
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        $find("<%= rcbGroup.ClientID %>").get_inputDomElement().focus();
                        document.getElementById("<%= lnkInvAmt.ClientID%>").innerHTML = "0.00";
                        BindEmpUnbilledReprClms();
                        $find("<%= rgUnbilledClaims.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgUnbilledClaims.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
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
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.get_highlightedItem().select();
                            }
                        }
                    }

                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbGroup_OnClientItemsRequested(sender, args) {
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

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                            BindUnbilledReprClms();
                        }
                    }

                    function rcbGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.clearItems();
                            $find("<%= rtbGrpName.ClientID%>").set_value("");
                            BindEmpUnbilledReprClms();
                        }
                    }

                   function rgUnbilledClaims_OnGridCreated(sender, args) {
                        var browserWinHeight = "";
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
                        $telerik.findElement($find("<%= rgUnbilledClaims.ClientID %>").get_element(), "SelSelectCheckBox").style.height = "12px";
                        var lnkShowHideFilter = $telerik.findElement($find("<% =rgUnbilledClaims.ClientID %>").get_element(), "lnkShowHideFilter")
                        var otherCtrlHt = 200;
                        var usableHt = browserWinHeight - otherCtrlHt;
                        if ($find("<%= rgUnbilledClaims.ClientID %>") != null) {
                            var rgUnbilldClm = $find("<%= rgUnbilledClaims.ClientID %>").GridDataDiv;
                            var dhUnbilldClm = $find("<%= rgUnbilledClaims.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var DecidedHt = usableHt * 1.05;

                            if (DecidedHt > dhUnbilldClm) {
                                rgUnbilldClm.style.height = dhUnbilldClm + "px";
                            }
                            else {
                                if (lnkShowHideFilter.innerHTML == "Hide Filter") {
                                    rgUnbilldClm.style.height = (DecidedHt - 30) + "px";
                                    $find("<%= rgUnbilledClaims.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                    $find("<%= rgUnbilledClaims.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    rgUnbilldClm.style.height = DecidedHt + "px";
                                    $find("<%= rgUnbilledClaims.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                    $find("<%= rgUnbilledClaims.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }

                    function rgUnbilledClaims_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                            command = "OncommandEvent";
                        }
                        BindUnbilledReprClms();
                        return false;
                    }

                    function rgUnbilledClaims_OnRowDataBound(sender, args) {
                        var masterTableView = sender.get_masterTableView();
                        if ($telerik.findElement($find("<%= rgUnbilledClaims.ClientID %>").get_element(), "SelSelectCheckBox").checked) {
                            masterTableView.selectItem(args.get_item().get_element());
                        }
                    }

                    function rgUnbilledClaims_OnRowSelected(sender, args) {
                        if ($telerik.findElement($find("<%= rgUnbilledClaims.ClientID %>").get_element(), "SelSelectCheckBox").checked) {
                            document.getElementById("<%= lnkInvAmt.ClientID%>").innerHTML = TotInvAmt;
                        }
                        else {
                            var totalAmt = "";
                            var rgUnbilledClaims = $find("<%=rgUnbilledClaims.ClientID %>").get_masterTableView();
                            var index;
                            for (index = 0; index < rgUnbilledClaims.get_selectedItems().length; index++) {
                                if (totalAmt == "") {
                                    totalAmt = parseFloat((rgUnbilledClaims.get_selectedItems()[index].getDataKeyValue("invoice_amount")).replace(/,/g, ""));
                                }
                                else {
                                    totalAmt = totalAmt + parseFloat((rgUnbilledClaims.get_selectedItems()[index].getDataKeyValue("invoice_amount")).replace(/,/g, ""));
                                }
                            }
                            if (totalAmt != "") {
                                document.getElementById("<%= lnkInvAmt.ClientID%>").innerHTML = totalAmt.toFixed(2).replace(/./g, function (c, i, a) {
                                    return i > 0 && c !== "." && (a.length - i) % 3 === 0 ? "," + c : c;
                                });
                            }
                        }
                    }

                    function rgUnbilledClaims_OnRowDeselected(sender, args) {
                        if ($find("<%=rgUnbilledClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 0)
                            document.getElementById("<%= lnkInvAmt.ClientID%>").innerHTML = "0.00";
                        else {
                            var totalAmt = "";
                            var rgUnbilledClaims = $find("<%=rgUnbilledClaims.ClientID %>").get_masterTableView();
                            var index;
                            for (index = 0; index < rgUnbilledClaims.get_selectedItems().length; index++) {
                                if (totalAmt == "") {
                                    totalAmt = parseFloat((rgUnbilledClaims.get_selectedItems()[index].getDataKeyValue("invoice_amount")).replace(/,/g, ""));
                                }
                                else {
                                    totalAmt = totalAmt + parseFloat((rgUnbilledClaims.get_selectedItems()[index].getDataKeyValue("invoice_amount")).replace(/,/g, ""));
                                }
                            }
                            if (totalAmt != "")
                                document.getElementById("<%= lnkInvAmt.ClientID%>").innerHTML = totalAmt.toFixed(2).replace(/./g, function (c, i, a) {
                                    return i > 0 && c !== "." && (a.length - i) % 3 === 0 ? "," + c : c;
                                });
                        }
                    }

                    function BindEmpUnbilledReprClms() {
                        var masterTableView = $find("<%= rgUnbilledClaims.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgUnbilledClaims_OnGridCreated($find("<%= rgUnbilledClaims.ClientID %>"), '');
                        return false;
                    }

                    function BindUnbilledReprClms() {
                        TotInvAmt = "";
                        $find("<%= ralGenerateInvoice.ClientID %>").show("<%= tblUnbilledclaims.ClientID %>");
                        var masterTableView = $find("<%= rgUnbilledClaims.ClientID %>").get_masterTableView();
                        PageMethods.BindUnbilledReprClms($find("<%=rcbgroup.ClientID%>").get_value(), masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(),
                                                            masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(),
                                                            BindUnbilledReprClmsSuccess, BindUnbilledReprClmsFailure);
                        return false;
                    }

                    function BindUnbilledReprClmsSuccess(result) {
                        var rgUnbilledClaims = $find("<%= rgUnbilledClaims.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgUnbilledClaims.set_virtualItemCount(result[0].RowCount);
                                rgUnbilledClaims.set_dataSource(result);
                                TotInvAmt = result[0].tot_inv_amt;
                                if (command == "OncommandEvent") {
                                    rgUnbilledClaims.clearSelectedItems();
                                    document.getElementById("<%= lnkInvAmt.ClientID%>").innerHTML = "0.00";
                                }
                                else {
                                    $telerik.findElement($find("<%= rgUnbilledClaims.ClientID %>").get_element(), "SelSelectCheckBox").checked = true;
                                }
                                rgUnbilledClaims.dataBind();
                                rgUnbilledClaims_OnGridCreated($find("<%=rgUnbilledClaims.ClientID%>"), '');
                                $find("<%=ralGenerateInvoice.ClientID %>").hide("<%=tblUnbilledclaims.ClientID %>");
                            }
                            else {
                                $find("<%=ralGenerateInvoice.ClientID %>").hide("<%=tblUnbilledclaims.ClientID %>");
                                alert(result[0].ErrMsg);
                                return false;
                            }
                        }
                        else {
                            BindEmpUnbilledReprClms();
                        }
                        $find("<%=ralGenerateInvoice.ClientID %>").hide("<%=tblUnbilledclaims.ClientID %>");
                        rgUnbilledClaims_OnGridCreated($find("<%=rgUnbilledClaims.ClientID%>"), '');
                        command = "";
                        return false;
                    }

                    function BindUnbilledReprClmsFailure(result) {
                        $find("<%=ralGenerateInvoice.ClientID %>").hide("<%=tblUnbilledclaims.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function imgRefresh_OnClientClick(sender, args) {
                        if ($find("<%= rcbgroup.ClientID%>").get_value() == "") {
                            alert("Please select a Group");
                            return false;
                        }
                        $telerik.findElement($find("<%= rgUnbilledClaims.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                        BindUnbilledReprClms();
                        return false;
                    }

                    function lnkClearFilter_OnClientClick(sender, args) {
                        clearFilter();
                        return false;
                    }

                    function lnkShowHideFilter_OnClientClick(sender) {
                        if ($find("<%= rcbgroup.ClientID%>").get_value() == "") {
                            alert("Please select a Group");
                            return false;
                        }
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgUnbilledClaims.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgUnbilledClaims.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgUnbilledClaims.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgUnbilledClaims.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                            clearFilter();
                        }
                        rgUnbilledClaims_OnGridCreated($find("<%= rgUnbilledClaims.ClientID %>"), '');
                        return false;
                    }

                    function clearFilter() {
                        var rgUnbilledClaims = $find("<%= rgUnbilledClaims.ClientID %>");
                        var filterRow = $telerik.$(rgUnbilledClaims.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "claim_ref").value = "";
                        $telerik.findElement(filterRow[0], "dos_from").value = "";
                        $telerik.findElement(filterRow[0], "dos_to").value = "";
                        $telerik.findElement(filterRow[0], "charged_amount").value = "";
                        $telerik.findElement(filterRow[0], "repriced_amount").value = "";
                        $telerik.findElement(filterRow[0], "savings_amount").value = "";
                        $telerik.findElement(filterRow[0], "chk_date").value = "";
                        $telerik.findElement(filterRow[0], "fee_percentage").value = "";

                        rgUnbilledClaims.get_masterTableView().get_filterExpressions().clear();
                        $telerik.findElement($find("<%= rgUnbilledClaims.ClientID %>").get_element(), "SelSelectCheckBox").checked = false;
                        if ($find("<%= rcbgroup.ClientID%>").get_value() != "") {
                            BindUnbilledReprClms();
                        }
                        else {
                            BindEmpUnbilledReprClms();
                        }

                        return false;
                    }

                    function rbGenerate_OnClientClicking(sender, args) {
                        if ($find("<%=rcbgroup.ClientID%>").get_value() == "") {
                            alert("Please select a Group");
                            return false;
                        }
                        if ($find("<%=rgUnbilledClaims.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select atleast a Claim(s)");
                            return false;
                        }
                        var clm_hdr_id_str = "";
                        var rgUnbilledClaims = $find("<%=rgUnbilledClaims.ClientID %>").get_masterTableView();
                        if (!$telerik.findElement($find("rgUnbilledClaims").get_element(), "SelSelectCheckBox").checked || rgUnbilledClaims.get_filterExpressions().toList() != "") {
                            var index;
                            for (index = 0; index < rgUnbilledClaims.get_selectedItems().length; index++) {
                                if (clm_hdr_id_str == "") {
                                    clm_hdr_id_str = rgUnbilledClaims.get_selectedItems()[index].getDataKeyValue("clm_hdr_id");
                                }
                                else {
                                    clm_hdr_id_str = clm_hdr_id_str + "|" + rgUnbilledClaims.get_selectedItems()[index].getDataKeyValue("clm_hdr_id");
                                }
                            }
                            if (confirm("Are you sure you want to Approve and Generate the Invoice?")) {
                                $find("<%= ralGenerateInvoice.ClientID %>").show("<%= tblUnbilledclaims.ClientID %>");
                                PageMethods.GenerateInvoice($find("<%= rcbgroup.ClientID%>").get_value(), clm_hdr_id_str, '<%= Session("Username") %>', '<%= Session("login_pwd") %>', GenerateInvoiceSuccess, GenerateInvoiceFailure);                                
                                return false;
                            }
                            else {
                                args.set_cancel(true);
                            }
                        }
                        else {
                            if (confirm("Are you sure you want to Approve and Generate the Invoice?")) {
                                $find("<%= ralGenerateInvoice.ClientID %>").show("<%= tblUnbilledclaims.ClientID %>");
                                PageMethods.GenerateInvoice($find("<%= rcbgroup.ClientID%>").get_value(), "ALL", '<%= Session("Username") %>', '<%= Session("login_pwd") %>', GenerateInvoiceSuccess, GenerateInvoiceFailure);
                                return false;
                            }
                            else {
                                args.set_cancel(true);
                            }
                        }
                    }

                    function GenerateInvoiceSuccess(result) {
                        if (result == "SUCCESS") {
                            alert("Invoice Approved and Generated Successfully");
                            $find("<%= ralGenerateInvoice.ClientID %>").hide("<%= tblUnbilledclaims.ClientID %>");
                            BindUnbilledReprClms();
                            return false;
                        }
                        else {
                            alert(result);
                            $find("<%= ralGenerateInvoice.ClientID %>").hide("<%= tblUnbilledclaims.ClientID %>");
                        }
                        return false;
                    }

                    function GenerateInvoiceFailure(result) {
                        $find("<%=ralGenerateInvoice.ClientID %>").hide("<%=tblUnbilledclaims.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }



                    function lnkInvAmt_OnClientClick(sender) {
                        if (document.getElementById("<%= lnkInvAmt.ClientID%>").innerHTML == "0.00") {
                            alert("Please select a claim");
                        }
                        else {
                            BindrgInvAmt();
                            $find("<%=rwInvAmt.ClientId%>").show();
                        }
                        return false;
                    }

                    function rgInvAmt_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort")
                            BindrgInvAmt();
                        return false;
                    }

                    function rgInvAmt_OnGridCreated(sender, args) {
                        var browserWinHeight = "";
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

                        var otherCtrlHt = 250;
                        var decideHeight = (browserWinHeight - otherCtrlHt) * 0.60;

                        var scrollArea = $find("<%= rgInvAmt.ClientID %>").GridDataDiv;
                          var dataHeight = $find($find("<%= rgInvAmt.ClientID %>").get_id()).get_masterTableView().get_element().clientHeight;

                          if (decideHeight > dataHeight) {
                              scrollArea.style.height = dataHeight + 17 + "px";
                              $find("<%= rgInvAmt.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgInvAmt.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decideHeight + "px";
                            $find("<%= rgInvAmt.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgInvAmt.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        if ($find("<%= rwInvAmt.ClientID %>") != null) {
                            $find("<%= rwInvAmt.ClientID %>").set_height(document.getElementById("<%= tblInvAmt.ClientID %>").clientHeight + 50);
                        }
                    }

                    function BindEmpInv() {
                        var masterTableView = $find("<%= rgInvAmt.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgInvAmt_OnGridCreated($find("<%= rgInvAmt.ClientID %>"), '');
                        return false;
                    }

                    function BindrgInvAmt() {
                        $find("<%= ralGenerateInvoice.ClientID %>").show("<%= tblUnbilledclaims.ClientID %>");
                        var clm_hdr_id = "";
                        var rgUnbilledClaims = $find("<%=rgUnbilledClaims.ClientID %>").get_masterTableView();
                        var index;
                        for (index = 0; index < rgUnbilledClaims.get_selectedItems().length; index++) {
                            if (clm_hdr_id == "") {
                                clm_hdr_id = rgUnbilledClaims.get_selectedItems()[index].getDataKeyValue("clm_hdr_id");

                            }
                            else {
                                clm_hdr_id = clm_hdr_id + "," + rgUnbilledClaims.get_selectedItems()[index].getDataKeyValue("clm_hdr_id");
                            }
                        }
                        PageMethods.BindInvoice(clm_hdr_id, $find("<%= rgInvAmt.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                            BindInvoiceSuccess, BindUnbilledReprClmsFailure);
                    }

                    function BindInvoiceSuccess(result) {
                        var masterTableView = $find("<%= rgInvAmt.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_dataSource(result);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();
                                if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                                $find("<%= ralGenerateInvoice.ClientID %>").hide("<%= tblUnbilledclaims.ClientID %>");
                                $find("<%=rwInvAmt.ClientId%>").set_title("Total Invoice Amount : " + masterTableView.get_selectedItems()[0].getDataKeyValue("InvTotAmt"));
                            }
                            else {
                                $find("<%= ralGenerateInvoice.ClientID %>").hide("<%= tblUnbilledclaims.ClientID %>");
                                alert(result[0].ErrMsg);
                                return false;
                            }
                        }
                        else {
                            BindEmpInv();
                        }
                        $find("<%= ralGenerateInvoice.ClientID %>").hide("<%= tblUnbilledclaims.ClientID %>");
                        rgInvAmt_OnGridCreated($find("<%= rgInvAmt.ClientID %>"), '');
                        return false;
                    }

                </script>
            </telerik:RadScriptBlock>
            <table>
                <tr>
                    <td>
                        <table id="tblGenInvoice" runat="server">
                            <tr>
                                <td style="vertical-align: top">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group Num :"></asp:Label>
                                </td>
                                <td style="vertical-align: top">
                                    <telerik:RadComboBox ID="rcbgroup" runat="server" Width="180px" DropDownWidth="320px" Height="200" EmptyMessage=""
                                        AppendDataBoundItems="true" EnableLoadOnDemand="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                        EnableTextSelection="true" HighlightTemplatedItems="true" Filter="StartsWith" AutoPostBack="false" OnClientKeyPressing="rcbGroup_OnClientKeyPressing"
                                        OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                        OnClientItemsRequested="rcbGroup_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged">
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
                                        <WebServiceSettings Path="../wsRepricingInv.asmx" Method="ActiveContractGrp"></WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td style="padding-left: 20px; vertical-align: top">
                                    <asp:Label ID="lblName" runat="server" Text="Group Name :"></asp:Label>
                                </td>
                                <td style="vertical-align: top">
                                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                                <td style="padding-left: 20px; vertical-align: top">
                                    <asp:Label ID="lblInvAmt" runat="server" Text="Invoice Amount :"></asp:Label>
                                </td>
                                <td style="vertical-align: top">
                                    <asp:LinkButton ID="lnkInvAmt" runat="server" AutoPostBack="false" ForeColor="Blue" OnClientClick="return lnkInvAmt_OnClientClick(this);">                                        
                                    </asp:LinkButton>
                                </td>
                            </tr>
                        </table>
                        <table id="tblUnbilledclaims" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td style="vertical-align: top;">
                                    <telerik:RadGrid ID="rgUnbilledClaims" runat="server" Width="100%" GridLines="None" AllowSorting="true"
                                        AllowFilteringByColumn="true" PageSize="300" PagerStyle-PageSizes="100,200,300" PagerStyle-AlwaysVisible="true"
                                        AllowPaging="true" AllowMultiRowSelection="true" GroupPanelPosition="Top" AutoGenerateColumns="false">
                                        <ClientSettings EnablePostBackOnRowClick="false">
                                            <Selecting AllowRowSelect="True" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="rgUnbilledClaims_OnGridCreated" OnRowDataBound="rgUnbilledClaims_OnRowDataBound"
                                                OnCommand="rgUnbilledClaims_OnCommand" OnRowSelected="rgUnbilledClaims_OnRowSelected" OnRowDeselected="rgUnbilledClaims_OnRowDeselected" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" Width="100%" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                            ClientDataKeyNames="clm_hdr_id,invoice_amount">
                                            <CommandItemTemplate>
                                                <table style="width: 100%">
                                                    <tr>
                                                        <td style="white-space: nowrap">
                                                            <asp:Label ID="lblUnbilledClaims" runat="server" Text="Unbilled Repriced Claims" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td style="width: 70px; white-space: nowrap" align="right">
                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px">
                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 30px">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridClientSelectColumn UniqueName="Sel">
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridBoundColumn FilterControlWidth="120px" FilterControlAltText="Filter claim_ref column"
                                                    DataField="claim_ref" AutoPostBackOnFilter="true" HeaderText="Claim Ref #" UniqueName="claim_ref"
                                                    CurrentFilterFunction="StartsWith" SortExpression="claim_ref">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="130px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn FilterControlWidth="90px" FilterControlAltText="Filter dos_from column"
                                                    DataField="dos_from" AutoPostBackOnFilter="true" HeaderText="DOS From Date"
                                                    UniqueName="dos_from" CurrentFilterFunction="EqualTo" SortExpression="dos_from"
                                                    DataFormatString="{0:MM-dd-yyyy}" FilterDateFormat="MM-dd-yyyy"
                                                    DataType="System.DateTime" PickerType="None">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                    <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Center" Width="100px" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn FilterControlWidth="90px" FilterControlAltText="Filter dos_to  column"
                                                    DataField="dos_to" AutoPostBackOnFilter="true" HeaderText="DOS To Date"
                                                    UniqueName="dos_to" CurrentFilterFunction="EqualTo" SortExpression="dos_to"
                                                    DataFormatString="{0:MM-dd-yyyy}" FilterDateFormat="MM-dd-yyyy"
                                                    DataType="System.DateTime" PickerType="None">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                    <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Center" Width="100px" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn FilterControlWidth="90px" FilterControlAltText="Filter chk_date column"
                                                    DataField="chk_date" AutoPostBackOnFilter="true" HeaderText="Process Date"
                                                    UniqueName="chk_date" CurrentFilterFunction="EqualTo" SortExpression="chk_date"
                                                    DataFormatString="{0:MM-dd-yyyy}" FilterDateFormat="MM-dd-yyyy"
                                                    DataType="System.DateTime" PickerType="None">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Height="100px" />
                                                    <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Center" Width="100px" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn FilterControlWidth="110px" FilterControlAltText="Filter charged_amount column"
                                                    DataField="charged_amount" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                    HeaderText="Charged Amount" DataType="System.Decimal" UniqueName="charged_amount"
                                                    SortExpression="charged_amount">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="120px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn FilterControlWidth="110px" FilterControlAltText="Filter repriced_amount column"
                                                    DataField="repriced_amount" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                    HeaderText="Repriced Amount" DataType="System.Decimal" UniqueName="repriced_amount"
                                                    SortExpression="repriced_amount">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="120px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn FilterControlWidth="100px" FilterControlAltText="Filter savings_amount column"
                                                    DataField="savings_amount" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                    HeaderText="Savings Amount" DataType="System.Decimal" UniqueName="savings_amount"
                                                    SortExpression="savings_amount">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="110px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn FilterControlWidth="70px" FilterControlAltText="Filter fee_percentage column"
                                                    DataField="fee_percentage" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                    HeaderText="Fee %" DataType="System.Decimal" UniqueName="fee_percentage"
                                                    SortExpression="fee_percentage">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="90px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="invoice_amount" AutoPostBackOnFilter="true" HeaderText="Invoice Amount"
                                                    DataType="System.Decimal" UniqueName="invoice_amount" SortExpression="invoice_amount" Visible="false">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="0px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 100%" align="center">
                                    <telerik:RadButton ID="rbGenerate" runat="server" Text="Approve & Generate Invoice" Style="text-align: center"
                                        ToolTip="Approve & Generate Invoice" AutoPostBack="false" OnClientClicking="rbGenerate_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table id="tblWinInvAmt" runat="server" width="100%" style="display: none;">
                            <tr>
                                <td>
                                    <telerik:RadWindow runat="server" ID="rwInvAmt" Modal="true" VisibleStatusbar="false"
                                        Behaviors="Move,Close" Width="850px" Height="400px" KeepInScreenBounds="true">
                                        <ContentTemplate>
                                            <table id="tblInvAmt" runat="server" style="width: 100%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgInvAmt" runat="server" Width="100%" GridLines="None" GroupPanelPosition="Top" AllowSorting="true">
                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                <Selecting AllowRowSelect="True" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <ClientEvents OnCommand="rgInvAmt_OnCommand" OnGridCreated="rgInvAmt_OnGridCreated" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="false" Width="100%" AllowMultiColumnSorting="true" ClientDataKeyNames="InvoiceAmt,InvTotAmt">
                                                                <NoRecordsTemplate>
                                                                    No records to display.
                                                                </NoRecordsTemplate>
                                                                <Columns>
                                                                    <telerik:GridBoundColumn HeaderText="Period" DataField="Period" UniqueName="Period" SortExpression="Period"
                                                                        AllowSorting="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                                        <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Center" Width="200px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Fee % " DataField="fee_percentage" UniqueName="fee_percentage"
                                                                        AllowSorting="true" SortExpression="fee_percentage">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" />
                                                                        <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Right" Width="80px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ChargedAmt" HeaderText="Charged Amount" DataType="System.Decimal"
                                                                        UniqueName="ChargedAmt" SortExpression="ChargedAmt">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="120px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="RepricedAmt" HeaderText="Repriced Amount" DataType="System.Decimal"
                                                                        UniqueName="RepricedAmt" SortExpression="RepricedAmt">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="120px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="SavingsAmt" HeaderText="Savings Amount" DataType="System.Decimal"
                                                                        UniqueName="SavingsAmt" SortExpression="SavingsAmt">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="120px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridTemplateColumn DataField="InvoiceAmt" HeaderText="Invoice Amount" DataType="System.Decimal"
                                                                        UniqueName="InvoiceAmt" SortExpression="InvoiceAmt">
                                                                        <ClientItemTemplate>
                                                                            #= InvoiceAmt #
                                                                        </ClientItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="120px" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ContentTemplate>
                                    </telerik:RadWindow>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
