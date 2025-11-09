<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ManageSoftcareCarriers.aspx.vb"
    Inherits="PM_ManageSoftcareCarriers" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPMCarriers" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPMCarriers" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbPMCarriers" runat="server">
            <script language="javascript" type="text/javascript">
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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                var browserWinHeight;
                function pageLoad() {
                    rgPMCarriers_OnGridCreated($find("<%= rgPMCarriers.ClientID %>"), '');
                }

                function rgPMCarriers_OnGridCreated(sender, args) {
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


                    var scrollArea = $find("<%= rgPMCarriers.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight - 230;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPMCarriers.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                    }
                    if (sender != undefined) {

                        var frozenScroll = $get(sender.get_id() + "_Frozen");
                        var allColumns = sender.get_masterTableView().get_columns();
                        var scrollLeftOffset = 0;
                        var allColumnsWidth = new Array;

                        for (var i = 0; i < allColumns.length; i++) {
                            allColumnsWidth[i] = allColumns[i].get_element().offsetWidth;
                        }

                        $get(sender.get_id() + "_GridData").onscroll = function (e) {
                            for (var i = 0; i < allColumns.length; i++) {
                                if (!allColumns[i].get_visible()) {
                                    scrollLeftOffset += allColumnsWidth[i];
                                }
                            }
                            var thisScrollLeft = this.scrollLeft;
                            this.scrollLeft = 0;
                            if (thisScrollLeft > 0) {
                                if ($find("rgPMCarriers").GridDataDiv.clientWidth > 1000) {
                                    frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 200;
                                }
                                else {
                                    frozenScroll.scrollLeft = thisScrollLeft + scrollLeftOffset + 330;
                                }
                            }
                            scrollLeftOffset = 0;
                        }
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgPMCarriers_OnGridCreated($find("<%= rgPMCarriers.ClientID %>"), '');
                }

                function rgPMCarriers_OnCommand(sender, args) { 
                    if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                    else if (args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("VgPMCarriers")) {
                            args.set_cancel(true);
                        } 
                        if ($find("<%=rgPMCarriers.ClientID %>").get_masterTableView().get_insertItem() != null) { 

                            var l_child = $find("<%= rgPMCarriers.ClientID %>").get_masterTableView().get_insertItem().cells[0].firstChild;
                            if (l_child != undefined) {
                                var rcbSubmitType = l_child.id.replace("PerformInsertButton", "rcbSubmitType");
                                var IDPayer = l_child.id.replace("PerformInsertButton", "rntbIDPayer");
                                var PayerIdent = l_child.id.replace("PerformInsertButton", "rtbPrimaryIdentifier");
                                var State = l_child.id.replace("PerformInsertButton", "rcbAddrState");
                                var Address1 = l_child.id.replace("PerformInsertButton", "rtbAddress_1");
                                var City = l_child.id.replace("PerformInsertButton", "rtbCity");
                                var Zip = l_child.id.replace("PerformInsertButton", "rtbZip");
                                var Send_PWK_Flag = l_child.id.replace("PerformInsertButton", "cbSendPWKFlag");
                                var Fax_Attention = l_child.id.replace("PerformInsertButton", "rtbPWKFaxAttention");
                                var Fax_Number = l_child.id.replace("PerformInsertButton", "rtbPWKFaxNumber");
                                
                                if ($find(rcbSubmitType).get_text() == "EDI") {
                                    if ($find(IDPayer).get_value() == "" || $find(PayerIdent).get_value() == "") {
                                        alert("Please enter ID Payer and Payer ID");
                                        args.set_cancel(true);
                                        return false;
                                    }
                                }
                                else if ($find(rcbSubmitType).get_text() == "PAPER") {
                                    if ($find(State).get_value() == "" || $find(Address1).get_value() == "" || $find(City).get_value() == "" || $find(Zip).get_value() == "") {
                                        alert("Please enter Address 1, State, City and Zip");
                                        args.set_cancel(true);
                                        return false;
                                    }
                                }
                                else {
                                    alert("Please select a SubmitType");
                                    args.set_cancel(true);
                                }
                                if (document.getElementById(Send_PWK_Flag).checked == true) {
                                    if($find(Fax_Attention).get_value() == "" || $find(Fax_Number).get_value() == "") {
                                        alert("Please enter PWK Fax Attention and PWK Fax Number ");
                                        args.set_cancel(true);
                                        return false;
                                    }
                                }
                            }
                        }
                        if (args.get_commandName() == "Update") {
                            if ($find("<%=rgPMCarriers.ClientID %>").get_masterTableView().get_editItems() != null) {
                                var l_child = $find("<%= rgPMCarriers.ClientID %>").get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild;
                                var Send_PWK_Flag = l_child.id.replace("UpdateButton", "cbSendPWKFlag");
                                var Fax_Attention = l_child.id.replace("UpdateButton", "rtbPWKFaxAttention");
                                var Fax_Number = l_child.id.replace("UpdateButton", "rtbPWKFaxNumber");
                                if (document.getElementById(Send_PWK_Flag).checked == true) {
                                    if ($find(Fax_Attention).get_value() == "" || $find(Fax_Number).get_value() == "") {
                                        alert("Please enter PWK Fax Attention and PWK Fax Number ");
                                        args.set_cancel(true);
                                        return false;
                                    }
                                }
                            }
                        }
                    }
                }
                function imgCopy_OnClientClick(sender) {
                    document.getElementById("<%= hfImage.ClientID %>").value = "Yes";
                    document.getElementById("<%= hfVivaPayDesc.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblVivaPayeDesc")).innerHTML;
                    document.getElementById("<%= hfPayShortName.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITPayerShortName")).innerHTML;
                    document.getElementById("<%= hfPayerType.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITPayerType")).innerHTML;
                    document.getElementById("<%= hfState.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITState")).innerHTML;
                    document.getElementById("<%= hfCPID.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITCPID")).innerHTML;
                    document.getElementById("<%= hfSubmitType.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITSubmitType")).innerHTML;

                    document.getElementById("<%= hfPriIden.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITPriIden")).innerHTML;
                    document.getElementById("<%= hfIDPayer.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITIDPayer")).innerHTML;

                    document.getElementById("<%= hfPayerName.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITPayerName")).innerHTML;

                    document.getElementById("<%= hfBCBSFlag.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "cbBCBSFlag")).checked;
                    document.getElementById("<%= hfBillableFlag.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "cbBillableFlag")).checked;                  

                    document.getElementById("<%= hfBenPhone.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblBenefitPhn")).innerHTML;
                    document.getElementById("<%= hfStatPhone.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblStatusPhn")).innerHTML;
                    document.getElementById("<%= hfPreAuthPhone.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblPreAuthPhn")).innerHTML;

                    document.getElementById("<%= hfMedRecFax.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblMedRecFax")).innerHTML;
                    document.getElementById("<%= hfPreAuthFax.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblPreAuthFax")).innerHTML;

                    document.getElementById("<%= hfAddress1.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITAddress_1")).innerHTML;
                    document.getElementById("<%= hfAddress2.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITAddress_2")).innerHTML;
                    document.getElementById("<%= hfCity.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITCity")).innerHTML;
                    document.getElementById("<%= hfAddrState.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblAddrState")).innerHTML;
                    document.getElementById("<%= hfZip.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITZip")).innerHTML;
                    document.getElementById("<%= hfEligPayerID.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblEligPayerID")).innerHTML;
                    document.getElementById("<%= hfInjuryDateBox.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblITInjuryDateBox")).innerHTML;
                    
                    document.getElementById("<%= hfSendPWKFlag.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "cbSendPWKFlag")).checked;
                    document.getElementById("<%= hfPWKFaxAttention.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblPWKFaxAttention")).innerHTML;
                    document.getElementById("<%= hfPWKFaxNumber.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblPWKFaxNumber")).innerHTML;

                    document.getElementById("<%= hfCovidOnly.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "cbCovidOnly")).checked;
                    document.getElementById("<%= hfInsCategory.ClientID %>").value = document.getElementById(sender.id.replace("imgCopy", "lblInsCategory")).innerHTML;
                    var rgSoftCarriers = $find("<%= rgPMCarriers.ClientID %>");
                    rgSoftCarriers.get_masterTableView().fireCommand("InitInsert", "");
                    return false;


                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
                }

                function rcbFPayerType_OnClientKeyPressing(sender, args) {

                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }

                }

                function rgPMCarriers_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbGetSoftcareCarriers.click();
                    }
                }
   
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpPMCarriers" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPMCarriers" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPMCarriers">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPMCarriers" LoadingPanelID="ralpPMCarriers" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblPMCarriers" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table width="100%">
                        <telerik:RadButton ID="rbGetSoftcareCarriers" runat="server" Text="Get Softcare Carriers (F8)">
                        </telerik:RadButton>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPMCarriers" runat="server" AllowAutomaticUpdates="true" HeaderStyle-Font-Bold="true"
                        AllowPaging="true" AllowAutomaticInserts="true" AllowAutomaticDeletes="true"
                        AllowSorting="true" PagerStyle-AlwaysVisible="true" DataSourceID="edsPMCarriers"
                        PagerStyle-Visible="true" Width="100%" AllowFilteringByColumn="false" PageSize="15"
                        OnKeyDown="rgPMCarriers_OnKeyDown(event);">
                        <ValidationSettings ValidationGroup="VgPMCarriers"/>
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgPMCarriers_OnGridCreated" OnCommand="rgPMCarriers_OnCommand"/>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" EditMode="InPlace" CommandItemDisplay="Top"
                            InsertItemPageIndexAction="ShowItemOnCurrentPage" DataKeyNames="PM_INS_CAR_ID,CLAIM_SUBMIT_TYPE"
                            AllowMultiColumnSorting="true" DataSourceID="edsPMCarriers">
                            <CommandItemSettings AddNewRecordText="Add Softcare Carriers" />
                            <CommandItemTemplate>
                                <table id="tblSoftItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Softcare Carriers" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkSoftCmdItmTxt" CommandName="InitInsert" runat="server" Text="Add Softcare Carriers"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkSoftClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkSoftShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter PMCarrEditCmdClmn column"
                                    UniqueName="PMCarrEditCmdClmn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" AllowFiltering="false"
                                    AllowSorting="false" UniqueName="Copy">
                                    <ItemTemplate>
                                        <asp:ImageButton ID="imgCopy" runat="server" Height="20px" CommandName="ERA" Width="20px"
                                            ImageUrl="~/Picture/copy.png" OnClientClick="return imgCopy_OnClientClick(this);"
                                            ToolTip="Duplicate" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="VIVATURE_PAYER_DESC" FilterControlAltText="Filter VIVATURE_PAYER_DESC column"
                                    HeaderText="Vivature Payer Description" SortExpression="VIVATURE_PAYER_DESC"
                                    FilterControlWidth="250px" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith"
                                    UniqueName="VIVATURE_PAYER_DESC">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbITVivaPayeDesc" runat="server" MaxLength="125" Text='<%# Bind("VIVATURE_PAYER_DESC") %>'
                                            Width="330px" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfITVivaPayeDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvITVivaPayeDesc" runat="server" ControlToValidate="rtbITVivaPayeDesc"
                                            Display="Dynamic" ErrorMessage="Please enter Vivature Payer Description" ForeColor="Red"
                                            ValidationGroup="VgPMCarriers"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbVivaPayeDesc" runat="server" MaxLength="125" Text='<%# Bind("VIVATURE_PAYER_DESC") %>'
                                            Width="330px" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfVivaPayeDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvVivaPayeDesc" runat="server" ControlToValidate="rtbVivaPayeDesc"
                                            Display="Dynamic" ErrorMessage="Please enter Vivature Payer Description" ForeColor="Red"
                                            ValidationGroup="VgPMCarriers"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblVivaPayeDesc" runat="server" Text='<%# Eval("VIVATURE_PAYER_DESC") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="350px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADDRESS_1" FilterControlAltText="Filter ADDRESS_1 column"
                                    HeaderText="Address 1" UniqueName="ADDRESS_1" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="false" FilterControlWidth="250px" SortExpression="ADDRESS_1">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAddress_1" runat="server" MaxLength="60" Text='<%# Bind("ADDRESS_1") %>'
                                            Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITAddress_1" runat="server" Text='<%# Eval("ADDRESS_1") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="320px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="320px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADDRESS_2" FilterControlAltText="Filter ADDRESS_2 column"
                                    HeaderText="Address 2" UniqueName="ADDRESS_2" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="false" FilterControlWidth="160px" SortExpression="ADDRESS_2">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAddress_2" runat="server" MaxLength="60" Text='<%# Bind("ADDRESS_2") %>'
                                            Width="200px" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITAddress_2" runat="server" Text='<%# Eval("ADDRESS_2") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="220px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="220px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                                    HeaderText="City" UniqueName="CITY" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false"
                                    FilterControlWidth="160px" SortExpression="CITY">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCity" runat="server" MaxLength="30" Text='<%# Bind("CITY") %>'
                                            Width="160px" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITCity" runat="server" Text='<%# Eval("CITY") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADDR_STATE" FilterControlAltText="Filter ADDR_STATE column"
                                    HeaderText="State" SortExpression="ADDR_STATE" UniqueName="ADDR_STATE" FilterControlWidth="60px"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbAddrState" runat="server" DataTextField="STATE_CODE"
                                            SelectedValue='<%# Bind("ADDR_STATE") %>' AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true"
                                            MarkFirstMatch="true" DataValueField="STATE_CODE" DataSourceID="sdsPayrollStates"
                                            Filter="StartsWith" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing" MaxLength="2"
                                            DropDownWidth="80px" Width="90%" TabIndex="5">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="Select" Value="" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAddrState" runat="server" Text='<%# Eval("ADDR_STATE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                                    HeaderText="Zip" UniqueName="ZIP" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false"
                                    FilterControlWidth="80px" SortExpression="ZIP">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbZip" runat="server" MaxLength="10" Text='<%# Bind("ZIP") %>'
                                            Width="90px" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITZip" runat="server" Text='<%# Eval("ZIP") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ID_PAYER" FilterControlAltText="Filter ID_PAYER column"
                                    SortExpression="ID_PAYER" HeaderText="ID Payer" UniqueName="ID_PAYER" CurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="false" FilterControlWidth="60px">
                                    <InsertItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbIDPayer" runat="server" MaxLength="10" TabIndex="7"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-GroupSeparator="" MinValue="0"
                                            NumberFormat-DecimalDigits="0" Width="80%" Text='<%# Bind("ID_PAYER") %>' Style="text-align: right">
                                        </telerik:RadNumericTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbETIDPayer" runat="server" MaxLength="10" TabIndex="7"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-GroupSeparator="" MinValue="0"
                                            NumberFormat-DecimalDigits="0" Width="80%" Text='<%# Bind("ID_PAYER") %>' Style="text-align: right">
                                        </telerik:RadNumericTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITIDPayer" runat="server" Text='<%# Eval("ID_PAYER") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CLAIM_SUBMIT_TYPE" FilterControlAltText="Filter CLAIM_SUBMIT_TYPE column"
                                    HeaderText="Submit Type" SortExpression="CLAIM_SUBMIT_TYPE" UniqueName="CLAIM_SUBMIT_TYPE"
                                    AutoPostBackOnFilter="false">
                                   <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbFSubmitType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CLAIM_SUBMIT_TYPE").CurrentFilterValue %>'
                                            Width="80px" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                            OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" />
                                                <telerik:RadComboBoxItem Value="EDI" Text="EDI" />
                                                <telerik:RadComboBoxItem Value="PAPER" Text="PAPER" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbSubmitType" runat="server" DataTextField="CLAIM_SUBMIT_TYPE"
                                            EmptyMessage="Select" DataValueField="CLAIM_SUBMIT_TYPE" Width="80px" TabIndex="8"
                                            HighlightTemplatedItems="true" MarkFirstMatch="true" SelectedValue='<%# Bind("CLAIM_SUBMIT_TYPE") %>'
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Value="EDI" Text="EDI" />
                                                <telerik:RadComboBoxItem Value="PAPER" Text="PAPER" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfVSubmitType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvSubmitType" runat="server" ControlToValidate="rcbSubmitType"
                                            Display="Dynamic" ErrorMessage="Please select a</br> Submit Type" ForeColor="Red"
                                            ValidationGroup="VgPMCarriers"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbETSubmitType" runat="server" DataTextField="CLAIM_SUBMIT_TYPE"
                                            EmptyMessage="Select" DataValueField="CLAIM_SUBMIT_TYPE" Width="80px"  
                                            HighlightTemplatedItems="true" MarkFirstMatch="true" SelectedValue='<%# Bind("CLAIM_SUBMIT_TYPE") %>'
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Value="EDI" Text="EDI" />
                                                <telerik:RadComboBoxItem Value="PAPER" Text="PAPER" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfVETSubmitType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvETSubmitType" runat="server" ControlToValidate="rcbETSubmitType"
                                            Display="Dynamic" ErrorMessage="</br>Please select a</br> Submit Type" ForeColor="Red"
                                            ValidationGroup="VgPMCarriers"></asp:RequiredFieldValidator>
                                        <asp:Label ID="lblITSubmitType" runat="server" Text='<%# Eval("CLAIM_SUBMIT_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITSubmitType" runat="server" Text='<%# Eval("CLAIM_SUBMIT_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BILLABLE_FLAG" FilterControlAltText="Filter BILLABLE_FLAG column"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" HeaderText="Billable?"
                                    SortExpression="BILLABLE_FLAG" UniqueName="BILLABLE_FLAG" FilterControlWidth="40px">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbBillableFlag" runat="server" Checked='<%# IIF(Eval("BILLABLE_FLAG")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbBillableFlag" runat="server" TabIndex="9" Checked="true" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbBillableFlag" runat="server" Checked='<%# IIF(Eval("BILLABLE_FLAG")="Y","TRUE","FALSE") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbBillFlag" runat="server" MaxLength="10" Filter="StartsWith"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing"
                                            SelectedValue='<%# Trycast(Container,GridItem).OwnerTableView.GetColumn("BILLABLE_FLAG").CurrentFilterValue %>'
                                            Width="90px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="YES" Value="Y" />
                                                <telerik:RadComboBoxItem Text="NO" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EMCID" FilterControlAltText="Filter EMCID column"
                                    HeaderText="Payer ID" UniqueName="EMCID" CurrentFilterFunction="StartsWith" SortExpression="EMCID"
                                    AutoPostBackOnFilter="false" FilterControlWidth="60px">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbPrimaryIdentifier" runat="server" MaxLength="20" Text='<%# Bind("EMCID") %>'
                                            Width="80%" TabIndex="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEtPrimaryIdentifier" runat="server" MaxLength="20" Text='<%# Bind("EMCID") %>'
                                            Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITPriIden" runat="server" Text='<%# Eval("EMCID") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ELIG_PAYER_ID" FilterControlAltText="Filter ELIG_PAYER_ID column"
                                    HeaderText="Elig Payer ID" UniqueName="ELIG_PAYER_ID" CurrentFilterFunction="StartsWith"
                                    SortExpression="ELIG_PAYER_ID" AutoPostBackOnFilter="false" FilterControlWidth="60px">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbEligPayerID" runat="server" MaxLength="10" Text='<%# Bind("ELIG_PAYER_ID") %>'
                                            Width="90%" TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbETEligPayerID" runat="server" MaxLength="10" Text='<%# Bind("ELIG_PAYER_ID") %>'
                                            Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEligPayerID" runat="server" Text='<%# Eval("ELIG_PAYER_ID") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYER_SHORT_NAME" FilterControlAltText="Filter PAYER_SHORT_NAME column"
                                    HeaderText="Payer Short Name" SortExpression="PAYER_SHORT_NAME" UniqueName="PAYER_SHORT_NAME"
                                    FilterControlWidth="130px" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbPayShortName" runat="server" MaxLength="45" Text='<%# Bind("PAYER_SHORT_NAME") %>'
                                            Width="80%" TabIndex="12" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfVPayShortName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPayShortName" runat="server" ControlToValidate="rtbPayShortName"
                                            Display="Dynamic" ErrorMessage="Please enter Payer Short <br/> Name" ForeColor="Red"
                                            ValidationGroup="VgPMCarriers"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblPayerShortName" runat="server" Text='<%# Bind("PAYER_SHORT_NAME") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITPayerShortName" runat="server" Text='<%# Eval("PAYER_SHORT_NAME") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="175px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="175px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYER_TYPE" FilterControlAltText="Filter PAYER_TYPE column"
                                    HeaderText="Payer Type" SortExpression="PAYER_TYPE" UniqueName="PAYER_TYPE" AutoPostBackOnFilter="false">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbFPayerType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PAYER_TYPE").CurrentFilterValue %>'
                                            Width="120px" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                            OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" />
                                                <telerik:RadComboBoxItem Value="Automobile Med" Text="Automobile Med" />
                                                <telerik:RadComboBoxItem Value="BC BS" Text="BC BS" />
                                                <telerik:RadComboBoxItem Value="Champus" Text="Champus" />
                                                <telerik:RadComboBoxItem Value="Comm Ins" Text="Comm Ins" />
                                                <telerik:RadComboBoxItem Value="HMO" Text="HMO" />
                                                <telerik:RadComboBoxItem Value="Medcaid" Text="Medcaid" />
                                                <telerik:RadComboBoxItem Value="Medicare A" Text="Medicare A" />
                                                <telerik:RadComboBoxItem Value="Medicare B" Text="Medicare B" />
                                                <telerik:RadComboBoxItem Value="Oth Fed Prog" Text="Oth Fed Prog" />
                                                <telerik:RadComboBoxItem Value="Wkr Cmp Hlth Clm" Text="Wkr Cmp Hlth Clm" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbPayerType" runat="server" DataTextField="PAYER_TYPE"
                                            EmptyMessage="Select" DataValueField="PAYER_TYPE" Width="130px" TabIndex="13"
                                            HighlightTemplatedItems="true" MarkFirstMatch="true" SelectedValue='<%# Bind("PAYER_TYPE") %>'
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Value="Automobile Med" Text="Automobile Med" />
                                                <telerik:RadComboBoxItem Value="BC BS" Text="BC BS" />
                                                <telerik:RadComboBoxItem Value="Champus" Text="Champus" />
                                                <telerik:RadComboBoxItem Value="Comm Ins" Text="Comm Ins" />
                                                <telerik:RadComboBoxItem Value="HMO" Text="HMO" />
                                                <telerik:RadComboBoxItem Value="Medcaid" Text="Medcaid" />
                                                <telerik:RadComboBoxItem Value="Medicare A" Text="Medicare A" />
                                                <telerik:RadComboBoxItem Value="Medicare B" Text="Medicare B" />
                                                <telerik:RadComboBoxItem Value="Oth Fed Prog" Text="Oth Fed Prog" />
                                                <telerik:RadComboBoxItem Value="Wkr Cmp Hlth Clm" Text="Wkr Cmp Hlth Clm" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfVPayerType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPayerType" runat="server" ControlToValidate="rcbPayerType"
                                            Display="Dynamic" ErrorMessage="Please select Payer Type" ForeColor="Red" ValidationGroup="VgPMCarriers"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblPayerType" runat="server" Text='<%# Bind("PAYER_TYPE") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITPayerType" runat="server" Text='<%# Eval("PAYER_TYPE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BCBS_MAPPING_FLAG" FilterControlAltText="Filter BCBS_MAPPING_FLAG column"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" HeaderText="BCBS Mapping?"
                                    SortExpression="BCBS_MAPPING_FLAG" UniqueName="BCBS_MAPPING_FLAG" FilterControlWidth="40px">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbBCBSFlag" runat="server" Enabled="true" Checked='<%# IIF(Eval("BCBS_MAPPING_FLAG")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbBCBSFlag" runat="server" TabIndex="14"/>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbBCBSFlag" runat="server" Checked='<%# IIF(Eval("BCBS_MAPPING_FLAG")="Y","TRUE","FALSE") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInvoiceType" runat="server" MaxLength="10" Filter="StartsWith"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing"
                                            SelectedValue='<%# Trycast(Container,GridItem).OwnerTableView.GetColumn("BCBS_MAPPING_FLAG").CurrentFilterValue %>'
                                            Width="90px">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ENROLLMENT_TYPE" FilterControlAltText="Filter ENROLLMENT_TYPE column"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" HeaderText="Claim Enrollment Required?"
                                    SortExpression="ENROLLMENT_TYPE" UniqueName="ENROLLMENT_TYPE" FilterControlWidth="40px"
                                    AllowSorting="false">
                                    <ItemTemplate>
                                        <asp:Label ID="lblEnrollType" runat="server" Text='<%# Eval("ENROLLMENT_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbEnrollType" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing"
                                            SelectedValue='<%# Trycast(Container,GridItem).OwnerTableView.GetColumn("ENROLLMENT_TYPE").CurrentFilterValue %>'
                                            Width="100px">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Required" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="Not Required" Value="N" />
                                                <telerik:RadComboBoxItem runat="server" Text="Unknown" Value="('U',' ' )" />
                                                <telerik:RadComboBoxItem runat="server" Text="None" Value="NONE" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                                    HeaderText="Payer State" SortExpression="STATE" UniqueName="STATE" FilterControlWidth="60px"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblITState" runat="server" Text='<%# Bind("STATE") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITState" runat="server" Text='<%# Eval("STATE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CPID" FilterControlAltText="Filter CPID column"
                                    HeaderText="CPID" SortExpression="CPID" UniqueName="CPID" FilterControlWidth="60px"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo">
                                    <InsertItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbCPID" runat="server" MaxLength="10" TabIndex="15"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-GroupSeparator="" Type="Number"
                                            MinValue="0" NumberFormat-DecimalDigits="0" Width="80px" Text='<%# Bind("CPID") %>'
                                            Style="text-align: right">
                                        </telerik:RadNumericTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblCPID" runat="server" Text='<%# Bind("CPID") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITCPID" runat="server" Text='<%# Eval("CPID") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYER_NAME" FilterControlAltText="Filter PAYER_NAME column"
                                    HeaderText="Payer Name" UniqueName="PAYER_NAME" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="false" FilterControlWidth="270px" SortExpression="PAYER_NAME">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbPayerName" runat="server" MaxLength="20" Text='<%# Bind("PAYER_NAME") %>'
                                            Width="320px" TabIndex="16" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfPayerName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPayerName" runat="server" ControlToValidate="rtbPayerName"
                                            Display="Dynamic" ErrorMessage="Please enter Payer Name" ForeColor="Red" ValidationGroup="VgPMCarriers"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblPayerName" runat="server" Text='<%# Bind("PAYER_NAME") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblITPayerName" runat="server" Text='<%# Eval("PAYER_NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="350px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BENEFIT_PHONE" FilterControlAltText="Filter BENEFIT_PHONE column"
                                    SortExpression="BENEFIT_PHONE" HeaderText="Benefit Phone" UniqueName="BENEFIT_PHONE"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false" FilterControlWidth="100px">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbInsBenefitPhn" runat="server" MaxLength="12" Text='<%# Bind("BENEFIT_PHONE") %>'
                                            Width="120px" TabIndex="17" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEdBenefitPhn" runat="server" MaxLength="12" Text='<%# Bind("BENEFIT_PHONE") %>'
                                            Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBenefitPhn" runat="server" Text='<%# Eval("BENEFIT_PHONE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="STATUS_PHONE" FilterControlAltText="Filter STATUS_PHONE column"
                                    SortExpression="STATUS_PHONE" HeaderText="Status Phone" UniqueName="STATUS_PHONE"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false" FilterControlWidth="100px">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbInsStatusPhn" runat="server" MaxLength="12" Text='<%# Bind("STATUS_PHONE") %>'
                                            Width="120px" TabIndex="18" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEdStatusPhn" runat="server" MaxLength="12" Text='<%# Bind("STATUS_PHONE") %>'
                                            Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblStatusPhn" runat="server" Text='<%# Eval("STATUS_PHONE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PRE_AUTH_PHONE" FilterControlAltText="Filter PRE_AUTH_PHONE column"
                                    SortExpression="PRE_AUTH_PHONE" HeaderText="Pre-Auth Phone" UniqueName="PRE_AUTH_PHONE"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false" FilterControlWidth="100px">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbInsPreAuthPhn" runat="server" MaxLength="12" Text='<%# Bind("PRE_AUTH_PHONE") %>'
                                            Width="120px" TabIndex="19" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEdPreAuthPhn" runat="server" MaxLength="12" Text='<%# Bind("PRE_AUTH_PHONE") %>'
                                            Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPreAuthPhn" runat="server" Text='<%# Eval("PRE_AUTH_PHONE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MED_REC_FAX" FilterControlAltText="Filter MED_REC_FAX column"
                                    SortExpression="MED_REC_FAX" HeaderText="Med-Rec Fax" UniqueName="MED_REC_FAX"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" FilterControlWidth="100px">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbITMedRecFax" runat="server" Text='<%# Bind("MED_REC_FAX") %>'
                                            MaxLength="12" Width="80%" TabIndex="20" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbMedRecFax" runat="server" Text='<%# Bind("MED_REC_FAX") %>'
                                            MaxLength="12" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMedRecFax" runat="server" Text='<%# Eval("MED_REC_FAX") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PRE_AUTH_FAX" FilterControlAltText="Filter PRE_AUTH_FAX column"
                                    SortExpression="PRE_AUTH_FAX" HeaderText="Pre-Auth Fax" UniqueName="PRE_AUTH_FAX"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" FilterControlWidth="100px">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbITPreAuthFax" runat="server" Text='<%# Bind("PRE_AUTH_FAX") %>'
                                            MaxLength="12" Width="80%" TabIndex="21" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPreAuthFax" runat="server" Text='<%# Bind("PRE_AUTH_FAX") %>'
                                            MaxLength="12" Width="80%"  ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPreAuthFax" runat="server" Text='<%# Eval("PRE_AUTH_FAX") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                                </telerik:GridTemplateColumn>
                                 <telerik:GridTemplateColumn DataField="INJURY_DATE_BOX" FilterControlAltText="Filter INJURY_DATE_BOX column" CurrentFilterFunction="EqualTo"
                                    HeaderText="Injury Date Box" SortExpression="INJURY_DATE_BOX" UniqueName="INJURY_DATE_BOX" AutoPostBackOnFilter="false"
                                    FilterControlWidth="100px">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbInjuryDateBox" runat="server" DataTextField="INJURY_DATE_BOX"
                                             DataValueField="INJURY_DATE_BOX" Width="80px" TabIndex="22"
                                            HighlightTemplatedItems="true" MarkFirstMatch="true" SelectedValue='<%# Bind("INJURY_DATE_BOX") %>'
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="14" Value="14" Selected="true"/>
                                                <telerik:RadComboBoxItem Text="15" Value="15" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblInjuryDateBox" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvInjuryDateBox" runat="server" ControlToValidate="rcbInjuryDateBox" 
                                            Display="Dynamic" ErrorMessage="Please select Injury<br/>Date Box" ForeColor="Red" ValidationGroup="VgPMCarriers"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>                               
                                    <ItemTemplate>
                                        <asp:Label ID="lblITInjuryDateBox" runat="server" Text='<%# Eval("INJURY_DATE_BOX") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px"/>
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" Width="150px"/>
                                </telerik:GridTemplateColumn>

                                <telerik:GridTemplateColumn  DataField="SEND_PWK_FLAG" FilterControlAltText="Filter SEND_PWK_FLAG column" CurrentFilterFunction="StartsWith"
                                    HeaderText="Send PWK?" SortExpression="SEND_PWK_FLAG" UniqueName="SEND_PWK_FLAG" AutoPostBackOnFilter="false"
                                    FilterControlWidth="70px">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbSendPWKFlag" runat="server" Enabled="true" Checked='<%# IIf(Eval("SEND_PWK_FLAG") = "Y", "TRUE", "FALSE") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbSendPWKFlag" runat="server"  TabIndex="23"/>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbSendPWKFlag" runat="server" Checked='<%# IIf(Eval("SEND_PWK_FLAG") = "Y", "TRUE", "FALSE") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbFSendPWK" runat="server" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing"
                                            Width="80px" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                             SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("SEND_PWK_FLAG").CurrentFilterValue %>'>
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server"  Text ="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server"  Text ="Yes" value="Y" />
                                                <telerik:RadComboBoxItem runat="server"  Text ="No" value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>

                                <telerik:GridTemplateColumn DataField="PWK_FAX_ATTENTION" FilterControlAltText="Filter PWK_FAX_ATTENTION column"
                                    SortExpression="PWK_FAX_ATTENTION" HeaderText="PWK Fax Attention" UniqueName="PWK_FAX_ATTENTION"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" FilterControlWidth="100px">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbPWKFaxAttention" runat="server" Text='<%# Bind("PWK_FAX_ATTENTION") %>'
                                            MaxLength="50" Width="80%" TabIndex="24" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPWKFaxAttention" runat="server" Text='<%# Bind("PWK_FAX_ATTENTION") %>'
                                            MaxLength="50" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPWKFaxAttention" runat="server" Text='<%# Eval("PWK_FAX_ATTENTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                                </telerik:GridTemplateColumn>

                                <telerik:GridTemplateColumn DataField="PWK_FAX_NUMBER" FilterControlAltText="Filter PWK_FAX_NUMBER column"
                                    SortExpression="PWK_FAX_NUMBER" HeaderText="PWK Fax Number" UniqueName="PWK_FAX_NUMBER"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" FilterControlWidth="100px">
                                    <InsertItemTemplate>
                                     <telerik:RadMaskedTextBox ID="rtbPWKFaxNumber" runat="server" Mask="(###)###-####" Height="20px"
                                            RoundNumericRanges="false" ZeroPadNumericRanges="true" NumericRangeAlign="Left"
                                            AllowEmptyEnumerations="false" Text='<%# Bind("PWK_FAX_NUMBER") %>'
                                            MaxLength="15" Width="80%" TabIndex="25" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadMaskedTextBox>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadMaskedTextBox ID="rtbPWKFaxNumber" runat="server" Mask="(###)###-####" Height="20px"
                                            RoundNumericRanges="false" ZeroPadNumericRanges="true" NumericRangeAlign="Left"
                                            AllowEmptyEnumerations="false" Text='<%# Bind("PWK_FAX_NUMBER") %>'
                                            MaxLength="15" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadMaskedTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPWKFaxNumber" runat="server" Text='<%# Eval("PWK_FAX_NUMBER") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                                </telerik:GridTemplateColumn>

                                <telerik:GridTemplateColumn  DataField="COVID_ONLY_FLAG" FilterControlAltText="Filter COVID_ONLY_FLAG column" CurrentFilterFunction="StartsWith"
                                    HeaderText="Covid Only?" SortExpression="COVID_ONLY_FLAG" UniqueName="COVID_ONLY_FLAG" AutoPostBackOnFilter="false"
                                    FilterControlWidth="70px">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbCovidOnly" runat="server" Enabled="true" Checked='<%# IIf(Eval("COVID_ONLY_FLAG") = "Y", "TRUE", "FALSE") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbCovidOnly" runat="server"  TabIndex="26"/>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbCovidOnly" runat="server" Checked='<%# IIf(Eval("COVID_ONLY_FLAG") = "Y", "TRUE", "FALSE") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbCovidOnly" runat="server" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing"
                                            Width="80px" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                             SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("COVID_ONLY_FLAG").CurrentFilterValue %>'>
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server"  Text ="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server"  Text ="Yes" value="Y" />
                                                <telerik:RadComboBoxItem runat="server"  Text ="No" value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                 <telerik:GridTemplateColumn HeaderText="Insurance Category" AutoPostBackOnFilter="false" DataField="INS_CATEGORY" UniqueName="INS_CATEGORY" 
                                            FilterControlWidth="100px" SortExpression="INS_CATEGORY" HeaderStyle-Wrap="true" CurrentFilterFunction="StartsWith"  FilterControlAltText="Filter INS_CATEGORY column">
                                  <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbFInsCategory" DataValueField="INS_CATEGORY" DataTextField="INS_CATEGORY" runat="server" Filter="StartsWith"
                                            Width="80px" MarkFirstMatch="true" HighlightTemplatedItems="true" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("INS_CATEGORY").CurrentFilterValue %>' >
                                            <Items>
                                                  <telerik:RadComboBoxItem Text="All" Value="All" />
                                                <telerik:RadComboBoxItem  Text="AETNA" Value="AETNA"/>
                                                <telerik:RadComboBoxItem  Text="BCBS" Value="BCBS" /> 
                                                <telerik:RadComboBoxItem  Text="CIGNA" Value="CIGNA" />
                                                <telerik:RadComboBoxItem  Text="HUMANA" Value="HUMANA" />
                                                <telerik:RadComboBoxItem Text="OTHER" Value="OTHER" />
                                                <telerik:RadComboBoxItem  Text="UNITED" Value="UNITED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                   </FilterTemplate>
                                     <InsertItemTemplate>
                                         <telerik:RadComboBox ID="rcbInsCategory" DataValueField="INS_CATEGORY" DataTextField="INS_CATEGORY" runat="server"  MarkFirstMatch="true"    EmptyMessage="Select"  
                                            Width="80px" TabIndex="27" ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith"  HighlightTemplatedItems="true" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing"
                                             SelectedValue='<%# Bind("INS_CATEGORY") %>'>
                                            <Items>                                                
                                                <telerik:RadComboBoxItem  Text="AETNA"  Value="AETNA"/>
                                                <telerik:RadComboBoxItem  Text="BCBS"   Value="BCBS" /> 
                                                <telerik:RadComboBoxItem  Text="CIGNA"  Value="CIGNA" />
                                                <telerik:RadComboBoxItem  Text="HUMANA" Value="HUMANA" />
                                                <telerik:RadComboBoxItem  Text="OTHER"  Value="OTHER" />
                                                <telerik:RadComboBoxItem  Text="UNITED" Value="UNITED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </InsertItemTemplate>
                                     <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbEditInsCategory" DataValueField="INS_CATEGORY" EmptyMessage="Select" DataTextField="INS_CATEGORY" runat="server" 
                                            Width="80px" HighlightTemplatedItems="true" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbFPayerType_OnClientKeyPressing"  
                                            SelectedValue='<%# Bind("INS_CATEGORY") %>'>
                                             <Items>
                                                <telerik:RadComboBoxItem  Text="AETNA"  Value="AETNA"/>
                                                <telerik:RadComboBoxItem  Text="BCBS"   Value="BCBS" /> 
                                                <telerik:RadComboBoxItem  Text="CIGNA"  Value="CIGNA" />
                                                <telerik:RadComboBoxItem  Text="HUMANA" Value="HUMANA" />
                                                <telerik:RadComboBoxItem  Text="OTHER"  Value="OTHER" />
                                                <telerik:RadComboBoxItem  Text="UNITED" Value="UNITED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                     <ItemTemplate>
                                           <asp:Label ID="lblInsCategory" runat="server" Text='<%# Eval("INS_CATEGORY") %>' SkinID="NoBold"></asp:Label>
                                     </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="SoftcareCarriersDelCmdClmn"
                                    ConfirmTextFormatString="Are you sure you want to delete the Softcare Carrier - {0}?"
                                    ConfirmTextFields="VIVATURE_PAYER_DESC">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPMCarriers" runat="server" ConnectionString="name=PMAdminEntities"
                        DefaultContainerName="PMAdminEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PM_INSURANCE_CARRIERS"
                        OrderBy="it.VIVATURE_PAYER_DESC">
                        <InsertParameters>
                            <asp:Parameter Name="BCBS_MAPPING_FLAG" DbType="String" DefaultValue="N" />
                            <asp:Parameter Name="SEND_PWK_FLAG" DbType="String" DefaultValue="N" />
                            <asp:Parameter Name="COVID_ONLY_FLAG" DbType="String" DefaultValue="N" />
                            <asp:Parameter Name="BILLABLE_FLAG" DbType="String" DefaultValue="Y" />
                            <asp:Parameter Name="PROCESS_INACTIVE_EDI_FLAG" DbType="String" DefaultValue="N" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="BCBS_MAPPING_FLAG" DbType="String" />
                            <asp:Parameter Name="SEND_PWK_FLAG" DbType="String" />
                            <asp:Parameter Name="COVID_ONLY_FLAG" DbType="String" DefaultValue="N" />
                            <asp:Parameter Name="BILLABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="PROCESS_INACTIVE_EDI_FLAG" DbType="String" DefaultValue="N" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:SqlDataSource ID="sdsPayrollStates" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT STATE_CODE
                                             ,PAYROLL_STATE_ID                                            
                                       FROM  
                                             payroll_states
                                       ORDER BY 
                                              STATE_CODE ASC"></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfVivaPayDesc" runat="server" />
                    <asp:HiddenField ID="hfPayShortName" runat="server" />
                    <asp:HiddenField ID="hfPayerType" runat="server" />
                    <asp:HiddenField ID="hfInjuryDateBox" runat="server" />
                    <asp:HiddenField ID="hfState" runat="server" />
                    <asp:HiddenField ID="hfCPID" runat="server" />
                    <asp:HiddenField ID="hfSubmitType" runat="server" />
                    <asp:HiddenField ID="hfPriIden" runat="server" />
                    <asp:HiddenField ID="hfIDPayer" runat="server" />
                    <asp:HiddenField ID="hfPayerName" runat="server" />
                    <asp:HiddenField ID="hfImage" runat="server" />
                    <asp:HiddenField ID="hfBenPhone" runat="server" />
                    <asp:HiddenField ID="hfStatPhone" runat="server" />
                    <asp:HiddenField ID="hfPreAuthPhone" runat="server" />
                    <asp:HiddenField ID="hfMedRecFax" runat="server" />
                    <asp:HiddenField ID="hfPreAuthFax" runat="server" />
                    <asp:HiddenField ID="hfBCBSFlag" runat="server" />
                    <asp:HiddenField ID="hfBillableFlag" runat="server" />
                    <asp:HiddenField ID="hfAddress1" runat="server" />
                    <asp:HiddenField ID="hfAddress2" runat="server" />
                    <asp:HiddenField ID="hfCity" runat="server" />
                    <asp:HiddenField ID="hfAddrState" runat="server" />
                    <asp:HiddenField ID="hfZip" runat="server" />
                    <asp:HiddenField ID="hfEligPayerID" runat="server" />
                    <asp:HiddenField ID="hfSendPWKFlag" runat="server" />
                    <asp:HiddenField ID="hfPWKFaxAttention" runat="server" />
                    <asp:HiddenField ID="hfPWKFaxNumber" runat="server" />
                    <asp:HiddenField ID="hfCovidOnly" runat="server" />
                    <asp:HiddenField id="hfInsCategory" runat="server"/>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
