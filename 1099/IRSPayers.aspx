<%@ Page Language="VB" AutoEventWireup="false" CodeFile="IRSPayers.aspx.vb" Inherits="_1099_IRSPayers" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmIRSPayers" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpIRSPayers" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsmIRSPayers" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramIRSPayers" runat="server">
        <ClientEvents />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblIRSPayers">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblIRSPayers" LoadingPanelID="ralpIRSPayers" />
                    <telerik:AjaxUpdatedControl ControlID="tblPayers" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbIRSPayers" runat="server">
        <script type="text/javascript">
            var BnkAccID, BnkAccCode, Description, CurrEditRow;
            var IsAddNewFlag = "N", IsDeleteFlag = "Y";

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
            }

            function rgPayers_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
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
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHeight = 250;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";

                if ($find("<%= rwPayers.ClientID %>") != null) {
                    $find("<%= rwPayers.ClientID %>").set_height(document.getElementById("<%= tblPayers.ClientID %>").clientHeight + 75 + "px");

                }
            }

            function rgPayers_OnCommand(sender, args) {
                if (sender.get_masterTableView().get_dataItems().length == 0)
                    EmptyGrid();
                else
                    BindGrid();
                args.set_cancel(true);
            }

            function ibAddPayer_OnClientClick(sender, event) {
                var grid = $find("<%= rgAssgBnkAcc.ClientID %>");
                if (grid.get_batchEditingManager() != null) {
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false) {
                            return false;
                        }
                    }
                }
            }

            function ibSearchPayer_OnClientClick(sender, event) {
                var grid = $find("<%= rgAssgBnkAcc.ClientID %>");
                if (grid.get_batchEditingManager() != null) {
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false) {
                            return false;
                        }
                    }
                }
                $find("<%= rtbPayTIN.ClientID%>").set_value("");
                $find("<%= rntbIRSYear.ClientID%>").set_value("");
                $find("<%= rtbFstPayName.ClientID%>").set_value("");
                $find("<%= rtbSecondPayName.ClientID%>").set_value("");
                $find("<%= rwPayers.ClientID %>").show();
                EmptyGrid();
                return false;
            }

            function EmptyGrid() {
                $find("<%= rgPayers.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgPayers.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwPayers.ClientID %>").set_height(230);
                $find("<%= rgPayers.ClientID %>").GridDataDiv.style.height = "50px"
                $find("<%=rtbPayTIN.ClientID %>").focus();
            }

            function BindGrid() {
                $find("<%=ralpIRSPayers.ClientID %>").show("<%=rgPayers.ClientID %>");
                var filterCond = "";
                var masterTableView = $find("<%= rgPayers.ClientID%>").get_masterTableView();
                if ($find("<%= rtbPayTIN.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND ip.pay_tin  like '" + $find("<%= rtbPayTIN.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rntbIRSYear.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND ip.irs_year like '" + $find("<%= rntbIRSYear.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rtbFstPayName.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND ip.first_payer_name  like '" + $find("<%= rtbFstPayName.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rtbSecondPayName.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND ip.second_payer_name  like '" + $find("<%= rtbSecondPayName.ClientID %>").get_value() + "%'";
                }
                if (masterTableView.get_sortExpressions().toString() == "")
                    PageMethods.GetPayers("", filterCond, GetPayersSuccess, GetPayersFailure);
                else
                    PageMethods.GetPayers(masterTableView.get_sortExpressions().toString(), filterCond, GetPayersSuccess, GetPayersFailure);
            }

            function GetPayersSuccess(Payers) {
                var rgPayers = $find("<%= rgPayers.ClientID %>").get_masterTableView();

                if (Payers.length > 0) {
                    if (Payers[0].ErrMsg == "SUCCESS") {
                        rgPayers.set_dataSource(Payers)
                        rgPayers.dataBind();
                        $find("<%= rgPayers.ClientID %>").get_masterTableView().clearSelectedItems();
                    }
                    else {
                        alert(Payers[0].ErrMsg);
                    }
                }
                else {
                    EmptyGrid();
                }
                rgPayers_OnGridCreated($find("<%= rgPayers.ClientID %>"), '');
                $find("<%= ralpIRSPayers.ClientID %>").hide("<%= rgPayers.ClientID %>");
                $find("<%= rwPayers.ClientID %>").set_height(document.getElementById("<%= tblPayers.ClientID %>").clientHeight + 75 + "px");

            }

            function GetPayersFailure(result) {
                $find("<%= ralpIRSPayers.ClientID %>").hide("<%= rgPayers.ClientID %>");
                alert(result.get_message());
            }

            function rbFind_OnClientClicked(sender, args) {
                BindGrid();
            }

            function rgPayers_OnRowSelected(sender, args) {
                var grid = sender;
                var MasterTable = grid.get_masterTableView();
                var row = MasterTable.get_dataItems()[args.get_itemIndexHierarchical()];
                document.getElementById("<%= hfIRSPayerID.ClientID  %>").value = MasterTable.get_selectedItems()[0].getDataKeyValue("IRSPayerID");
                $find("<%=rwPayers.ClientID %>").close();
                document.getElementById("<%=btnClick.ClientID %>").click();
            }

            function IRSTextBoxKeyPress(sender, event) {
                if (event.keyCode == 13 || event.keyCode == 10) {
                    BindGrid();
                }
                $find("<%=rwBankAccount.ClientID %>").close();
            }

            function rb_OnClientClicking(sender, args) {
                var grid = $find("<%= rgAssgBnkAcc.ClientID %>");
                if (grid.get_batchEditingManager() != null) {
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false) {
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }
                if (sender.get_id().indexOf("rbDeletePayer") != -1) {
                    if (confirm("Are you sure you want to delete this Payer?") == false) {
                        args.set_cancel(true);
                    }
                }
            }

            function rgAssgBnkAcc_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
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
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.62;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rgAssgBnkAcc_OnCommand(sender, args) {
                if (sender.get_batchEditingManager() != null && (args.get_commandName() != "BatchEdit" && args.get_commandName() != "RebindGrid" && args.get_commandName() != "InitInsert" && args.get_commandName() != "Delete")) {
                    if (sender.get_batchEditingManager().hasChanges(sender.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false)
                            args.set_cancel(true);
                    }
                }
            }

            function RecInsert_OnClientClick(sender) {
                var grid = $find("<%= rgAssgBnkAcc.ClientID %>");

                if (document.getElementById("<%= hfIRSPayerID.ClientID%>").value == "") {
                    alert("Please select/create a Payer");
                }
                else
                    grid.get_masterTableView().fireCommand("InitInsert", "");
                rgAssgBnkAcc_OnGridCreated($find("<%= rgAssgBnkAcc.ClientID %>"), '');
                return false;
            }

            function ibSaveChanges_OnClientClick() {                
                var grid = $find("<%= rgAssgBnkAcc.ClientID %>");
                var BnkAccCodeList = new Array(), l_bnk_acc_code;
                var dataItemCount = grid.get_masterTableView().get_dataItems().length;
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) { // check whether the new items has duplicate only if the table has changes.
                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        if (grid.get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0) {    // Check only for new items as edit is not allowed.
                            if ($telerik.findControl(grid.get_masterTableView().getCellByColumnUniqueName(grid.get_masterTableView().get_dataItems()[itemIndex], "BNK_ACC_CODE"), "rtbAccCode") != null)
                                l_bnk_acc_code = $telerik.findControl(grid.get_masterTableView().getCellByColumnUniqueName(grid.get_masterTableView().get_dataItems()[itemIndex], "BNK_ACC_CODE"), "rtbAccCode").get_value();
                            else
                                l_bnk_acc_code = grid.get_masterTableView().getCellByColumnUniqueName(grid.get_masterTableView().get_dataItems()[itemIndex], "BNK_ACC_CODE").innerText;                           
                            BnkAccCodeList.push(l_bnk_acc_code);       // add all the Account Code in the array.
                        }
                        else
                            break;
                    }

                    BnkAccCodeList.sort();   // sort the array.                    
                    var listCount = BnkAccCodeList.length;
                    for (arrayIndex = 0; arrayIndex < listCount - 1; arrayIndex++) {                 
                        if (BnkAccCodeList[arrayIndex].trim() == BnkAccCodeList[arrayIndex + 1].trim()) {       // Check for duplicate. 
                            alert("Same Account code is assigned more than once. Account Code '" + BnkAccCodeList[arrayIndex] + "'");
                            return false;
                        }
                    }
                }
                if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("No Changes to save");
                    return false;
                }
                grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                return false;
            }

            function ibCancelChanges_OnClientClick() {
                var grid = $find("<%= rgAssgBnkAcc.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                    if (res == false)
                        return false;
                }
                grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                return false;
            }

            function showHideClearFilter_OnClientClick(sender) {
                var grid = $find("<%= rgAssgBnkAcc.ClientID %>");
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                    if (res == false)
                        return false;
                }
            }

            function rgAssgBnkAcc_OnBatchEditOpening(sender, args) {
                if (args.get_row().id.toString().indexOf("-") == -1)
                    args.set_cancel(true);
            }

            function rgAssgBnkAcc_OnBatchEditOpened(sender, args) {
                if (IsAddNewFlag == "Y") {
                    if (args.get_columnUniqueName() == "BNK_ACC_CODE") {
                        var rtbAccCode = $telerik.findControl(args.get_cell(), "rtbAccCode");
                        rtbAccCode.set_value(BnkAccCode);
                    }

                    if (args.get_columnUniqueName() == "DESCRIPTION") {
                        var lblDescription = $telerik.findElement(args.get_cell(), "lblDescription");
                        lblDescription.innerHTML = Description;
                    }

                    if (args.get_columnUniqueName() == "BNK_ACC_ID") {
                        var rtbBnkAccID = $telerik.findControl(args.get_cell(), "rtbBnkAccID");
                        rtbBnkAccID.set_value(BnkAccID);
                    }
                }

                if (args.get_columnUniqueName() == "ADDRESS") {
                    var lblAddress = $telerik.findElement(args.get_cell(), "lblAddress");
                    if (IsAddNewFlag == "Y") {
                        lblAddress.innerHTML = "100";
                    }                    

                    if (args.get_row().id.indexOf("-") != -1) {
                        for (var i = 0; i < $find('<%= rgAssgBnkAcc.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                            var row = $find('<%= rgAssgBnkAcc.ClientID%>').get_masterTableView().get_dataItems()[i];
                            if (row.get_itemIndexHierarchical().indexOf("-") != -1) {
                                $find('<%= rgAssgBnkAcc.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "Delete").style.visibility = "hidden";
                            }
                            else
                                break;
                        }
                    }
                }

            }

            function rgAssgBnkAcc_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "ADDRESS") {
                    if (args.get_row().id.indexOf("-") != -1) {
                        for (var i = 0; i < $find('<%= rgAssgBnkAcc.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                            var row = $find('<%= rgAssgBnkAcc.ClientID%>').get_masterTableView().get_dataItems()[i];
                            if (row.get_itemIndexHierarchical().indexOf("-") != -1) {
                                $find('<%= rgAssgBnkAcc.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "Delete").style.visibility = "";
                            }
                            else
                                break;
                        }
                    }
                }
            }

            function imgDelete_OnClientClick(sender, AccCode) {
                if (IsDeleteFlag == "Y") {
                    PageMethods.Check_IRS_Prints(document.getElementById("<%=hfIRSPayerID.ClientID %>").value,
                                function Check_IRS_Prints_Success(result) {
                                    result = result.split("|");
                                    if (result[0] == "SUCCESS" && result[1] == undefined) {
                                        IsDeleteFlag = "N";
                                        var ret = confirm("Are you sure you want to delete - " + AccCode + "?");
                                        if (ret == false) {
                                            IsDeleteFlag = "Y";
                                            return false;
                                        }
                                        else {
                                            sender.click();
                                        }
                                    }
                                    else if (result[0] == "SUCCESS" && result[1] != undefined) {
                                        var res = confirm("There are " + result[1] + " IRS 1099 Record(s) found for this Payer in the system. Are you sure want to delete this Payer?");
                                        if (res == false) {
                                            return false;
                                        }
                                        else {
                                            alert("Please Re-Generate IRS 1099 Print(s) for this Payer");
                                        }
                                    }
                                    else if (result[0] == "FAILURE" && result[1] != undefined) {
                                        alert(result[1]);
                                        return false;
                                    }
                                }, Check_IRS_Prints_Failure);
                    return false;
                }
                else if (IsDeleteFlag == "N") {
                    IsDeleteFlag = "Y";
                }
            }

            function Check_IRS_Prints_Failure(result) {
                alert(result.get_message());
            }

            function rgBankAccounts_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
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
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHeight = 250;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function ibSearchAccount_OnClientClick(sender) {
                var BnkaccID = $telerik.findControl($find("<%= rgAssgBnkAcc.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().cells[2], "rtbBnkAccID").get_value();
                // assign value for currEditRow if the pty_id is entered for the row so that it will not be overwritten.
                if (BnkaccID != "")
                    CurrEditRow = "";
                else
                    CurrEditRow = $find("<%= rgAssgBnkAcc.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                $find("<%= rtbAccountCode.ClientID%>").set_value("");
                $find("<%= rtbAccDesc.ClientID%>").set_value("");
                $find("<%=rwBankAccount.ClientID %>").show();
                $find("<%= rgBankAccounts.ClientID%>").get_masterTableView().clearSelectedItems();
                EmptyAccountGrid();
                return false;
            }

            function rgBankAccounts_OnCommand(sender, args) {
                BindAccountGrid();
                args.set_cancel(true);
            }

            function EmptyAccountGrid() {
                $find("<%= rgBankAccounts.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%=rgBankAccounts.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgBankAccounts.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwBankAccount.ClientID %>").set_height(230);
                $find("<%= rgBankAccounts.ClientID %>").GridDataDiv.style.height = "50px"
                $find("<%= rtbAccountCode.ClientID%>").focus();
            }

            function BindAccountGrid() {
                $find("<%=ralpIRSPayers.ClientID %>").show("<%=rgBankAccounts.ClientID %>");
                var filterCond = "";
                var masterTableView = $find("<%= rgBankAccounts.ClientID%>").get_masterTableView();
                if ($find("<%= rtbAccountCode.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND ba.bnk_acc_code  like '" + $find("<%= rtbAccountCode.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rtbAccDesc.ClientID%>").get_value() != "") {
                    filterCond = filterCond + " AND ba.description like '" + $find("<%= rtbAccDesc.ClientID %>").get_value() + "%'";
                }

                if (masterTableView.get_sortExpressions().toString() == "")
                    PageMethods.GetBankAccounts("", filterCond, GetBankAccountSuccess, GetBankAccountFailure);
                else
                    PageMethods.GetBankAccounts(masterTableView.get_sortExpressions().toString(), filterCond, GetBankAccountSuccess, GetBankAccountFailure);
            }

            function GetBankAccountSuccess(BankAccount) {
                var rgBankAccounts = $find("<%= rgBankAccounts.ClientID %>").get_masterTableView();

                if (BankAccount.length > 0) {
                    if (BankAccount[0].ErrMsg == "SUCCESS") {
                        rgBankAccounts.set_dataSource(BankAccount)
                        rgBankAccounts.dataBind();
                        $find("<%= ralpIRSPayers.ClientID %>").hide("<%= rgBankAccounts.ClientID %>");
                    }
                    else {
                        alert(BankAccount[0].ErrMsg);
                    }
                }
                else {
                    EmptyAccountGrid();
                    $find("<%= ralpIRSPayers.ClientID %>").hide("<%= rgBankAccounts.ClientID %>");
                }

                rgBankAccounts_OnGridCreated($find("<%= rgBankAccounts.ClientID %>"), '');
                $find("<%= ralpIRSPayers.ClientID %>").hide("<%= rgBankAccounts.ClientID %>");
                $find("<%= rwBankAccount.ClientID %>").set_height(document.getElementById("<%= tblBnkAcc.ClientID %>").clientHeight + 75 + "px");            
            }

            function GetBankAccountFailure(result) {
                $find("<%= ralpIRSPayers.ClientID %>").hide("<%= rgBankAccounts.ClientID %>");
                alert(result.get_message());
            }

            function rbAccFind_OnClientClicked(sender, args) {
                $find("<%= ralpIRSPayers.ClientID %>").show("<%= rgBankAccounts.ClientID %>");
                BindAccountGrid();
            }

            function TextBoxKeyPress(sender, event) {
                if (event.keyCode == 13 || event.keyCode == 10) {
                    BindAccountGrid();
                }
            }

            function rbOk_OnClientClicked(sender, args) {
                var itemIndex;
                var grid = $find("<%=rgBankAccounts.ClientID %>");
                var itemLength = grid.get_masterTableView().get_selectedItems().length;
                for (itemIndex = 0; itemIndex < itemLength; itemIndex++) {
                    BnkAccID = grid.get_masterTableView().get_selectedItems()[itemIndex].getDataKeyValue("BnkAccID");
                    BnkAccCode = grid.get_masterTableView().get_selectedItems()[itemIndex].getDataKeyValue("BnkAccCode");
                    Description = grid.get_masterTableView().get_selectedItems()[itemIndex].getDataKeyValue("Description");
                    if (itemIndex == 0 && CurrEditRow != "") {
                        $find("<%= rgAssgBnkAcc.ClientID%>").get_batchEditingManager().openRowForEdit(CurrEditRow);
                        $telerik.findControl($find("rgAssgBnkAcc").get_batchEditingManager().get_currentlyEditedRow().cells[0], "rtbAccCode").set_value(BnkAccCode);
                        $telerik.findElement($find("rgAssgBnkAcc").get_batchEditingManager().get_currentlyEditedRow().cells[1], "lblDescription").innerHTML = Description;
                        $telerik.findControl($find("rgAssgBnkAcc").get_batchEditingManager().get_currentlyEditedRow().cells[2], "rtbBnkAccID").set_value(BnkAccID);
                        $telerik.findElement($find("rgAssgBnkAcc").get_batchEditingManager().get_currentlyEditedRow().cells[3], "lblAddress").innerHTML = "100";
                    }
                    else {
                        IsAddNewFlag = "Y";
                        $find("<%=rgAssgBnkAcc.ClientID%>").get_masterTableView().fireCommand("InitInsert", "");
                        IsAddNewFlag = "N";
                    }
                }
                $find("<%=rwBankAccount.ClientID %>").close();
                rgAssgBnkAcc_OnGridCreated($find("<%=  rgAssgBnkAcc.ClientID %>"), '');
            }

            function rbCancel_OnClientClicking(sender, args) {
                $find("<%=rwBankAccount.ClientID %>").close();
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
        </script>
    </telerik:RadScriptBlock>
    <table id="tblIRSPayers" runat="server" width="100%" style="table-layout: fixed;">
        <tr>
            <td>
                <table width="100%" style="table-layout: fixed; white-space: nowrap;" cellspacing="1"
                    cellpadding="0">
                    <tr>
                        <td>
                            <telerik:RadDataForm ID="rdfIRSPayers" runat="server" RenderMode="Classic" DataSourceID="edsIRSPayers"
                                DataSourceCount="0" DataKeyNames="IRS_PAYER_ID">
                                <ValidationSettings ValidationGroup="vgIRSPayers" />
                                <ItemTemplate>
                                </ItemTemplate>
                                <InsertItemTemplate>
                                    <table cellspacing="1" cellpadding="0" style="white-space: nowrap; table-layout: fixed;
                                        width: 100%;">
                                        <tr>
                                            <td valign="top" style="width: 28px;">
                                                <table>
                                                    <tr>
                                                        <td valign="top">
                                                            <asp:ImageButton ID="ibSearchPayer" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                                ToolTip="Search Payer" TabIndex="1" Width="18px" Height="18px" OnClientClick="return ibSearchPayer_OnClientClick(this,event);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                            <td valign="top">
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td valign="top" style="width: 130px;">
                                                            <asp:Label ID="lblTIN" runat="server" Text="TIN"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 140px;">
                                                            <telerik:RadTextBox ID="rtbTIN" runat="server" Width="120px" Text='<%# Bind("PAY_TIN") %>'
                                                                TabIndex="2" Style="text-transform: uppercase;" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="9">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblTINErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 40px">
                                                            <asp:Label ID="lblYear" runat="server" Text="Year"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 80px;">
                                                            <telerik:RadNumericTextBox ID="rntbYear" runat="server" Width="60px" TabIndex="3"
                                                                DataType="Double" CssClass="AlignRight" MaxLength="4" NumberFormat-GroupSeparator=""
                                                                NumberFormat-DecimalDigits="0" Text='<%# Bind("IRS_YEAR") %>' onkeydown="PreventBackSpaceTemp(this,event);"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblYearErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:CheckBox ID="cbGenerate" runat="server" Checked="true" TabIndex="4" Text="Generate?" />
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                        </td>
                                                        <td colspan="2">
                                                            <asp:RequiredFieldValidator ID="rfvTin" runat="server" ControlToValidate="rtbTIN"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter TIN</asp:RequiredFieldValidator>
                                                        </td>
                                                        <td>
                                                            <asp:RequiredFieldValidator ID="rfvYear" runat="server" ControlToValidate="rntbYear"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter Year</asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td valign="top" style="width: 130px;">
                                                            <asp:Label ID="lblFirstPayerName" runat="server" Text="First Payer Name"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadTextBox ID="rtbFirstPayerName" runat="server" Width="567px" Text='<%# Bind("FIRST_PAYER_NAME") %>'
                                                                TabIndex="5" Style="text-transform: uppercase;" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="40">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblFPNErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                        </td>
                                                        <td colspan="2">
                                                            <asp:RequiredFieldValidator ID="rfvFirstPayerName" runat="server" ControlToValidate="rtbFirstPayerName"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter First Payer Name</asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td valign="top" style="width: 130px;">
                                                            <asp:Label ID="lblSecondPayerName" runat="server" Text="Second Payer Name"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadTextBox ID="rtbSecondPayerName" runat="server" Width="567px" Text='<%# Bind("SECOND_PAYER_NAME") %>'
                                                                TabIndex="6" Style="text-transform: uppercase;" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="40">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td valign="top" style="width: 130px;">
                                                            <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadTextBox ID="rtbAddress" runat="server" Width="567px" Text='<%# Bind("ADDRESS") %>'
                                                                Style="text-transform: uppercase;" TabIndex="7" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="40">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblAddErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                        </td>
                                                        <td colspan="2">
                                                            <asp:RequiredFieldValidator ID="rfvAddress" runat="server" ControlToValidate="rtbAddress"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter Address</asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td valign="top" style="width: 130px;">
                                                            <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 170px">
                                                            <telerik:RadTextBox ID="rtbCity" runat="server" Width="150px" Text='<%# Bind("CITY") %>'
                                                                TabIndex="8" Style="text-transform: uppercase;" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="40">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblCityErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 35px">
                                                            <asp:Label ID="lblState" runat="server" Text="State"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 50px">
                                                            <telerik:RadTextBox ID="rtbState" runat="server" Width="30px" Text='<%# Bind("STATE") %>'
                                                                Style="text-transform: uppercase;" TabIndex="9" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="2">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblStateErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 25px">
                                                            <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 120px">
                                                            <telerik:RadTextBox ID="rtbZip" runat="server" Width="96px" Text='<%# Bind("ZIP") %>'
                                                                TabIndex="10" Style="text-transform: uppercase;" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="9">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblZipErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 40px">
                                                            <asp:Label ID="lblPhone" runat="server" Text="Phone"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 120px">
                                                            <telerik:RadTextBox ID="rtbPhone" runat="server" Width="120px" Text='<%# Bind("PHONE") %>'
                                                                TabIndex="11" Style="text-transform: uppercase;" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="15">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                        </td>
                                                        <td colspan="2">
                                                            <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter City</asp:RequiredFieldValidator>
                                                        </td>
                                                        <td>
                                                            <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rtbState"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter State</asp:RequiredFieldValidator>
                                                        </td>
                                                        <td>
                                                        </td>
                                                        <td>
                                                            <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter Zip</asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td style="width: 130px">
                                                        </td>
                                                        <td valign="top" style="width: 150px">
                                                            <asp:CheckBox ID="cbTransAgent" runat="server" Checked="false" Style="vertical-align: middle"
                                                                TabIndex="12" Text="Transfer Agent?" />
                                                        </td>
                                                        <td valign="top" style="width: 150px">
                                                            <asp:CheckBox ID="cbForeignCorp" runat="server" Checked="false" Style="vertical-align: middle"
                                                                TabIndex="13" Text="Foreign Corp?" />
                                                        </td>
                                                        <td valign="top">
                                                            <asp:CheckBox ID="cbCombinedFiler" runat="server" Checked="false" Style="vertical-align: middle"
                                                                TabIndex="14" Text="Combined Filer?" />
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table>
                                                    <tr align="center">
                                                        <td width="350px">
                                                        </td>
                                                        <td valign="top" align="center">
                                                            <telerik:RadButton ID="rbSave" runat="server" Text="Save" CommandName="PerformInsert"
                                                                TabIndex="15" ToolTip="Save" ValidationGroup="vgIRSPayers" OnClientClicking="rb_OnClientClicking">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                                TabIndex="16" ToolTip="Cancel" OnClientClicking="rb_OnClientClicking">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <table cellspacing="1" cellpadding="0" style="white-space: nowrap; table-layout: fixed;
                                        width: 100%;">
                                        <tr>
                                            <td valign="top" style="width: 56px;">
                                                <table>
                                                    <tr>
                                                        <td valign="top">
                                                            <asp:ImageButton ID="ibSearchPayer" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                                ToolTip="Search Payer" TabIndex="1" Width="18px" Height="18px" OnClientClick="return ibSearchPayer_OnClientClick(this,event);" />
                                                        </td>
                                                        <td valign="top">
                                                            <asp:ImageButton ID="ibAddPayer" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                TabIndex="2" CommandName="InitInsert" ToolTip="Add Payer" OnClientClick="return ibAddPayer_OnClientClick(this,event);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                            <td valign="top">
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td valign="top" style="width: 130px;">
                                                            <asp:Label ID="lblTIN" runat="server" Text="TIN"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 140px;">
                                                            <telerik:RadTextBox ID="rtbTIN" runat="server" Width="120px" Text='<%# Bind("PAY_TIN") %>'
                                                                TabIndex="3" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this,event);" MaxLength="9">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblTINErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 40px">
                                                            <asp:Label ID="lblYear" runat="server" Text="Year"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 80px;">
                                                            <telerik:RadNumericTextBox ID="rntbYear" runat="server" Width="60px" TabIndex="4"
                                                                DataType="Double" CssClass="AlignRight" MaxLength="4" NumberFormat-GroupSeparator=""
                                                                NumberFormat-DecimalDigits="0" Text='<%# Bind("IRS_YEAR") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this,event);">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblYearErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <asp:CheckBox ID="cbGenerate" runat="server" Checked='<%# IIF(Eval("GENERATE_FLAG") is DBNull.Value,"FALSE",IIF(Eval("GENERATE_FLAG")="Y", "TRUE","FALSE")) %>'
                                                                TabIndex="5" Text="Generate?" />
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                        </td>
                                                        <td colspan="2">
                                                            <asp:RequiredFieldValidator ID="rfvTin" runat="server" ControlToValidate="rtbTIN"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter TIN</asp:RequiredFieldValidator>
                                                        </td>
                                                        <td>
                                                            <asp:RequiredFieldValidator ID="rfvYear" runat="server" ControlToValidate="rntbYear"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter Year</asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td valign="top" style="width: 130px;">
                                                            <asp:Label ID="lblFirstPayerName" runat="server" Text="First Payer Name"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadTextBox ID="rtbFirstPayerName" runat="server" Width="567px" Text='<%# Bind("FIRST_PAYER_NAME") %>'
                                                                TabIndex="6" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this,event);" MaxLength="40">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblFPNErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                        </td>
                                                        <td colspan="2">
                                                            <asp:RequiredFieldValidator ID="rfvFirstPayerName" runat="server" ControlToValidate="rtbFirstPayerName"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter First Payer Name</asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td valign="top" style="width: 130px;">
                                                            <asp:Label ID="lblSecondPayerName" runat="server" Text="Second Payer Name"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadTextBox ID="rtbSecondPayerName" runat="server" Width="567px" Text='<%# Bind("SECOND_PAYER_NAME") %>'
                                                                TabIndex="7" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this,event);" MaxLength="40">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td valign="top" style="width: 130px;">
                                                            <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                        </td>
                                                        <td valign="top">
                                                            <telerik:RadTextBox ID="rtbAddress" runat="server" Width="567px" Text='<%# Bind("ADDRESS") %>'
                                                                TabIndex="8" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this,event);" MaxLength="40">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblAddErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                        </td>
                                                        <td colspan="2">
                                                            <asp:RequiredFieldValidator ID="rfvAddress" runat="server" ControlToValidate="rtbAddress"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter Address</asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td valign="top" style="width: 130px;">
                                                            <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 170px">
                                                            <telerik:RadTextBox ID="rtbCity" runat="server" Width="150px" Text='<%# Bind("CITY") %>'
                                                                TabIndex="9" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this,event);" MaxLength="40">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblCityErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 35px">
                                                            <asp:Label ID="lblState" runat="server" Text="State"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 50px">
                                                            <telerik:RadTextBox ID="rtbState" runat="server" Width="30px" Text='<%# Bind("STATE") %>'
                                                                MaxLength="2" TabIndex="10" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this,event);">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblStateErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 25px">
                                                            <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 120px">
                                                            <telerik:RadTextBox ID="rtbZip" runat="server" Width="96px" Text='<%# Bind("ZIP") %>'
                                                                MaxLength="9" TabIndex="11" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this,event);">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblZipErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 40px">
                                                            <asp:Label ID="lblPhone" runat="server" Text="Phone"></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 120px">
                                                            <telerik:RadTextBox ID="rtbPhone" runat="server" Width="120px" Text='<%# Bind("PHONE") %>'
                                                                MaxLength="15" TabIndex="12" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this,event);">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                        </td>
                                                        <td colspan="2">
                                                            <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter City</asp:RequiredFieldValidator>
                                                        </td>
                                                        <td>
                                                            <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rtbState"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter State</asp:RequiredFieldValidator>
                                                        </td>
                                                        <td>
                                                        </td>
                                                        <td>
                                                            <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayers">Please enter Zip</asp:RequiredFieldValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table cellspacing="1" cellpadding="0">
                                                    <tr>
                                                        <td style="width: 130px">
                                                        </td>
                                                        <td valign="top" style="width: 150px">
                                                            <asp:CheckBox ID="cbTransAgent" runat="server" Checked='<%# IIF(Eval("TRANSFER_AGENT_INDICATOR") is DBNull.Value,"FALSE",IIF(Eval("TRANSFER_AGENT_INDICATOR")="Y", "TRUE","FALSE")) %>'
                                                                Style="vertical-align: middle" TabIndex="13" Text="Transfer Agent?" />
                                                        </td>
                                                        <td style="width: 150px">
                                                            <asp:CheckBox ID="cbForeignCorp" runat="server" Checked='<%# IIF(Eval("FOREIGN_CORP_FLAG") is DBNull.Value,"FALSE",IIF(Eval("FOREIGN_CORP_FLAG")="Y", "TRUE","FALSE")) %>'
                                                                Style="vertical-align: middle" TabIndex="14" Text="Foreign Corp?" />
                                                        </td>
                                                        <td>
                                                            <asp:CheckBox ID="cbCombinedFiler" runat="server" Checked='<%# IIF(Eval("COMBINED_FILER") is DBNull.Value,"FALSE",IIF(Eval("COMBINED_FILER")="Y", "TRUE","FALSE")) %>'
                                                                Style="vertical-align: middle" TabIndex="15" Text="Combined Filer?" />
                                                            <asp:CheckBox ID="cbUserCanUpdate" runat="server" Checked='<%# IIF(Eval("USER_CAN_UPDATE") is DBNull.Value,"FALSE",IIF(Eval("USER_CAN_UPDATE")="Y", "TRUE","FALSE")) %>'
                                                                Style="display: none;" />
                                                        </td>
                                                    </tr>
                                                </table>
                                                <table>
                                                    <tr align="center">
                                                        <td width="320px">
                                                        </td>
                                                        <td valign="top" align="center">
                                                            <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" CommandName="Update"
                                                                ValidationGroup="vgIRSPayers" ToolTip="Update" TabIndex="16" OnClientClicking="rb_OnClientClicking">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                                ToolTip="Cancel" TabIndex="17" OnClientClicking="rb_OnClientClicking">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbDeletePayer" runat="server" Text="Delete" CommandName="Delete"
                                                                ToolTip="Delete" TabIndex="18" OnClientClicking="rb_OnClientClicking">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>
                                </EditItemTemplate>
                            </telerik:RadDataForm>
                        </td>
                    </tr>
                </table>
                <table>
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgAssgBnkAcc" runat="server" CellSpacing="0" DataSourceID="edsAssgBnkAcc"
                                GridLines="None" AllowSorting="true" Width="85%" ResolvedRenderMode="Classic"
                                AllowFilteringByColumn="false" AllowAutomaticInserts="true" AllowAutomaticUpdates="false"
                                AllowAutomaticDeletes="true" AllowMultiColumnSorting="true" AutoGenerateColumns="false">
                                <ValidationSettings ValidationGroup="vgAssgBnkAcc" />
                                <ClientSettings Selecting-AllowRowSelect="true">
                                    <ClientEvents OnGridCreated="rgAssgBnkAcc_OnGridCreated" OnCommand="rgAssgBnkAcc_OnCommand" OnBatchEditOpening ="rgAssgBnkAcc_OnBatchEditOpening"
                                        OnBatchEditOpened="rgAssgBnkAcc_OnBatchEditOpened" OnBatchEditClosed="rgAssgBnkAcc_OnBatchEditClosed" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                </ClientSettings>
                                <MasterTableView DataKeyNames="IRS_PAY_ACC_ID,BNK_ACC_ID" DataSourceID="edsAssgBnkAcc"
                                    TableLayout="Fixed" ClientDataKeyNames="IRS_PAY_ACC_ID" EditMode="Batch" CommandItemDisplay="Top"
                                    AllowMultiColumnSorting="true">
                                    <BatchEditingSettings EditType="Row" />
                                    <CommandItemTemplate>
                                        <table width="100%">
                                            <tr>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                        OnClientClick="return RecInsert_OnClientClick(this);" />
                                                </td>
                                                <td style="width: 170px">
                                                    <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Assigned Bank Accounts"
                                                        OnClientClick="return RecInsert_OnClientClick(this);"></asp:LinkButton>
                                                    <asp:Label ID="lblTitle" runat="server" Text="Assigned Bank Accounts" Visible="false"></asp:Label>
                                                </td>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                        OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                </td>
                                                <td style="width: 75px">
                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                </td>
                                                <td style="width: 20px">
                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                        OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                </td>
                                                <td style="width: 70px" align="right">
                                                    <asp:LinkButton ID="lnkClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                        OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                                    </asp:LinkButton>
                                                </td>
                                                <td style="width: 63px" align="right">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                        OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                                    </asp:LinkButton>
                                                </td>
                                                <td style="width: 20px" align="right">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return showHideClearFilter_OnClientClick(this)" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <NoRecordsTemplate>
                                        <center>
                                            No records to display.
                                        </center>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS.BNK_ACC_CODE column"
                                            HeaderText="Account Code" SortExpression="BANK_ACCOUNTS.BNK_ACC_CODE" UniqueName="BNK_ACC_CODE"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                            <InsertItemTemplate>
                                                <asp:ImageButton ID="ibSearchAccount" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                    TabIndex="19" Width="18px" Height="18px" Style="vertical-align: middle;" OnClientClick="return ibSearchAccount_OnClientClick(this);" />
                                                <telerik:RadTextBox ID="rtbAccCode" runat="server" Width="100px" Text='<%# Bind("BANK_ACCOUNTS.BNK_ACC_CODE") %>'
                                                    TabIndex="20" Style="vertical-align: top;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    ReadOnly="true">
                                                </telerik:RadTextBox>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvAccCode" runat="server" ControlToValidate="rtbAccCode"
                                                    ValidationGroup="vgAssgBnkAcc" Display="Dynamic" ErrorMessage="Please select Account Code"
                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                            </InsertItemTemplate>
                                            <EditItemTemplate>
                                                <asp:Label ID="lblAccCode" runat="server" SkinID="NoBold" Text='<%# Bind("BANK_ACCOUNTS.BNK_ACC_CODE") %>'></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblAccCode" runat="server" SkinID="NoBold" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_CODE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                Width="100px" />
                                            <ItemStyle VerticalAlign="Top" Width="100px" Wrap="false" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.DESCRIPTION" FilterControlAltText="Filter BANK_ACCOUNTS.DESCRIPTION column"
                                            HeaderText="Description" SortExpression="BANK_ACCOUNTS.DESCRIPTION" UniqueName="DESCRIPTION"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                            <EditItemTemplate>
                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("BANK_ACCOUNTS.DESCRIPTION") %>'></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("BANK_ACCOUNTS.DESCRIPTION") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                Width="130px" />
                                            <ItemStyle VerticalAlign="Top" Width="130px" Wrap="true" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn HeaderText="BnkAccID" UniqueName="BNK_ACC_ID" DataField="BNK_ACC_ID"
                                            DataType="System.Int32">
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbBnkAccID" runat="server" Width="100px" Text='<%# Bind("BNK_ACC_ID") %>'>
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblBnkAccID" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_ID") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                Width="0px" />
                                            <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn HeaderText="Address" UniqueName="ADDRESS" AllowFiltering="false">
                                            <EditItemTemplate>
                                                <asp:Label ID="lblAddress" runat="server" SkinID="NoBold"></asp:Label>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblAddress" runat="server" SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                                Width="140px" />
                                            <ItemStyle VerticalAlign="Top" Width="140px" Wrap="true" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="True" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="True" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
                <asp:EntityDataSource ID="edsIRSPayers" runat="server" DefaultContainerName="IRSSetupEntities"
                    EnableDelete="true" EnableInsert="true" EnableUpdate="true" EnableFlattening="false"
                    EntitySetName="IRS_PAYERS" Where="it.IRS_PAYER_ID=@IRS_PAYER_ID">
                    <WhereParameters>
                        <asp:ControlParameter ControlID="hfIRSPayerID" Name="IRS_PAYER_ID" PropertyName="Value"
                            DbType="Int32" />
                    </WhereParameters>
                    <InsertParameters>
                        <asp:Parameter Name="GENERATE_FLAG" DbType="String" />
                        <asp:Parameter Name="TRANSFER_AGENT_INDICATOR" DbType="String" />
                        <asp:Parameter Name="FOREIGN_CORP_FLAG" DbType="String" />
                        <asp:Parameter Name="COMBINED_FILER" DbType="String" />
                        <asp:Parameter Name="USER_CAN_UPDATE" DbType="String" DefaultValue="Y" />
                    </InsertParameters>
                    <UpdateParameters>
                        <asp:Parameter Name="GENERATE_FLAG" DbType="String" />
                        <asp:Parameter Name="TRANSFER_AGENT_INDICATOR" DbType="String" />
                        <asp:Parameter Name="FOREIGN_CORP_FLAG" DbType="String" />
                        <asp:Parameter Name="COMBINED_FILER" DbType="String" />
                        <asp:Parameter Name="USER_CAN_UPDATE" DbType="String" />
                    </UpdateParameters>
                </asp:EntityDataSource>
                <asp:EntityDataSource ID="edsAssgBnkAcc" runat="server" DefaultContainerName="IRSSetupEntities"
                    EnableDelete="true" EnableInsert="true" EnableUpdate="false" EnableFlattening="false"
                    EntitySetName="IRS_PAYER_ACCOUNTS" Where="it.IRS_PAYER_ID=@IRS_PAYER_ID" Include="BANK_ACCOUNTS"
                    OrderBy="it.BANK_ACCOUNTS.BNK_ACC_CODE">
                    <WhereParameters>
                        <asp:ControlParameter ControlID="hfIRSPayerID" Name="IRS_PAYER_ID" PropertyName="Value"
                            DbType="Int32" />
                    </WhereParameters>
                    <InsertParameters>
                        <asp:ControlParameter ControlID="hfIRSPayerID" Name="IRS_PAYER_ID" PropertyName="Value"
                            DbType="Int32" />
                        <asp:Parameter Name="USER_CAN_UPDATE" DbType="String" DefaultValue="Y" />
                    </InsertParameters>
                </asp:EntityDataSource>
                <asp:HiddenField ID="hfIRSPayerID" runat="server" Value="" />
            </td>
        </tr>
        <tr>
            <td>
                <asp:Button ID="btnClick" runat="server" Style="display: none;" />
            </td>
        </tr>
    </table>
    <telerik:RadWindow ID="rwPayers" runat="server" Title="IRS Payers" VisibleStatusbar="false"
        AutoSize="true" Modal="true" Behaviors="Move,Close" KeepInScreenBounds="true">
        <ContentTemplate>
            <table id="tblPayers" runat="server">
                <tr>
                    <td style="width: 100px;">
                        <asp:Label ID="lblPayTIN" runat="server" Text="Pay TIN:"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbPayTIN" runat="server" onkeydown="return IRSTextBoxKeyPress(this, event);"
                            TabIndex="1" MaxLength="9">
                        </telerik:RadTextBox>
                    </td>
                    <td style="width: 100px;">
                        <asp:Label ID="lblIRSYear" runat="server" Text="Irs Year:"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadNumericTextBox ID="rntbIRSYear" runat="server" TabIndex="2" DataType="Double"
                            CssClass="AlignRight" MaxLength="4" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0"
                            onkeydown="return IRSTextBoxKeyPress(this, event);">
                        </telerik:RadNumericTextBox>
                    </td>
                </tr>
                <tr>
                    <td style="white-space: nowrap;">
                        <asp:Label ID="lblFstPayName" runat="server" Text="First Payer Name:"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbFstPayName" runat="server" onkeydown="return IRSTextBoxKeyPress(this, event);"
                            TabIndex="3" MaxLength="40">
                        </telerik:RadTextBox>
                    </td>
                    <td style="white-space: nowrap;">
                        <asp:Label ID="lblSecondPayName" runat="server" Text="Second Payer Name:"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbSecondPayName" runat="server" onkeydown="return IRSTextBoxKeyPress(this, event);"
                            TabIndex="4" MaxLength="40">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td colspan="4" align="center">
                        <telerik:RadButton ID="rbFind" runat="server" AutoPostBack="false" Text="Find" OnClientClicked="rbFind_OnClientClicked"
                            TabIndex="5" ToolTip="Find Payer">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td colspan="4">
                        <telerik:RadGrid ID="rgPayers" runat="server" Width="700px" AllowSorting="true" EnableViewState="false">
                            <GroupingSettings CaseSensitive="false" />
                            <ClientSettings Selecting-AllowRowSelect="true">
                                <ClientEvents OnGridCreated="rgPayers_OnGridCreated" OnCommand="rgPayers_OnCommand"
                                    OnRowSelected="rgPayers_OnRowSelected" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ClientDataKeyNames="IRSPayerID">
                                <Columns>
                                    <telerik:GridClientSelectColumn>
                                        <HeaderStyle HorizontalAlign="center" Width="30px" />
                                        <ItemStyle HorizontalAlign="Center" Width="30px" />
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn DataField="IRSPayerID" FilterControlAltText="Filter IRSPayerID column"
                                        SortExpression="IRSPayerID" UniqueName="IRSPayerID" Display="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="PayTIN" FilterControlAltText="Filter PayTIN column"
                                        HeaderText="Pay TIN" SortExpression="PayTIN" UniqueName="PayTIN">
                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="IrsYear" FilterControlAltText="Filter IrsYear column"
                                        HeaderText="Irs Year" SortExpression="IrsYear" UniqueName="IrsYear">
                                        <HeaderStyle Width="60px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="60px" HorizontalAlign="Left" VerticalAlign="top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="FirstPayerName" FilterControlAltText="Filter FirstPayerName column"
                                        HeaderText="First Payer Name" SortExpression="FirstPayerName" UniqueName="FirstPayerName">
                                        <HeaderStyle Width="290px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="290px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="SecondPayerName" FilterControlAltText="Filter SecondPayerName column"
                                        HeaderText="Second Payer Name" SortExpression="SecondPayerName" UniqueName="SecondPayerName">
                                        <HeaderStyle Width="190px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="190px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    <telerik:RadWindow ID="rwBankAccount" runat="server" Title="Assign Bank Accounts to Payers"
        VisibleStatusbar="false" AutoSize="true" Modal="true" Behaviors="Move,Close"
        KeepInScreenBounds="true">
        <ContentTemplate>
            <table id ="tblBnkAcc" runat ="server">
                <tr>
                    <td>
                        <asp:Label ID="lblAccCode" runat="server" Text="Account Code:" Width="90px"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbAccountCode" runat="server" onkeydown="return TextBoxKeyPress(this, event);"
                            TabIndex="1" MaxLength="10" Width="100px">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblAccDesc" runat="server" Text="Description:" Width="70px"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbAccDesc" runat="server" onkeydown="return TextBoxKeyPress(this, event);"
                            TabIndex="2" MaxLength="60" Width="200px">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td colspan="4" align="center">
                        <telerik:RadButton ID="rbAccFind" runat="server" AutoPostBack="false" Text="Find"
                            OnClientClicked="rbAccFind_OnClientClicked" TabIndex="3">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td colspan="4">
                        <telerik:RadGrid ID="rgBankAccounts" runat="server" Width="500px" AllowSorting="true"
                            EnableViewState="false" AllowMultiRowSelection="true">
                            <GroupingSettings CaseSensitive="false" />
                            <ClientSettings Selecting-AllowRowSelect="true">
                                <ClientEvents OnGridCreated="rgBankAccounts_OnGridCreated" OnCommand="rgBankAccounts_OnCommand" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" ClientDataKeyNames="BnkAccID,BnkAccCode,Description">
                                <Columns>
                                    <telerik:GridClientSelectColumn>
                                        <HeaderStyle HorizontalAlign="center" Width="30px" />
                                        <ItemStyle HorizontalAlign="Center" Width="30px" />
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn DataField="BnkAccID" FilterControlAltText="Filter BnkAccID column"
                                        SortExpression="BnkAccID" UniqueName="BnkAccID" Display="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="BnkAccCode" FilterControlAltText="Filter BnkAccCode column"
                                        HeaderText="Account Code" SortExpression="BnkAccCode" UniqueName="BnkAccCode">
                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                        HeaderText="Description" SortExpression="Description" UniqueName="Description">
                                        <HeaderStyle Width="250px" Font-Bold="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td colspan="4" align="center">
                        <telerik:RadButton ID="rbOk" runat="server" AutoPostBack="false" Text="OK" OnClientClicked="rbOk_OnClientClicked">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbCancel" runat="server" AutoPostBack="false" Text="Cancel"
                            OnClientClicking="rbCancel_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    </form>
</body>
</html>
