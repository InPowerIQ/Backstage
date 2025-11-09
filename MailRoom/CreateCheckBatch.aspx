<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreateCheckBatch.aspx.vb"
    Inherits="MailRoom_CreateCheckBatch" %>

<%@ Register Src="~/Tools/ucPaymentBatches.ascx" TagName="ucPaymentBatches" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        .rgFooter td {
            background-color: rgb(204, 229, 255) !important;
        }
    </style>
</head>
<body>
    <form id="fmCreateChkBatch" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCheckBatch" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadScriptBlock ID="rsbChkPatBatch" runat="server">
                <script type="text/javascript">
                    var alertFlag = "YES";

                    function RefreshCreateChkBatch(payBatIDBatName) {                       
                        document.getElementById("<%= hfPayBatIDBatName.ClientID %>").value = payBatIDBatName;
                        document.getElementById("<%= btnRebind.ClientID %>").click();
                    }

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                    function rcbPaymentBatch_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbPaymentBatch_OnClientItemsRequested(sender, args) {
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


                    function rgCheckBatch_OnGridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;
                        }
                        else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        }
                        else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var decideHt = browserWinHeight - 350;

                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                        if ($find("rgCheckBatch").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgCheckBatch").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                        if (sender.get_masterTableView().get_dataItems().length > 0) {
                            sender.get_masterTableView().clearSelectedItems();
                            sender.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                    }


                    function rgViewDetails_OnGridCreated(sender, args) {

                        var scrollArea = sender.GridDataDiv;
                        var gridMaxHt = 280;
                        var rwDetails = $find("<%=rwDetails.ClientID%>");

                        if (sender.get_masterTableView() != null) {
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        }

                        if (scrollArea != null && dataHeight != null) {
                            if (gridMaxHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = gridMaxHt + "px";
                            }
                        }
                        if (rwDetails != null) {
                            rwDetails.set_height(document.getElementById("<%= tblVwDetails.ClientID %>").clientHeight + 70 + "px");
                        }
                    }


                    function rcbPaymentBatch_OnClientSelectedIndexChanged(sender, args) {
                        var rtbPayBatchName = $find(sender.get_id().replace("rcbPaymentBatch", "rtbPayBatchName"));

                        if (sender.get_selectedItem() != null) {
                            rtbPayBatchName.set_value(sender.get_selectedItem().get_attributes().getAttribute("BatchName"));
                        }
                    }

                    function rcbPaymentBatch_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find(sender.get_id().replace("rcbPaymentBatch", "rtbPayBatchName")).set_value("");
                        }
                    }

                    function rtbChkBatName_OnBlur(sender, args) {
                        if (sender.get_value() == "") {
                            var rtbPayBatchName = $find(sender.get_id().replace("rtbChkBatName", "rtbPayBatchName")).get_value();
                            sender.set_value(rtbPayBatchName);
                        }
                    }

                    function rcbPaymentBatch_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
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

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function rbGetPayment_OnClientClicked(sender, args) {
                        var PayBatID = $telerik.findControl(document, "rcbPaymentBatch").get_value();
                        var ChkBatID = document.getElementById("<%= hfChkBatID.ClientID %>").value;
                        var rtbChkBatTypID = $telerik.findControl(document, "rtbChkBatTypID");
                        var ChkBatTypID = rtbChkBatTypID.get_value();
                        var rtbChkBatID = $telerik.findControl(document, "rtbChkBatID");
                        var rtbChkBatName = $telerik.findControl(document, "rtbChkBatName").get_value();
                        var rdpChkBatDate = $telerik.findControl(document, "rdpChkBatDate").get_selectedDate();
                        var rdpProcDate = $telerik.findControl(document, "rdpProcDate").get_selectedDate();

                        if (PayBatID != "" && rtbChkBatName != "" && rdpChkBatDate != null && rdpProcDate != null) {
                            $find("<%= ralpCheckRegister.ClientID %>").show("<%= tblCheck.ClientID %>");
                            PageMethods.GetChkBatTypID(PayBatID, rtbChkBatName, new Date(rdpChkBatDate).format("MM-dd-yyyy"), new Date(rdpProcDate).format("MM-dd-yyyy"), ChkBatTypID, ChkBatID, CheckSuccess, CheckFailure);
                        }

                        function CheckSuccess(result) {
                            var Check = result.split("|");
                            if (Check.length > 0) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    rtbChkBatTypID.set_value(Check[1]);
                                    rtbChkBatID.set_value(Check[2]);
                                    document.getElementById("<%= hfChkBatStatusID.ClientID %>").value = Check[1];
                                document.getElementById("<%= hfChkBatID.ClientID %>").value = Check[2];
                                $find("<%= rgCheckBatch.ClientID  %>").get_masterTableView().rebind();
                                $find("<%= ralpCheckRegister.ClientID %>").hide("<%= tblCheck.ClientID %>");
                            }
                            else {
                                $find("<%= ralpCheckRegister.ClientID %>").hide("<%= tblCheck.ClientID %>");
                                    alert(result);
                                }
                            }
                        }

                        function CheckFailure(result) {
                            $find("<%= ralpCheckRegister.ClientID %>").hide("<%= tblCheck.ClientID %>");
                            alert(result.get_message());
                        }
                    }


                    function rbDetails_OnClientClicked(sender, args) {
                        var rgCheckBatch = $find("<%= rgCheckBatch.ClientID %>");
                        rgCheckBatch.clearSelectedItems();
                        rgCheckBatch.get_masterTableView().get_dataItems()[sender.get_element().getAttribute("ROWINDEX")].set_selected(true);

                        var rtbDetailsTotal = $telerik.findControl(document, "rtbDetailsTotal");
                        if (rgCheckBatch.get_masterTableView().get_selectedItems().length > 0) {
                            var chkregid = sender.get_element().getAttribute("chk_reg_id");
                            var rgViewDetails = $find("<%= rgViewDetails.ClientID %>").get_masterTableView();
                        PageMethods.GetCheckDetails(chkregid, rgViewDetails.get_sortExpressions().toString(), GetCheckDetailsSuccess, GetCheckDetailsFailure)

                        function GetCheckDetailsSuccess(Result) {
                            if (Result.length > 0) {
                                if (Result[0].ErrMsg == "SUCCESS") {
                                    rgViewDetails.clearSelectedItems();
                                    rgViewDetails.set_virtualItemCount(Result[0].RowCount);
                                    rgViewDetails.set_dataSource(Result);
                                    rgViewDetails.dataBind();
                                    $find("<%=rwDetails.ClientID %>").show();
                                        rtbDetailsTotal.set_value(Result[0].Total);
                                    }
                                    else {
                                        alert(Result[0].ErrMsg);
                                    }
                                }
                                else {
                                    ClmDtlEmptyGrid()
                                }

                            }
                            function GetCheckDetailsFailure(Result) {
                                alert(Result.get_message());
                            }
                        }
                    }

                    function ClmDtlEmptyGrid() {
                        $find("<%= rgViewDetails.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgViewDetails.ClientID %>").get_masterTableView().dataBind();
                        $find("<%= rwDetails.ClientID %>").set_height(document.getElementById("<%= tblVwDetails.ClientID %>").clientHeight + 50);
                        $find("<%=rwDetails.ClientID %>").show();
                    }

                    function rwDetails_OnClientShow(sender, args) {
                        rgViewDetails_OnGridCreated($find("rwDetails" + "_C_rgViewDetails"), '');
                    }

                    function rbReleasePymnts_OnClientClicking(sender, args) {
                        var DataItems = $find("<%= rgCheckBatch.ClientID %>").get_masterTableView().get_dataItems().length;
                        var l_Chk_reg_id = "";
                        var ChkRegId = "";
                        if (DataItems > 0) {
                            for (var Item = 0; Item < DataItems; Item++) {
                                l_Chk_reg_id = $find("<%= rgCheckBatch.ClientID %>").get_masterTableView().get_dataItems()[Item].getDataKeyValue("chk_reg_id");
                            if ((ChkRegId != "") && (ChkRegId != null)) {
                                ChkRegId += ",";
                            }
                            ChkRegId += l_Chk_reg_id;
                            document.getElementById("<%= hfChkRegID.ClientID %>").value = ChkRegId;
                            }
                        }
                        else {
                            args.set_cancel(true);
                        }
                    }


                    function GetRadWindow() {
                        var oWindow = null;
                        if (window.radWindow) oWindow = window.radWindow; //Will work in Moz in all cases, including clasic dialog
                        else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow; //IE (and Moz az well) 
                        return oWindow;
                    }

                    function OpenWindow() {
                        GetRadWindow().BrowserWindow.pageLoad();
                        var page = GetRadWindow().BrowserWindow.CheckWindowOpen("MAILROOM/PRINTCHECKSANDEOBS.ASPX?Context=Redirect&FormValue=" + "" + document.getElementById("<%= hfChkBatID.ClientID %>").value, document.getElementById("<%= hfChkBatID.ClientID %>").value);
                        if (page != "already_exist")
                            GetRadWindow().BrowserWindow.openNewWindow("MAILROOM/PRINTCHECKSANDEOBS.ASPX?Context=Redirect&Formvalue=" + "" + document.getElementById("<%= hfChkBatID.ClientID %>").value, "Print Checks/EOBs", null);
                    }

                    function imgbtnFind_OnClientClick(sender) {
                        ucPaymentBatch();
                        return false;
                    }

                    function ucPaymentBatchReturn(PayBatID, PayBatName) {
                        $telerik.findControl(document, "rcbPaymentBatch").set_text(PayBatID);
                        $telerik.findControl(document, "rcbPaymentBatch").set_value(PayBatID);
                        $telerik.findControl(document, "rtbPayBatchName").set_value(PayBatName);
                        $telerik.findControl(document, "rtbChkBatName").focus();
                    }

                </script>
            </telerik:RadScriptBlock>
            <telerik:RadAjaxLoadingPanel ID="ralpCheckRegister" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramCheckBatch" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblChkBatch">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblChkBatch" LoadingPanelID="ralpCheckRegister" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblDetails">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblDetails" LoadingPanelID="ralpCheckRegister" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblBatchesWindow">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblBatchesWindow" LoadingPanelID="ralpCheckRegister" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <table id="tblChkBatch" runat="server" cellpadding="0" cellspacing="0">
                <tr>
                    <td>
                        <table runat="server" id="tblCheckRegister" style="table-layout: fixed" width="100%">
                            <tr>
                                <td>
                                    <table width="100%" style="table-layout: fixed">
                                        <tr valign="top" style="white-space: nowrap">
                                            <td rowspan="2" valign="middle" style="width: 2%">
                                                <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                    Width="20px" Height="20px" ToolTip="Search Payment Batch" OnClientClick="return imgbtnFind_OnClientClick(this)" />
                                            </td>
                                            <td style="width: 8%">
                                                <asp:Label ID="lblPayBatID" runat="server" Text="Payment Batch ID"></asp:Label>
                                            </td>
                                            <td style="width: 15%">
                                                <asp:Label ID="lblPayBatchName" runat="server" Text="Payment Batch Name"></asp:Label>
                                            </td>
                                            <td style="width: 15%">
                                                <asp:Label ID="lblCkhBatName" runat="server" Text="Check Batch Name"></asp:Label>
                                            </td>
                                            <td style="width: 8%">
                                                <asp:Label ID="lblProcessDate" runat="server" Text="Process Date"></asp:Label>
                                            </td>
                                            <td style="width: 9%">
                                                <asp:Label ID="lblChkBatID" runat="server" Text="Check Batch ID"></asp:Label>
                                            </td>
                                            <td style="width: 9%">
                                                <asp:Label ID="lblChkBatTypID" runat="server" Text="Chk Bat Typ Id"></asp:Label>
                                            </td>
                                            <td style="width: 8%">
                                                <asp:Label ID="lblChkBatDate" runat="server" Text="Check Batch Date"></asp:Label>
                                            </td>
                                        </tr>
                                        <tr valign="top">
                                            <td style="width: 8%">
                                                <telerik:RadComboBox ID="rcbPaymentBatch" runat="server" AppendDataBoundItems="true"
                                                    Height="200px" EmptyMessage="" Width="73%" DropDownWidth="400px" HighlightTemplatedItems="true"
                                                    AutoPostBack="false" OnClientKeyPressing="rcbPaymentBatch_OnClientKeyPressing"
                                                    Filter="StartsWith" TabIndex="1" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                    EnableAutomaticLoadOnDemand="false" OnClientItemsRequesting="rcbPaymentBatch_OnClientItemsRequesting"
                                                    OnClientItemsRequested="rcbPaymentBatch_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbPaymentBatch_OnClientSelectedIndexChanged"
                                                    ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbPaymentBatch_OnClientDropDownClosed">
                                                    <HeaderTemplate>
                                                        <table width="100%" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                            <tr>
                                                                <td style="width: 75px;" align="left">
                                                                    <asp:Label ID="lblBatchID" runat="server" Text="Batch ID" Width="100%"></asp:Label>
                                                                </td>
                                                                <td style="width: 230px;" align="left">
                                                                    <asp:Label ID="lblBatchName" runat="server" Text="Batch Name" Width="100%">
                                                                    </asp:Label>
                                                                </td>
                                                                <td>
                                                                    <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date" Width="100%">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                    <table  width="100%"  cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                        <tr>
                                                            <td style="width: 75px;"  align="left" valign="top">
                                                                #= Text #
                                                            </td>
                                                            <td  style="width: 230px;"  align="left" valign="top">
                                                                #= Attributes.BatchName  #     
                                                            </td>
                                                            <td>
                                                                #= Attributes.BatchDate #     
                                                            </td>
                                                        </tr> 
                                                    </table> 
                                                    </ClientItemTemplate>
                                                    <WebServiceSettings Path="CreateCheckBatch.aspx" Method="GetPayment">
                                                    </WebServiceSettings>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblReqPayBatID" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvPayBatID" runat="server" ControlToValidate="rcbPaymentBatch"
                                                    ErrorMessage="Please select Payment Batch" ForeColor="Red" ValidationGroup="vgCrtChkBatch"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 15%">
                                                <telerik:RadTextBox ID="rtbPayBatchName" ReadOnly="true" runat="server" Width="90%"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 15%">
                                                <telerik:RadTextBox ID="rtbChkBatName" TabIndex="2" runat="server" Width="90%" ClientEvents-OnBlur="rtbChkBatName_OnBlur"
                                                    Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblReqChkBatName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvChkBatName" runat="server" ControlToValidate="rtbChkBatName"
                                                    ErrorMessage="Please enter Batch Name" ForeColor="Red" ValidationGroup="vgCrtChkBatch"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 8%">
                                                <telerik:RadDatePicker ID="rdpProcDate" runat="server" Width="90%" MinDate="01-01-1900"
                                                    MaxDate="01-01-3000">
                                                    <DateInput ID="dirdpEffDate" runat="server" DateFormat="MM-dd-yyyy" Style="text-align: center"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblReqProcdate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvProcessdate" runat="server" ControlToValidate="rdpProcDate"
                                                    ErrorMessage="Please select Process through Date" ForeColor="Red" ValidationGroup="vgCrtChkBatch"
                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 9%">
                                                <telerik:RadTextBox ID="rtbChkBatID" runat="server" ReadOnly="true" Width="85%" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 9%">
                                                <telerik:RadTextBox ID="rtbChkBatTypID" runat="server" ReadOnly="true" Width="85%"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 7%">
                                                <telerik:RadDatePicker ID="rdpChkBatDate" runat="server" Width="90%" MinDate="01-01-1900"
                                                    MaxDate="01-01-3000">
                                                    <DateInput ID="dirdpChkBatDate" runat="server" DateFormat="MM-dd-yyyy" Style="text-align: center"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblRfvChkBatDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvChkBatDate" ValidationGroup="vgCrtChkBatch" runat="server"
                                                    ControlToValidate="rdpChkBatDate" ErrorMessage="Please select Check Batch Date"
                                                    ForeColor="Red" Display="Dynamic"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <table id="tbl" runat="server" width="100%" style="padding-top: 10px">
                                        <tr align="center">
                                            <td>
                                                <telerik:RadButton ID="rbSave" runat="server" CommandName="Update" ToolTip="Update"
                                                    Visible="true" TabIndex="5" Text="Update" ValidationGroup="vgCrtChkBatch" Width="100px">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbCancel" runat="server" CommandName="Cancel" ToolTip="Cancel"
                                                    Visible="true" TabIndex="6" Text="Cancel" Width="100px">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbClear" runat="server" CommandName="Clear All" ToolTip="Clear"
                                                    Visible="true" TabIndex="7" Text="Clear" Width="100px">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbGetPayment" runat="server" Text="Get Payments" AutoPostBack="false"
                                                    ToolTip="Get Payments" OnClientClicked="rbGetPayment_OnClientClicked" ValidationGroup="vgCrtChkBatch"
                                                    TabIndex="8" Width="100px">
                                                </telerik:RadButton>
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
                        <table id="tblCheck" runat="server" width="100%" style="table-layout: fixed">
                            <tr>
                                <td>
                                    <asp:Label ID="lblHdr" runat="server" Text="Payments"></asp:Label>
                                    <telerik:RadGrid ID="rgCheckBatch" runat="server" GroupPanelPosition="Top" Width="100%"
                                        DataSourceID="sdsCheckBatch" RenderMode="Lightweight" PageSize="50" AllowPaging="true"
                                        PagerStyle-Visible="true">
                                        <ClientSettings>
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                                            <ClientEvents OnGridCreated="rgCheckBatch_OnGridCreated" />
                                            <Selecting AllowRowSelect="true" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" EditMode="InPlace" DataKeyNames="chk_reg_id, chk_bat_id"
                                            ClientDataKeyNames="chk_reg_id, chk_bat_id" DataSourceID="sdsCheckBatch">
                                            <NoRecordsTemplate>
                                                No records to display
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridBoundColumn HeaderText="SSN/TIN" DataType="System.String" DataField="fid_ssn"
                                                    UniqueName="fid_ssn" SortExpression="fid_ssn">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Recipient Name" DataType="System.String" DataField="receipient_name"
                                                    UniqueName="receipient_name" SortExpression="receipient_name">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Check Number" DataType="System.Decimal" DataField="chk_number"
                                                    UniqueName="chk_number" SortExpression="chk_number">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="100px" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Check Date" DataType="System.DateTime" DataField="chk_date"
                                                    UniqueName="chk_date" SortExpression="chk_date" DataFormatString="{0:MM-dd-yyyy}">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Check Status" DataType="System.String" DataField="chk_status"
                                                    UniqueName="chk_status" SortExpression="chk_status">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="120px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Check Amount" DataType="System.Decimal" DataField="amount_chk"
                                                    UniqueName="amount_chk" SortExpression="amount_chk" DataFormatString="{0:n2}">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="110px" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="110px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Deposit Amount" DataType="System.Decimal" DataField="amount_dep"
                                                    UniqueName="amount_dep" SortExpression="amount_dep" DataFormatString="{0:n2}">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                                        Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="110px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn FilterControlAltText="Filter bnk_code column" HeaderText=""
                                                    SortExpression="bnk_code">
                                                    <ItemTemplate>
                                                        <telerik:RadButton ID="rbDetails" runat="server" AutoPostBack="false" Text="Details"
                                                            OnClientClicked="rbDetails_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="110px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="110px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridBoundColumn HeaderText="Bank Account" DataType="System.String" DataField="bnk_code"
                                                    UniqueName="bnk_code" SortExpression="bnk_code">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="160px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="160px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Register Type" DataType="System.String" DataField="chk_reg_type"
                                                    UniqueName="chk_reg_type" SortExpression="chk_reg_type">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="110px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="110px" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:SqlDataSource ID="sdsCheckBatch" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand="SELECT
                                                          cr.chk_reg_id                                      chk_reg_id
                                                        , cr.chk_bat_id                                      chk_bat_id
                                                        , cr.chk_number                                      chk_number
                                                        , cr.chk_date                                        chk_date
                                                        , cr.amount_chk                                      amount_chk
                                                        , cr.amount_dep                                      amount_dep
                                                        , cr.chk_reg_type                                    chk_reg_type
                                                        , p.fid_ssn                                          fid_ssn
                                                        , TRIM(name) || DECODE(suffix,NULL,'',' ' || TRIM(suffix)) || DECODE(first_name,NULL,'',', ') || TRIM(first_name) || DECODE(middle_initial,NULL,'',' ' || TRIM(middle_initial))      receipient_name
                                                        , cs.chk_status                                      chk_status
                                                        , ba.bnk_acc_code                                    bnk_code
                                                    FROM 
                                                            check_register           cr
                                                            JOIN check_status        cs  ON (cs.chk_status_id = cr.chk_status_id)
                                                            LEFT JOIN parties        p   ON (p.pty_id = cr.pty_id)
                                                            LEFT JOIN bank_accounts  ba  ON (ba.bnk_acc_id = cr.bnk_acc_id)
                                                    WHERE
                                                            cr.chk_bat_id = :P_CHK_BAT_ID
                                                    ORDER BY
                                                            cr.amount_chk  DESC">
                                        <SelectParameters>
                                            <asp:ControlParameter ControlID="hfChkBatID" DbType="Int32" PropertyName="Value"
                                                Name="P_CHK_BAT_ID" DefaultValue="0" />
                                        </SelectParameters>
                                    </asp:SqlDataSource>
                                </td>
                            </tr>
                            <tr align="right">
                                <td>
                                    <telerik:RadButton ID="rbReleasePymnts" runat="server" Text="Release Payments" AutoPostBack="true"
                                        TabIndex="9" OnClientClicking="rbReleasePymnts_OnClientClicking" ToolTip="Release payments from this check batch">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbCreateBatch" runat="server" Text="Create Batch" AutoPostBack="true"
                                        TabIndex="10" ToolTip="Print Checks/EOBs">
                                    </telerik:RadButton>
                                    <asp:HiddenField ID="hfChkBatID" runat="server" />
                                    <asp:HiddenField ID="hfChkBatStatusID" runat="server" />
                                    <asp:HiddenField ID="hfChkRegID" runat="server" />
                                    <asp:Button ID="btnRebind" runat="server" Style="display: none" />
                                    <asp:HiddenField ID="hfPayBatIDBatName" runat="server" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <table id="tblDetails" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwDetails" runat="server" VisibleOnPageLoad="false" Modal="true"
                            OnClientShow="rwDetails_OnClientShow" VisibleStatusbar="false" KeepInScreenBounds="true"
                            Width="900px" Title="Payment Details" Behaviors="Close, Move">
                            <ContentTemplate>
                                <table width="100%" runat="server" id="tblVwDetails" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgViewDetails" runat="server" GroupPanelPosition="Top" Width="100%"
                                                ShowFooter="true" ResolvedRenderMode="Classic" AllowSorting="true">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnCommand="function(){}" OnGridCreated="rgViewDetails_OnGridCreated" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" EditMode="InPlace">
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="claim_ref" DataType="System.Int32" FilterControlAltText="Filter claim_ref column"
                                                            HeaderText="Claim Ref" ReadOnly="True" SortExpression="claim_ref" UniqueName="claim_ref"
                                                            AllowSorting="false" FooterText="Total Payments">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                            <FooterStyle HorizontalAlign="Right" Font-Bold="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="amount_paid" DataType="System.Decimal" FilterControlAltText="Filter amount_paid column"
                                                            HeaderText="Payment Amount" SortExpression="amount_paid" UniqueName="amount_paid"
                                                            AllowSorting="false">
                                                            <ClientItemTemplate>
                                                             #= format(amount_paid,"C2") #                                                             
                                                            </ClientItemTemplate>
                                                            <FooterTemplate>
                                                                <%--<asp:Label ID="lblTotal" runat="server" Text="Total Payments"></asp:Label>--%>
                                                                <telerik:RadNumericTextBox ID="rtbDetailsTotal" runat="server" EnabledStyle-HorizontalAlign="Right"
                                                                    NumberFormat-DecimalDigits="2" Width="100px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadNumericTextBox>
                                                            </FooterTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                            <FooterStyle HorizontalAlign="Right" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="claim_date" FilterControlAltText="Filter claim_date column"
                                                            HeaderText="Claim Date" SortExpression="ClaimDate" UniqueName="claim_date" AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="patient_ac_num" DataType="System.String" AllowSorting="false"
                                                            FilterControlAltText="Filter patient_ac_num column" HeaderText="Patient A/C Num"
                                                            ReadOnly="True" SortExpression="patient_ac_num" UniqueName="patient_ac_num">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="fid_ssn" DataType="System.Int32" FilterControlAltText="Filter fid_ssn column"
                                                            HeaderText="SSN/TIN" SortExpression="fid_ssn" UniqueName="fid_ssn" AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="provider_name" DataType="System.String" FilterControlAltText="Filter provider_name column"
                                                            HeaderText="Provider Name" SortExpression="ProviderName" UniqueName="ProviderName"
                                                            AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="insured_ssn" DataType="System.String" FilterControlAltText="Filter insured_ssn column"
                                                            HeaderText="SSN" SortExpression="insured_ssn" UniqueName="insured_ssn" AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="insured_name" DataType="System.String" FilterControlAltText="Filter insured_name column"
                                                            HeaderText="Insured Name" SortExpression="insured_name" UniqueName="insured_name"
                                                            AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="address" DataType="System.String" FilterControlAltText="Filter address column"
                                                            HeaderText="Billing Address" SortExpression="address" UniqueName="address" AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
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
            <table id="tblBatchesWindow" runat="server">
                <tr>
                    <td>
                        <UC:ucPaymentBatches ID="ucPaymentBatches" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
