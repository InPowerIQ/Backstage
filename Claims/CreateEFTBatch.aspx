<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreateEFTBatch.aspx.vb" Inherits="MailRoom_CreateEFTBatch" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />

    <style>
        .rgFooter td {
            background-color: rgb(204, 229, 255) !important;
        }

        .eft_error_msg span {
            margin-left: -31px;
        }

        .eft_des_error span {
            margin-left: -20px
        }

        .custome_page span#rgEFTPayments_ctl00_ctl03_ctl01_GoToPageTextBox_wrapper, .custome_page span#rgEFTPayments_ctl00_ctl03_ctl01_ChangePageSizeTextBox_wrapper {
            width: 40px !important;
        }

        .custome_page span#rgEFTPayments_ctl00_ctl03_ctl01_GoToPageLabel, .custome_page span#rgEFTPayments_ctl00_ctl03_ctl01_ChangePageSizeLabel, .custome_page span#rgEFTPayments_ctl00_ctl03_ctl01_PageOfLabel {
            font-size: 12px !important;
            vertical-align: unset !important;
        }

        .custome_page .rgWrap.rgAdvPart {
            text-align: left !important;
        }
    </style>
</head>
<body>
    <form id="fmCreateEFTBatch" runat="server">
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpEFTBatch" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptManager ID="rsmEFTBatch" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxManager ID="ramEFTBatch" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblEFTBatch">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblEFTBatch" LoadingPanelID="ralpEFTBatch" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbCreateEFTBatch" runat="server">
                <script type="text/javascript">
                    var chk_reg_id, prov_amt;

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        ValidatorEnable(document.getElementById("<%= rfvPaymentDate.ClientID %>"), false);
                    }

                    function OnGridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        if (sender.get_id() == "rgEFTPayments") {
                            browserWinHeight = (browserWinHeight - 65);
                            var scrollArea = sender.GridDataDiv;
                            var provdecidedHt = browserWinHeight * 0.58;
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
                        if (sender.get_id() == "rwDetails_C_rgEFTDetails") {
                            var scrollArea = sender.GridDataDiv;
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            var rwDetails = $find("<%=rwDetails.ClientID%>");
                            var otherCtrlHt = 425;
                            var decideHt = browserWinHeight - otherCtrlHt;
                            if (sender.get_id() == "rwDetails_C_rgEFTDetails") {
                                if (decideHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 20 + "px";
                                }
                                else {
                                    scrollArea.style.height = decideHt + "px";
                                }
                            }
                            if (rwDetails != null) {
                                rwDetails.set_height(document.getElementById("<%= tblDetails.ClientID %>").clientHeight + 50 + "px");
                            }
                        }
                        if (sender.get_id() == "rwPreviewSummary_C_rgPreviewSummary") {

                            var scrollArea = sender.GridDataDiv;
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            var otherCtrlHt = 425;
                            var decideHt = browserWinHeight - otherCtrlHt;
                            if (sender.get_id() == "rwPreviewSummary_C_rgPreviewSummary") {
                                if (decideHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 20 + "px";
                                    sender.GridHeaderDiv.style.marginRight = "0px";
                                }
                                else {
                                    scrollArea.style.height = decideHt + "px";
                                }
                            }                            
                        }

                    }
                    function rwDetails_OnClientShow(sender, args) {
                        OnGridCreated($find("<%= rgEFTDetails.ClientID %>"), '');
                    }
                    function rbCreateEFTBatch_OnClientClicking(sender, args) {
                        var getlength = $find("<%= rgEFTPayments.ClientID %>").get_masterTableView().get_dataItems().length;
                        ValidatorEnable(document.getElementById("<%= rfvPaymentDate.ClientID %>"), true);
                        if ($find("<%= rdpPaymentDate.ClientID %>").get_selectedDate() == null) {
                            document.getElementById("<%= lblError.ClientID %>").innerHTML = "*";
                            args.set_cancel(true);
                            return false;
                        }
                        if ($find("<%= rtbDesc.ClientID %>").get_value().trim() != "") {
                            if (getlength == 0) {
                                alert("There is no EFT payments to create batch.");
                                args.set_cancel(true);
                            }
                            else {
                                var res = confirm("Are you sure you want to create EFT?");
                                if (res == false)
                                    args.set_cancel(true);
                            }
                        }
                    }
                    function doConvert(numberInput) {
                        let oneToTwenty = ['', 'One ', 'Two ', 'Three ', 'Four ', 'Five ', 'Six ', 'Seven ', 'Eight ', 'Nine ', 'Ten ',
                            'Eleven ', 'Twelve ', 'Thirteen ', 'Fourteen ', 'Fifteen ', 'Sixteen ', 'Seventeen ', 'Eighteen ', 'Nineteen '];
                        let tenth = ['', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'];
                        let num = ('0000000' + numberInput).slice(-7).match(/^(\d{1})(\d{1})(\d{2})(\d{1})(\d{2})$/);
                        console.log(num);
                        if (!num) return;
                        let outputText = num[1] != 0 ? (oneToTwenty[Number(num[1])] || `${tenth[num[1][0]]} ${oneToTwenty[num[1][1]]}`) + ' Million ' : '';
                        outputText += num[2] != 0 ? (oneToTwenty[Number(num[2])] || `${tenth[num[2][0]]} ${oneToTwenty[num[2][1]]}`) + 'Hundred ' : '';
                        outputText += num[3] != 0 ? (oneToTwenty[Number(num[3])] || `${tenth[num[3][0]]} ${oneToTwenty[num[3][1]]}`) + ' Thousand ' : '';
                        outputText += num[4] != 0 ? (oneToTwenty[Number(num[4])] || `${tenth[num[4][0]]} ${oneToTwenty[num[4][1]]}`) + 'Hundred ' : '';
                        outputText += num[5] != 0 ? (oneToTwenty[Number(num[5])] || `${tenth[num[5][0]]} ${oneToTwenty[num[5][1]]} `) : '';
                        return outputText;
                    }
                    function rbConvert_OnClientClicked(sender, args) {
                        var getlength = $find("<%= rgEFTPayments.ClientID %>").get_masterTableView().get_dataItems().length;
                        var selcount = $find("<%= rgEFTPayments.ClientID %>").get_masterTableView().get_selectedItems().length;
                        document.getElementById("<%= lblError.ClientID %>").innerHTML = "";
                        ValidatorEnable(document.getElementById("<%= rfvPaymentDate.ClientID %>"), false);
                        if ($find("<%= rtbDesc.ClientID %>").get_value().trim() != "") {
                            if (getlength == 0) {
                                alert("There is no EFT payments to convert to check.");
                                args.set_cancel(true);
                            }
                            else {
                                if (selcount == 0) {
                                    alert("Please select atleast one EFT Payment.");
                                    args.set_cancel(true);
                                }
                                else {
                                    var words = doConvert(selcount);
                                    var res = confirm("Are you sure you want to convert the currently selected " + selcount + " ( " + words.trim() + " ) EFT Payment(s)?");
                                    if (res == false) {
                                        args.set_cancel(true);
                                    }
                                }
                            }
                        }
                        else {
                            ValidatorEnable(document.getElementById("<%= rfvPaymentDate.ClientID %>"), false);
                        }
                    }
                    function rbDetails_OnClientClicked(sender, args) {
                        var itemIndex = sender.get_element().parentNode.parentNode.rowIndex - 1;
                        var selRowBef = $telerik.$($find("<%=rgEFTPayments.ClientID %>").get_element()).find(".rgSelectedRow").length;
                        $find("<%= rgEFTPayments.ClientID %>").get_masterTableView().selectItem(itemIndex);
                        var selRowAft = $telerik.$($find("<%=rgEFTPayments.ClientID %>").get_element()).find(".rgSelectedRow").length;
                        chk_reg_id = $find("<%= rgEFTPayments.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("chk_reg_id");
                        if (selRowBef != selRowAft)
                            $find("<%= rgEFTPayments.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].set_selected(false);
                        prov_amt = new Intl.NumberFormat('en-US', { style: 'currency', currency: 'USD' }).format($find("<%= rgEFTPayments.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("prov_amt"));
                        PageMethods.GetEFTPaymentDetails(chk_reg_id, getClaimSuccess, getClaimFailure);
                    }                   
                    function getClaimSuccess(result) {
                        var rgEFTDetails = $find("<%= rgEFTDetails.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                document.body.style.cursor = 'default';
                                $find("<%=rwDetails.ClientID %>").show();
                                $find("<%= rwDetails.ClientID %>").set_title("Details - Payment# " + chk_reg_id + "  Amount - " + prov_amt);
                                if (rgEFTDetails != null) {
                                    rgEFTDetails.set_dataSource(result);
                                    rgEFTDetails.dataBind();
                                }
                                OnGridCreated($find("<%= rgEFTDetails.ClientID %>"), '');
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                    }
                    function getClaimFailure(result) {
                        document.body.style.cursor = 'default';
                        alert(result.get_message());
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
                    function rdpPaymentDate_OnError(sender, args) {
                        var hfDate = document.getElementById("<%=hfDate.ClientID%>")
                        hfDate.value = "True";
                        var selDate = document.getElementById("<%= hfSelDate.ClientID %>").value;
                        $find("<%= rdpPaymentDate.ClientID %>").set_selectedDate(new Date(selDate));
                        var getDay = $find(sender.get_id("document", "rdpPaymentDate")).get_selectedDate().format("dddd");
                        if (args.get_reason() == 2) {
                            alert("Please select the date on or after 5 Business Days (" + selDate + "-" + getDay + ").");
                            args.set_cancel(true);
                            return false;
                        }
                    }
                    function GetRadWindow() {
                        var oWindow = null;
                        if (window.radWindow) oWindow = window.radWindow; //Will work in Moz in all cases, including clasic dialog
                        else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow; //IE (and Moz az well) 
                        return oWindow;
                    }

                    function rgDetails_oncommand(sender, args) {
                        args.set_cancel(true);
                    }

                    function rgPreviewSummary_oncommand(sender, args) {
                        args.set_cancel(true);
                    }
                    function OpenWindow() {
                        GetRadWindow().BrowserWindow.pageLoad();
                        var page = GetRadWindow().BrowserWindow.CheckWindowOpen("MAILROOM/PRINTERAANDEOBS.ASPX?Context=Redirect&FormValue=" + "" + document.getElementById("<%= hfBatID.ClientID %>").value);
                        if (page != "already_exist")
                            GetRadWindow().BrowserWindow.openNewWindow("MAILROOM/PRINTERAANDEOBS.ASPX?Context=Redirect&Formvalue=" + "" + document.getElementById("<%= hfBatID.ClientID %>").value, "Print ERA/EOBs", null);
                    }
                    function rdpPaymentDate_OnValueChanged(sender, args) {
                        var dateVal = $find("<%= rdpPaymentDate.ClientID %>").get_selectedDate();
                        if (dateVal == null)
                            args.set_cancel(true);
                    }

                    function rgEFTPayments_OnRowClick(sender, args) {
                        if (sender.get_masterTableView().getColumnByUniqueName("selColumn") == null) {
                            sender.ClientSettings.Selecting.AllowRowSelect = false;
                            sender.ClientSettings.EnableRowHoverStyle = true;
                        }
                    }

                    function rbUndo_OnClientClicked(sender, args) {
                        var selcount = $find("<%= rgEFTPayments.ClientID %>").get_masterTableView().get_selectedItems().length;                      
                        if (selcount == 0) {
                            alert("Please select atleast one EFT Payment.");
                            args.set_cancel(true);
                        }
                        else {

                            var words = doConvert(selcount);
                            var res = confirm("Are you sure you want to undo the currently selected " + selcount + " ( " + words.trim() + " ) Undo Request(s)?");
                            if (res == false) {
                                args.set_cancel(true);
                            }                         
                        }
                    }

                    function UndoSuccess(result) {
                        var rgPreviewSummary = $find("<%= rgEFTPayments.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                document.body.style.cursor = 'default';
                                if (rgPreviewSummary != null) {
                                    rgPreviewSummary.set_dataSource(result);
                                    rgPreviewSummary.dataBind();
                                }
                                OnGridCreated($find("<%= rgEFTPayments.ClientID %>"), '');
                            }

                        }
                        alert("Undo Successfully");
                        document.getElementById("<%= rbUndoCancel.ClientID %>").click();
                        OnGridCreated($find("<%= rgEFTPayments.ClientID %>"), '');
                        return false;
                    }
                    function UndoFailure(error) {
                        document.body.style.cursor = 'default';
                        alert(result.get_message());
                    }
                    function rtbDesc_OnBlur() {
                        ValidatorEnable(document.getElementById("<%= rfvDesc.ClientID %>"), false);
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblEFTBatch" runat="server" cellpadding="0" style="table-layout: fixed" width="100%" cellspacing="0">
                <tr>
                    <td>
                        <br />
                        <fieldset id="EFTDesc" style="border-width: 2px; margin-left: 4px; width: 98%;">
                            <table id="tblCreateEFTFile" runat="server" style="table-layout: fixed" width="100%">
                                <tr>
                                    <td>
                                        <table id="tblCreateEFT" runat="server" width="100%" style="padding-top: 10px">
                                            <tr align="Left">
                                                <td>
                                                    <asp:Label ID="lblPaymentDate" runat="server" Text="EFT Payment Date :"></asp:Label>
                                                    <telerik:RadDatePicker ID="rdpPaymentDate" Width="42%" AutoPostBack="true" runat="server"
                                                        OnSelectedDateChanged="rdpPaymentDate_SelectedDateChanged" MinDate="01-01-1900" MaxDate="12-31-3000" TabIndex="2">
                                                        <DateInput ID="dirdpTo" runat="server"
                                                            TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy  ddd">
                                                            <ClientEvents OnValueChanged="rdpPaymentDate_OnValueChanged" OnError="rdpPaymentDate_OnError" />
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
                                                </td>
                                                <td align="middle">
                                                    <asp:Label ID="lbldes" runat="server" Text="Description :"></asp:Label>
                                                    <telerik:RadTextBox ID="rtbDesc" runat="server" Width="60%" Style="text-transform: uppercase"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnBlur="rtbDesc_OnBlur" TabIndex="3" MaxLength="60">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblreqBatchName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:Label ID="lblERCode" runat="server" Text="" ForeColor="Red" SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td style="width:12px" align="Center">
                                                    <telerik:RadButton ID="rbCreateEFTBatch" runat="server" CommandName="Create" ToolTip="Create EFT Batch"
                                                        Visible="true" TabIndex="4" Text="Create EFT Batch (For All EFT Payments)" OnClientClicking="rbCreateEFTBatch_OnClientClicking"
                                                        Width="250px" ValidationGroup="vgCreatePayment">
                                                    </telerik:RadButton>
                                                </td>
                                                <td align="Center">
                                                    <telerik:RadButton ID="rbConvertCheck" runat="server" ToolTip="Convert to Check Payments"
                                                        Visible="true" TabIndex="5" Text="Convert to Check Payments" Width="200px">
                                                    </telerik:RadButton>


                                                    <telerik:RadButton ID="rbConvert" runat="server" CommandName="Convert" ToolTip="Convert"
                                                        Text="Convert" Visible="false" OnClientClicked="rbConvert_OnClientClicked" Width="76px" ValidationGroup="vgCreatePayment">
                                                    </telerik:RadButton>


                                                    <telerik:RadButton ID="rbCancel" Visible="false" runat="server" ToolTip="Cancel"
                                                        Text="Cancel" Width="90px">
                                                    </telerik:RadButton>

                                                </td>
                                                <td style="width: 15%" align="Center">
                                                    <telerik:RadButton ID="rbUndoApprove" runat="server" ToolTip="Undo Approval"
                                                        Visible="true" TabIndex="6" Text="Undo Approval" Width="200px">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbUndo" runat="server" CommandName="Undo" ToolTip="Undo"
                                                        Text="Undo" Visible="false" OnClientClicked="rbUndo_OnClientClicked" Width="100px">
                                                    </telerik:RadButton>

                                                    <telerik:RadButton ID="rbUndoCancel" Visible="false" runat="server" ToolTip="Cancel"
                                                        Text="Cancel" Width="100px">
                                                    </telerik:RadButton>
                                                </td>

                                            </tr>
                                            <tr align="Middle">
                                                <td class="eft_error_msg" style="width: 25%;" align="middle">
                                                    <asp:RequiredFieldValidator ID="rfvPaymentDate" runat="server" ControlToValidate="rdpPaymentDate"
                                                        Display="Dynamic" ErrorMessage="Please enter Date" ForeColor="Red" ValidationGroup="vgCreatePayment"></asp:RequiredFieldValidator>
                                                </td>
                                                <td class="eft_des_error" style="width: 29%;" align="middle">
                                                    <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDesc"
                                                        Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgCreatePayment"></asp:RequiredFieldValidator>
                                                </td>
                                                <td style="width: 5%;" align="Center"></td>
                                                <td style="width: 25%;" align="Center"></td>
                                                <td style="width: 25%;" align="Center"></td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </fieldset>
                        <br />
                        <table id="tbLeftTotal" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td style="padding-left:30px">
                                    <asp:Label ID="lblTotal" runat="server" Text="Current Listed Amount:"></asp:Label>
                                    <asp:Label ID="lblAmount" runat="server" Width="60px" ForeColor="#0011ff"></asp:Label>
                                </td>

                                <td  colspan="3">
                                    <asp:Label ID="lblAllEFTTotal" runat="server" Text="All EFT Amount:"></asp:Label>
                                    <asp:Label ID="lblAllEFTAmount" runat="server" Width="60px" ForeColor="red"></asp:Label>
                                </td>
                            </tr>
                        </table>
                        <table id="tblEFTDetails" class="hide_section" runat="server" width="100%" style="table-layout: fixed">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgEFTPayments" runat="server" AutoGenerateColumns="false" PagerStyle-PageButtonCount="5"
                                        AllowPaging="true" PageSize="10" PagerStyle-AlwaysVisible="true" Width="100%" AllowFilteringByColumn="false"
                                        HeaderStyle-Font-Bold="true" ShowStatusBar="false" AllowSorting="true" EnableLinqExpressions="false" AllowMultiRowSelection="true">
                                        <PagerStyle CssClass="custome_page" Mode="NextPrevNumericAndAdvanced" />
                                        <GroupingSettings CaseSensitive="false" />
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                                            <Selecting UseClientSelectColumnOnly="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="OnGridCreated" OnRowClick="rgEFTPayments_OnRowClick" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="chk_reg_id, prov_amt,iss_acc_num,bnk_acc_id" DataKeyNames="chk_reg_id" AllowSorting="true" CommandItemDisplay="Top"
                                            AllowMultiColumnSorting="true">
                                            <CommandItemSettings AddNewRecordText="" />
                                            <CommandItemTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td align="left">
                                                            <asp:Label ID="lblCEFTPayments" runat="server" Text="EFT Payments"></asp:Label>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                CommandName="ShowFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    No records to display.
                                                </div>
                                            </NoRecordsTemplate>
                                            <ColumnGroups>
                                                <telerik:GridColumnGroup HeaderText="Recipient" Name="Recipient" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                                </telerik:GridColumnGroup>
                                                <telerik:GridColumnGroup HeaderText="Issuer" Name="Issuer" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                                </telerik:GridColumnGroup>
                                            </ColumnGroups>
                                            <Columns>
                                                <telerik:GridClientSelectColumn UniqueName="selColumn" Visible="false" Display="false">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Font-Bold="true" Width="20px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="20px" />
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                    AllowFiltering="false" AllowSorting="false">
                                                    <ItemTemplate>
                                                        <telerik:RadButton ID="rbDetails" runat="server" Text="Details" AutoPostBack="false"
                                                            Style="text-align: left" Width="60px" OnClientClicked="rbDetails_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </ItemTemplate>
                                                    <HeaderStyle Width="60px"></HeaderStyle>
                                                    <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Middle" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="chk_reg_id" FilterControlWidth="68%" AutoPostBackOnFilter="true"
                                                    AllowFiltering="true" FilterControlAltText="Filter chk_reg_id column" HeaderText="Payment#"
                                                    SortExpression="chk_reg_id" DataField="chk_reg_id">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblchkregid" runat="server" Text='<%# Eval("chk_reg_id") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Middle" />
                                                    <ItemStyle HorizontalAlign="Right" Width="50px" VerticalAlign="Middle" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="appr_req_dtls_id" FilterControlWidth="68%" AutoPostBackOnFilter="true"
                                                    AllowFiltering="true" FilterControlAltText="Filter appr_req_dtls_id column" HeaderText="App#"
                                                    SortExpression="appr_req_dtls_id" DataField="appr_req_dtls_id">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblappreqid" runat="server" Text='<%# Eval("appr_req_dtls_id") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Middle" />
                                                    <ItemStyle HorizontalAlign="Right" Width="50px" VerticalAlign="Middle" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="approved_by" FilterControlWidth="68%" AutoPostBackOnFilter="true"
                                                    AllowFiltering="true" FilterControlAltText="Filter approved_by column" HeaderText="Approved By"
                                                    SortExpression="approved_by" DataField="approved_by">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblrequestedby" runat="server" Text='<%# Eval("approved_by") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Middle" />
                                                    <ItemStyle HorizontalAlign="Left" Width="50px" VerticalAlign="Middle" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="approved_date" FilterControlWidth="68%" AutoPostBackOnFilter="true"
                                                    AllowFiltering="true" FilterControlAltText="Filter approved_date column" HeaderText="Appr DateTime"
                                                    SortExpression="approved_date" DataField="approved_date">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblrequestdatetime" runat="server" Text='<%# Eval("approved_date") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Middle" />
                                                    <ItemStyle HorizontalAlign="Left" Width="50px" VerticalAlign="Middle" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="iss_grp_id" FilterControlWidth="58%" AutoPostBackOnFilter="true" HeaderText="Group#"
                                                    FilterControlAltText="Filter iss_grp_id column" SortExpression="iss_grp_id" DataField="iss_grp_id"
                                                    ColumnGroupName="Issuer">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblGrpID" runat="server" Text='<%# Eval("iss_grp_id") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="40px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="iss_bnk_name" FilterControlWidth="85%" AutoPostBackOnFilter="true" HeaderText="Bank Name"
                                                    FilterControlAltText="Filter iss_bnk_name column" SortExpression="iss_bnk_name" DataField="iss_bnk_name"
                                                    ColumnGroupName="Issuer">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblBankAcc" runat="server" Text='<%# Eval("iss_bnk_name") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="iss_acc_num" FilterControlWidth="67%" AutoPostBackOnFilter="true" HeaderText="Account#" FilterControlAltText="Filter iss_acc_num column" SortExpression="iss_acc_num" DataField="iss_acc_num"
                                                    ColumnGroupName="Issuer">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblIssAcc" runat="server" Text='<%# Eval("iss_acc_num") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="65px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Right" Width="50px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="prov_amt" DataType="System.Decimal" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="68%" FilterControlAltText="Filter prov_amt column" HeaderText="Amount" SortExpression="prov_amt" DataField="prov_amt">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Middle" />
                                                    <ItemStyle HorizontalAlign="Right" Width="50px" VerticalAlign="Top" />
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAmtCharged" runat="server" SkinID="NoBold" Width="68px" Text='<%# String.Format("{0:n2}", Eval("prov_amt")) %>'></asp:Label>
                                                    </ItemTemplate>
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="prov_tin" HeaderText="SSN/TIN" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="67%" FilterControlAltText="Filter prov_tin column" SortExpression="prov_tin" DataField="prov_tin"
                                                    ColumnGroupName="Recipient">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblssn" runat="server" Text='<%# Eval("prov_tin") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Right" Width="50px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="prov_name" HeaderText="Name" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="89%" FilterControlAltText="Filter prov_name column" SortExpression="prov_name" DataField="prov_name"
                                                    ColumnGroupName="Recipient">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblFirstName" runat="server" Text='<%# Eval("prov_name") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="150px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="prov_bnk_name" FilterControlWidth="85%" AutoPostBackOnFilter="true" HeaderText="Bank Name" FilterControlAltText="Filter prov_bnk_name column" SortExpression="prov_bnk_name" DataField="prov_bnk_name"
                                                    ColumnGroupName="Recipient">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblBankAccName" runat="server" Text='<%# Eval("prov_bnk_name") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="prov_acc_num" FilterControlWidth="67%" AutoPostBackOnFilter="true" HeaderText="Account#" FilterControlAltText="Filter prov_acc_num column" SortExpression="prov_acc_num" DataField="prov_acc_num"
                                                    ColumnGroupName="Recipient">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAccNum" runat="server" Text='<%# Eval("prov_acc_num") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Right" Width="50px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn UniqueName="creation_date" FilterControlWidth="68%" AutoPostBackOnFilter="true" HeaderText="Creation Date" FilterControlAltText="Filter creation_date column" SortExpression="creation_date" DataField="creation_date"
                                                    ColumnGroupName="Recipient">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCreationDate" runat="server" Text='<%# Eval("creation_date", "{0:MM-dd-yyyy}") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                                    <ItemStyle HorizontalAlign="Left" Width="50px" VerticalAlign="Top" />
                                                </telerik:GridTemplateColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>

                        </table>                        
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadWindow ID="rwDetails" runat="server" Modal="true" Title="Details" Behaviors="Move,Close"
                                        Width="655px" Height="250px" VisibleStatusbar="false" OnClientShow="rwDetails_OnClientShow">
                                        <ContentTemplate>
                                            <table id="tblDetails" runat="server" width="100%" style="table-layout: fixed;">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgEFTDetails" runat="server"
                                                            AllowSorting="false" Width="630px">
                                                            <ClientSettings>
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <ClientEvents OnGridCreated="OnGridCreated" OnCommand="rgDetails_oncommand" />
                                                            </ClientSettings>
                                                            <MasterTableView ClientDataKeyNames="ChkRegId,AmountPaid" TableLayout="Fixed" DataKeyNames="ChkRegId,AmountPaid" AutoGenerateColumns="false">
                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" />
                                                                <ItemStyle VerticalAlign="Top" />
                                                                <NoRecordsTemplate>
                                                                    <div style="text-align: center">
                                                                        There are no records to display
                                                                    </div>
                                                                </NoRecordsTemplate>
                                                                <Columns>
                                                                    <telerik:GridBoundColumn HeaderText="Claim Ref#" DataField="ClaimRef"
                                                                        HeaderStyle-Width="30px" ItemStyle-Width="30px">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Amount" DataType="System.Decimal" DataFormatString="{0:n2}" DataField="AmountPaid"
                                                                        HeaderStyle-Width="40px" ItemStyle-Width="30px">
                                                                        <ItemStyle HorizontalAlign="Right" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="Patient Name " UniqueName="PatName" DataField="PatName"
                                                                        HeaderStyle-Width="60px" ItemStyle-Width="30px">
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn HeaderText="MemberID" UniqueName="MemberId" DataField="MemberId"
                                                                        HeaderStyle-Width="30px" ItemStyle-Width="30px">
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:HiddenField ID="hfSelDate" runat="server" />
                                                        <asp:HiddenField ID="hfDate" runat="server" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </ContentTemplate>
                                    </telerik:RadWindow>
                                </td>
                            </tr>
                        </table>                       
                        <asp:HiddenField ID="hfBatID" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
