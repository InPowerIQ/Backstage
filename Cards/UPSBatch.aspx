<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UPSBatch.aspx.vb" Inherits="Cards_UPS_Batch" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="fmUpsBatch" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmUPSBatch" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUPSBatch" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramUPSBatch" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUPSBatch">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUPSBatch" LoadingPanelID="ralpUPSBatch" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbUPSBatch" runat="server">
            <script type="text/javascript" language="javascript">
                var selectedAllChecked = false;

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                //Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/welcomeScreen.aspx";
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
                            if (keyCode === 8) {  // KeyCode 8 - BackSpace Key
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }

                function Generate() {
                    alert("UPS Batch is created successfully");
                    document.getElementById("<%=btnClick.ClientID %>").click();
                }

                function rbCreateUPSBatch_OnClientClicking(sender, args) {
                    var l_ups_txn_id = "";
                    var UPSTXNID = "";
                    var selectcount = $find("<%= rgUPSBatch.ClientID %>").get_masterTableView().get_selectedItems().length;

                    if ($find("<%= rtbDescription.ClientId%>").get_value() == "") {
                        alert("Please enter the batch description");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rtbFileName.ClientId %>").get_value() == "") {
                        alert("Please enter the file name");
                        args.set_cancel(true);
                    }
                    else if (selectcount == 0) {
                        alert('Please select atleast one record');
                        args.set_cancel(true);
                    }
                    else {
                        for (var Item = 0; Item < selectcount; Item++) {
                            l_ups_txn_id = $find("<%= rgUPSBatch.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("ups_txn_id");
                            if ((UPSTXNID != null) && (UPSTXNID != "")) {
                                UPSTXNID += ",";
                            }
                            UPSTXNID += l_ups_txn_id;
                        }
                        document.getElementById("<%= rgUPSBatch.ClientID %>").Value = UPSTXNID;
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") { //Keycode - 9 tab 
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgUPSBatch_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight; //grid dataheight store with mastertableheight calcualtion clientHeight
                    if (300 > dataHeight) {
                        scrollArea.style.height = dataHeight + 5 + "px";
                    }
                    else {
                        scrollArea.style.height = (500 * 0.67) + "px";
                    }
                }

                //Resize the grid while resizing the window
                window.onresize = function () {
                    rgUPSBatch_OnGridCreated($find("<%=rgUPSBatch.ClientID %>"), '');
                }

                var data = [];
                var cntErrMsg = 0;

                function rgUPSBatch_OnRowSelecting(sender, args) {

                    var ptyfidssn = ($find("<%=rgUPSBatch.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("ptyfidssn"));
                    var pty_id = $find("<%=rgUPSBatch.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("pty_id");
                    var pln_typ_id = $find("<%=rgUPSBatch.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("pln_typ_id");
                    var ups_tnx_id = $find("<%=rgUPSBatch.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("ups_txn_id");
                    var lblAddress = $telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblADDRESS").innerText;
                    var lblCity = $telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblCITY").innerText;
                    var lblst = $telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblstate").innerText;
                    var lblZip = $telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblZIP").innerText;

                    if (!selectedAllChecked) { //grid item all checked this condition checking                        

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lbllastName").innerText == "") {
                            alert("Last name is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch ");
                            args.set_cancel(true); // If Last Name column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblFNAME").innerText == "") {
                            alert("first name is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch ");
                            args.set_cancel(true); // If First Name column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblDOB").innerText == "") {
                            alert("Birth date is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch");
                            args.set_cancel(true); // If DOB column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblSEX").innerText == "") {
                            alert("Gender is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch");
                            args.set_cancel(true);  // If Gender column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblREL").innerText == "") {
                            alert("Relationship is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch");
                            args.set_cancel(true); // If Relationship column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblEffectiveDate").innerText == "") {
                            alert("Effective date is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch");
                            args.set_cancel(true); // If Effective Date column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblCOBRA").innerText == "") {
                            alert("Cobra flag is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch");
                            args.set_cancel(true); // If Cobra column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblAdd_change").innerText == "") {
                            alert("Add or Change value is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch");
                            args.set_cancel(true); // If Add or Change column is empty - this error message will show
                        }

                        if (lblAddress == "" || lblCity == "" || lblst == "" || lblZip == "") {
                            alert("Address  details is missing for fid ssn '" + ptyfidssn + "'"); // Address,City,State and Zip column is empty - this error message will show
                            //                            args.set_cancel(true);
                        }

                        PageMethods.CheckboxChecked(pty_id, pln_typ_id, ups_tnx_id, function CheckboxSuccess(result) {
                            if (result != "SUCCESS") {
                                alert(result);
                                args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].set_selected(false);
                            }
                        }, function CheckboxFailure(result) {
                            alert(result);
                        });
                    }
                    else {

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lbllastName").innerText == "") {
                            data[data.length] = { "Alert": "Last name is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch" };
                            args.set_cancel(true); // If Last Name column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblFNAME").innerText == "") {
                            data[data.length] = { "Alert": "First name is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch" };
                            args.set_cancel(true); // If First Name column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblDOB").innerText == "") {
                            data[data.length] = { "Alert": "Birth date is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch" };
                            args.set_cancel(true); // If DOB column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblSEX").innerText == "") {
                            data[data.length] = { "Alert": "Gender is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch" };
                            args.set_cancel(true);  // If Gender column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblREL").innerText == "") {
                            data[data.length] = { "Alert": "Relationship is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch" };
                            args.set_cancel(true); // If Relationship column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblEffectiveDate").innerText == "") {
                            data[data.length] = { "Alert": "Effective date is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch" };
                            args.set_cancel(true); // If Effective Date column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblCOBRA").innerText == "") {
                            data[data.length] = { "Alert": "Cobra flag is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch" };
                            args.set_cancel(true); // If Cobra column is empty - this error message will show
                        }

                        if ($telerik.findElement(args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].get_element(), "lblAdd_change").innerText == "") {
                            data[data.length] = { "Alert": "Add or Change value is missing for fid ssn'" + ptyfidssn + "' ,can not include this txn in the batch" };
                            args.set_cancel(true); // If Add or Change column is empty - this error message will show
                        }

                        if (lblAddress == "" || lblCity == "" || lblst == "" || lblZip == "") {
                            data[data.length] = { "Alert": "Address  details is missing for fid ssn '" + ptyfidssn + "'" }; // Address,City,State and Zip column is empty - this error message will show
                        }

                        PageMethods.CheckboxChecked(pty_id, pln_typ_id, ups_tnx_id, function CheckboxSuccess(result) {
                            cntErrMsg = cntErrMsg + 1;
                            if (result != "SUCCESS") {
                                data[data.length] = { "Alert": "'" + result + "'" };
                                args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].set_selected(false);
                                if (cntErrMsg == sender.get_masterTableView().get_dataItems().length) {
                                    cntErrMsg = 0;
                                    if (data.length > 0) {
                                        var rgAlertGrid = $find("<%= rgAlertGrid.ClientID %>").get_masterTableView();
                                        rgAlertGrid.set_dataSource(data);
                                        rgAlertGrid.dataBind();
                                        $find("<%= rwAlertMessage.ClientID %>").show();
                                        data = [];
                                    }
                                }
                            }
                            else {
                                if (cntErrMsg == sender.get_masterTableView().get_dataItems().length) {
                                    cntErrMsg = 0;
                                    if (data.length > 0) {
                                        var rgAlertGrid = $find("<%= rgAlertGrid.ClientID %>").get_masterTableView();
                                        rgAlertGrid.set_dataSource(data);
                                        rgAlertGrid.dataBind();
                                        $find("<%= rwAlertMessage.ClientID %>").show();
                                        data = [];
                                    }
                                }
                            }
                        }, function CheckboxFailure(result) {
                            alert(result);
                        });
                    }
                    return false;
                }

                function SelectAllCheckBox_onclick(sender, checkBoxID) {
                    if (sender.checked) {
                        selectedAllChecked = sender.checked;
                        $find("rgUPSBatch").get_masterTableView().clearSelectedItems();
                        $find("rgUPSBatch")._selectAllRows("rgUPSBatch_ctl00", "", event);
                        selectedAllChecked = false;
                    }
                    else {
                        selectedAllChecked = sender.checked;
                        $find("rgUPSBatch").get_masterTableView().clearSelectedItems();
                    }
                }

                function rwAlertMessage_OnClientShow(sender, args) {
                    rgAlertGrid_OnGridCreated($find("<%= rgAlertGrid.ClientID %>"), '');
                }

                function rgAlertGrid_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (500 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (500 * 0.67) + "px";
                    }
                }
                        
            </script>
        </telerik:RadScriptBlock>
        <table id="tblUPSBatch" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table width="100%">
                        <tr>
                            <td style="width: 105px">
                                <asp:Label ID="lblDescription" runat="server" Text="Batch Description">
                                </asp:Label>
                            </td>
                            <td style="width: 250px">
                                <telerik:RadTextBox ID="rtbDescription" runat="server" Width="240px" TabIndex="1"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 40px">
                                <asp:Label ID="lblStatus" runat="server" Text="Status">
                                </asp:Label>
                            </td>
                            <td style="width: 60px">
                                <telerik:RadTextBox ID="rtbStatus" runat="server" Width="50px" Text="NEW" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 60px">
                                <asp:Label ID="lblFileName" runat="server" Text="File name"></asp:Label>
                            </td>
                            <td style="width: 170px">
                                <telerik:RadTextBox ID="rtbFileName" runat="server" Width="160px" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 40px">
                                <asp:Label ID="lblAdd" runat="server" Text="Add?"></asp:Label>
                            </td>
                            <td style="width: 130px">
                                <telerik:RadComboBox ID="rcbAdd" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                    Width="120px" TabIndex="3">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="" Value="" />
                                        <telerik:RadComboBoxItem Text="DIVISION" Value="DIVISION" />
                                        <telerik:RadComboBoxItem Text="DEPARTMENT" Value="DEPARTMENT" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:CheckBox ID="cbRxedo" runat="server" Text="Rxedo?" TabIndex="4" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgUPSBatch" runat="server" DataSourceID="sdsUPSBatch" Width="100%"
                        AllowSorting="true" AllowMultiRowSelection="True" AllowFilteringByColumn="false"
                        AllowPaging="false" GroupingSettings-CaseSensitive="false" PagerStyle-AlwaysVisible="true">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgUPSBatch_OnGridCreated" OnRowSelecting="rgUPSBatch_OnRowSelecting" />
                            <Selecting AllowRowSelect="True" UseClientSelectColumnOnly="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="4" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="ups_txn_id, pty_id, pln_typ_id, ptyfidssn"
                            DataSourceID="sdsUPSBatch" ClientDataKeyNames="ups_txn_id, ptyfidssn, pty_id, pln_typ_id"
                            CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="" />
                            <CommandItemTemplate>
                                <table id="tblUPSBatches" runat="server" width="100%">
                                    <tr>
                                        <td align="left" style="white-space: nowrap; width: 85%;">
                                            <asp:Label ID="lblUPSTXNS" runat="server" Text="UPS Txns" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 6%;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 6%;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 2%; white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn UniqueName="Sel?" HeaderText="Sel?">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridTemplateColumn DataField="add_change" FilterControlAltText="Filter add_change column"
                                    HeaderText="Add/Change" SortExpression="add_change" UniqueName="add_change" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblAdd_change" runat="server" SkinID="NoBold" Text='<%# Eval("add_change")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="plnid" FilterControlAltText="Filter plnid column"
                                    HeaderText="Group" SortExpression="plnid" UniqueName="plnid" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblplnid" runat="server" SkinID="NoBold" Text='<%# Eval("plnid")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Location" FilterControlAltText="Filter LOCATION column"
                                    SortExpression="LOCATION" UniqueName="LOCATION" AllowFiltering="false" AllowSorting="false">
                                    <ItemTemplate>
                                        <asp:Label ID="lblLocation" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="cardid" FilterControlAltText="Filter cardid column"
                                    HeaderText="SSN" SortExpression="cardid" UniqueName="cardid" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblCARDID" runat="server" SkinID="NoBold" Text='<%# Eval("cardid")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="member_id" FilterControlAltText="Filter member_id column"
                                    HeaderText="Member ID" SortExpression="member_id" UniqueName="member_id" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblMemberId" runat="server" SkinID="NoBold" Text='<%# Eval("member_id")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="lastname" FilterControlAltText="Filter lastname column"
                                    HeaderText="Last name" SortExpression="lastname" UniqueName="lastname" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                    <ItemTemplate>
                                        <asp:Label ID="lbllastName" runat="server" SkinID="NoBold" Text='<%# Eval("lastname")%>'></asp:Label> 
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MNAME" FilterControlAltText="Filter MNAME column"
                                    HeaderText="MI" SortExpression="MNAME" UniqueName="MNAME" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="30%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblMNAME" runat="server" SkinID="NoBold" Text='<%# Eval("MNAME")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="50px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="FName" FilterControlAltText="Filter FName column"
                                    HeaderText="First name" SortExpression="FName" UniqueName="FName" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblFNAME" runat="server" SkinID="NoBold" Text='<%# Eval("FName")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="sex" FilterControlAltText="Filter sex column"
                                    HeaderText="Sex" SortExpression="sex" UniqueName="sex" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbGender" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("sex").CurrentFilterValue %>'
                                            Width="95%" OnClientSelectedIndexChanged="rcbGender_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                <telerik:RadComboBoxItem runat="server" Value="M" Text="Male" />
                                                <telerik:RadComboBoxItem runat="server" Value="F" Text="Female" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbGender" runat="server">
                                            <script type="text/javascript">
                                                function rcbGender_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("sex", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("sex", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSEX" runat="server" Text='<%# If(Eval("sex") Is DBNull.Value,"",IIF(Eval("sex")="M","Male","Female")) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DOB" FilterControlAltText="Filter DOB column"
                                    HeaderText="Birth date" SortExpression="DOB" UniqueName="DOB" DataType="System.DateTime"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblDOB" runat="server" SkinID="NoBold" Text='<%# Eval("DOB", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="REL" FilterControlAltText="Filter REL column"
                                    FilterControlWidth="80%" HeaderText="Relation" SortExpression="REL" UniqueName="REL"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbREL" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("REL").CurrentFilterValue %>'
                                            Width="95%" OnClientSelectedIndexChanged="TitleIndexChanged_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                <telerik:RadComboBoxItem runat="server" Value="1" Text="Employee" />
                                                <telerik:RadComboBoxItem runat="server" Value="2" Text="Spouse" />
                                                <telerik:RadComboBoxItem runat="server" Value="3" Text="Child" />
                                                <telerik:RadComboBoxItem runat="server" Value="4" Text="Full-time Student" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbUPSBatch" runat="server">
                                            <script type="text/javascript">
                                                function TitleIndexChanged_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("REL", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("REL", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblREL" runat="server" Text='<%# IIF(Eval("REL") ="1","Employee", IIF(Eval("REL")= "2","Spouse", IIF(Eval("REL")= "3", "Child", "Full-time Student"))) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="effdt" FilterControlAltText="Filter effdt column"
                                    HeaderText="Effective date" SortExpression="effdt" UniqueName="effdt" CurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.DateTime">
                                    <ItemTemplate>
                                        <asp:Label ID="lblEffectiveDate" runat="server" SkinID="NoBold" Text='<%# Eval("effdt", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="trmdt" FilterControlAltText="Filter trmdt column"
                                    HeaderText="Term date" SortExpression="trmdt" UniqueName="trmdt" DataType="System.DateTime"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblTrmdt" runat="server" SkinID="NoBold" Text='<%# Eval("trmdt", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="cobra" FilterControlAltText="Filter cobra column"
                                    HeaderText="Cobra ?" SortExpression="cobra" UniqueName="cobra" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="30%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblCOBRA" runat="server" SkinID="NoBold" Text='<%# Eval("cobra")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="address" FilterControlAltText="Filter address column"
                                    HeaderText="Address" SortExpression="address" UniqueName="address" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblADDRESS" runat="server" SkinID="NoBold" Text='<%# Eval("address")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="city" FilterControlAltText="Filter city column"
                                    HeaderText="City" SortExpression="city" UniqueName="city" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblCITY" runat="server" SkinID="NoBold" Text='<%# Eval("city")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="state" FilterControlAltText="Filter state column"
                                    HeaderText="State" SortExpression="state" UniqueName="state" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblstate" runat="server" SkinID="NoBold" Text='<%# Eval("state")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="zip" FilterControlAltText="Filter zip column"
                                    HeaderText="Zip" SortExpression="zip" UniqueName="zip" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblZIP" runat="server" SkinID="NoBold" Text='<%# Eval("zip")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="90px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="zip4" FilterControlAltText="Filter zip4 column"
                                    HeaderText="Zip4" SortExpression="zip4" UniqueName="zip4" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="50%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblZiP4" runat="server" SkinID="NoBold" Text='<%# Eval("zip4")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="70px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="RX Location" FilterControlAltText="Filter RXLOCATION column"
                                    SortExpression="RXLOCATION" UniqueName="RXLOCATION" AllowFiltering="false" AllowSorting="false">
                                    <ItemTemplate>
                                        <asp:Label ID="lblRXLocation" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="" FilterControlAltText="Filter repLocID column"
                                    SortExpression="repLocID" UniqueName="repLocID" AllowFiltering="false" AllowSorting="false"
                                    Visible="false">
                                    <ItemTemplate>
                                        <asp:Label ID="lblRepLocid" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ptyfidssn" HeaderText="ptyfidssn" FilterControlAltText="Filter ptyfidssn column"
                                    SortExpression="ptyfidssn" UniqueName="ptyfidssn" Visible="false">
                                    <ItemTemplate>
                                        <asp:Label ID="lblptyfidssn" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsUPSBatch" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
            ut.ups_txn_id
            , ut.pty_id         pty_id
            , ut.pln_typ_id     pln_typ_id
            , DECODE(ut.add_change, 'A', 'Add', 'C', 'Change') add_change
            , ut.plnid 
            , ut.cardid 
            , p.member_id
            , NVL(ut.lname, ltrim(rtrim(p.name))) lastname
            , NVL(ut.mname, substr(ltrim(rtrim(p.middle_initial)),1,1)) MNAME
            , NVL(ut.fname, ltrim(rtrim(p.first_name))) FName
            , NVL(ut.sex, p.gender) sex
            , NVL(ut.dob, p.birth_date) DOB 
            , NVL(
                        ut.rel 
                        , CASE 
                                    WHEN ut.pty_id = DECODE(pty_pkg.pty_is_employee(ut.pty_id), 'TRUE', ut.pty_id, pty_pkg.get_principal_pty_id(ut.pty_id)) THEN 
                                                '1'
                                    ELSE
                                                (SELECT 
                                                            DECODE (
                                                                        rel_code
                                                                        , 'CHILD', '3'
                                                                        , 'SPOUSE', '2'
                                                                        , 'GRANDCHILD', '3'
                                                                        , 'EX-SPOUSE', '2'
                                                                        , 'STEP-CHILD', '3'
                                                                        , 'FOST-CHILD', '3'
                                                                        , 'DSBL-CHILD', '3'
                                                                        , 'LGL-GCHILD', '3'
                                                                        , 'CMNLAW-SP', '2'
                                                                        , 'ADPT-CHILD', '3'
                                                                        , 'LEGALDEP', '3'
                                                                        , 'UNKNOWN', ' '
                                                                        ,' '
                                                            )   REL
                                                FROM
                                                            party_relationships     pr
                                                            JOIN relationship_types         rt         ON (rt.rel_typ_id = pr.rel_typ_id)
                                                WHERE  
                                                            pr.principal_pty_id   = pty_pkg.get_principal_pty_id(ut.pty_id)
                                                            AND pr.related_pty_id = ut.pty_id)
                        END 
            ) REL
            , ut.effdt  effdt
            , ut.trmdt  trmdt
            , ut.cobra  cobra
            , NVL(ut.address, substr(rtrim(nvl(ltrim(rtrim(addr.address_1)),' ')|| nvl(ltrim(rtrim(addr.address_2)),' ')|| nvl(ltrim(rtrim(addr.address_3)),' ')   ),1,35)) address
            , NVL(ut.city, substr(ltrim(rtrim(addr.city)),1,20))      city
            , NVL(ut.st, addr.state)                                               state
            , NVL(ut.zip, substr(ltrim(addr.zip), 1, 5))                zip
            , NVL(ut.zip4, ltrim(substr(ltrim(rtrim(translate(addr.zip,'-',' '))),6,length(addr.zip))))            zip4
            , (SELECT rl.rep_loc_code FROM reporting_locations rl WHERE rep_loc_id = card_pkg.get_rx_location_code(ut.rep_loc_id)) rx_rep_loc_code
            , clm_pkg.get_pty_fid_ssn(ut.pty_id)    ptyfidssn
FROM
            ups_txns                                 ut
            JOIN parties                p          ON (p.pty_id = ut.pty_id)
            LEFT JOIN ( 
            addresses                    addr     
            JOIN address_types    atyp     ON (atyp.add_type_id = addr.add_type_id AND atyp.add_type_code = 'STREET' AND addr.active_flag = 'Y' AND addr.termination_date IS NULL) 
            ) ON (addr.pty_id = DECODE(pty_pkg.pty_is_employee(ut.pty_id), 'TRUE', ut.pty_id, pty_pkg.get_principal_pty_id(ut.pty_id)))        
WHERE
            crd_bat_id IS NULL
ORDER BY
            ut.effdt
"></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td align="right">
                    <telerik:RadButton ID="rbCreateUPSBatch" runat="server" Text="Create UPS File" Width="100px"
                        OnClientClicking="rbCreateUPSBatch_OnClientClicking" TabIndex="5">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hffilename" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwAlertMessage" runat="server" Modal="true" Title="Alert Message"
                        KeepInScreenBounds="true" Behaviors="Move, Close" Width="600px" AutoSize="true"
                        OnClientShow="rwAlertMessage_OnClientShow">
                        <ContentTemplate>
                            <table>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgAlertGrid" runat="server" AutoGenerateColumns="false" Width="570px">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgAlertGrid_OnGridCreated" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView>
                                                <Columns>
                                                    <telerik:GridBoundColumn HeaderText="Alert Message" DataField="Alert">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="550px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="550px" />
                                                    </telerik:GridBoundColumn>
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
        <table>
            <tr>
                <td>
                    <asp:Button ID="btnClick" runat="server" Style="display: none;" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
