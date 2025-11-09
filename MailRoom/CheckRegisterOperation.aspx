<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CheckRegisterOperation.aspx.vb"
    Inherits="MailRoom_CheckRegisterOperation" %>

<%@ Register Src="~/Tools/ucCheckBatch.ascx" TagName="ucCheckBatch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCheckRegister" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmChkRegister" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadScriptBlock ID="rsbChkRegister" runat="server">
                <script language="javascript" type="text/javascript">

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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


                    function rcbBatch_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("batch_name"));
                        }
                    }

                    function rcbBatch_OnClientTextChange(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbDesc.ClientID %>").set_value("");
                        }
                    }

                    function rcbBatch_DropDownOpening(sender, args) {
                        if ($find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                            alert("Please save or cancel the changes");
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

                    function rgChkRegister_OnGridCreated(sender, args) {
                        var browserWinHeight;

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

                    function RestrictEnterKey(sender, args) {
                        if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                            args.set_cancel(true);
                        }
                    }

                    function chkBankAccount() {
                        var ConfirmMessage = document.getElementById("<%= hfChkBnkMsg.ClientID %>").value;
                        var ReissueBnkId = document.getElementById("<%= hfReissueBnkId.ClientID %>").value;
                        if (confirm(ConfirmMessage)) {
                            PageMethods.chkReissue(document.getElementById("<%= hfChkRegID.ClientID %>").value, ReissueBnkId, getVoidIssueSuccess, getVoidIssueFailure);
                        }
                    }

                    function getVoidIssueSuccess(result) {
                        if (result != "") {
                            alert(result);
                            return false;
                        }
                        else {
                            alert("Check Operation Completed");
                            $find("<%=rbGetChecks.ClientID%>").click();
                            return false;
                        }
                    }

                    function getVoidIssueFailure(result) {
                        alert(result.get_message());
                    }


                    function rbProcess_OnClientClicking(sender, args) {
                        if ($find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {

                            var l_Chk_reg_id = $find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("chk_reg_id");
                            var l_Action = $find("<%= rcbCheck.ClientID %>").get_value();

                            document.getElementById("<%= hfChkRegID.ClientID %>").value = l_Chk_reg_id;

                            if (l_Action == "Void-Reprocess") {
                                PageMethods.GetClaimCount(document.getElementById("<%= hfChkRegID.ClientID %>").value, ClaimClaimSuccess, ClaimCountFailure);
                                args.set_cancel(true);
                            }
                        }
                        else {
                            alert("Please select a item");
                            args.set_cancel(true);
                        }

                        function ClaimClaimSuccess(result) {
                            if (result != "ERROR") {
                                if (confirm("This will cancel " + result + " claim. Do you want to quit? ")) {
                                    args.set_cancel(true);
                                }
                                else {
                                    document.getElementById("<%= btnConfirm.ClientID %>").click();
                                }
                            }
                            else {
                                alert(result);
                            }
                        }

                        function ClaimCountFailure(result) {
                            alert(result.get_message());
                        }

                    }

                    function cvChecks_ClientValidationFunction(sender, args) {
                        var rcbBatch = $find(sender.id.replace("cvChecks", "ucCheckBatch_rcbBatch"));
                        if (rcbBatch.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rgChkRegister_OnRowSelected(sender, args) {
                        document.getElementById("<%= hfPtyID.ClientID %>").value = args.getDataKeyValue("pty_id");
                        document.getElementById("<%= hfChkStatusID.ClientID %>").value = $find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("chk_status_id");
                        document.getElementById("<%= hfChkRegID.ClientID %>").value = $find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("chk_reg_id");
                        document.getElementById("<%= hfChkVoidDate.ClientID %>").value = $find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("chk_void_date");

                        var ChkVoidDate = document.getElementById("<%= hfChkVoidDate.ClientID %>").value;

                        if (ChkVoidDate != "") {
                            alert("This Check has already been voided.");
                            return false;
                        }
                    }

                    function rgChkRegister_OnCommand(sender, args) {
                        if (args.get_commandName() == "Edit") {
                            document.getElementById("<%= hfChkRegID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("chk_reg_id")
                        }
                        else if (args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            if ($find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rbGetChecks_OnClientClicking(sender, args) {
                        if ($find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                    function rbDetails_OnClientClicking(sender, args) {
                        if ($find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            PageMethods.GetDetails(DetailSuccess, DetailsFailure)
                            args.set_cancel(true);
                        }
                        else {
                            alert("Please select a item");
                            args.set_cancel(true);
                        }

                        function DetailSuccess(result) {
                            var hfChkStatusID = $find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("chk_status_id");;

                            if (hfChkStatusID != "ERROR") {
                                if ((hfChkStatusID == result.split("|")[0]) || (hfChkStatusID == result.split("|")[1])) {
                                    alert("Warning : This check has not been issued yet. No details available.");
                                }
                                else {
                                    document.getElementById("<%= btnDetails.ClientID %>").click();
                                }
                            }
                        }

                        function DetailsFailure(result) {
                            alert(result.get_message());
                        }
                    }

                </script>
            </telerik:RadScriptBlock>
            <telerik:RadAjaxLoadingPanel ID="ralpCheckRegister" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramChkRegister" runat="server">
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
                    <telerik:AjaxSetting AjaxControlID="btnDetails">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblChkBatch" LoadingPanelID="ralpCheckRegister" />
                            <telerik:AjaxUpdatedControl ControlID="tblDetails" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="btnConfirm">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblChkBatch" LoadingPanelID="ralpCheckRegister" />
                            <telerik:AjaxUpdatedControl ControlID="tblDetails" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <table id="tblChkBatch" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <table id="tblChkOpration" runat="server" width="100%">
                            <tr>
                                <td valign="top" style="width: 80px; white-space: nowrap">
                                    <asp:Label ID="lblChkBatch" runat="server" Text="Check Batch"></asp:Label>
                                </td>
                                <td valign="top" style="width: 170px">
                                    <UC:ucCheckBatch ID="ucCheckBatch" runat="server" />
                                    <asp:Label ID="lblRfvCheck" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:TextBox ID="txtCommGrpIDHidden" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>
                                    <asp:CustomValidator ID="cvChecks" runat="server" ControlToValidate="txtCommGrpIDHidden"
                                        Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select Check Batch"
                                        ValidationGroup="vgChecks" ClientValidationFunction="cvChecks_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbDesc" runat="server" Width="346px" ReadOnly="true" TabIndex="2"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tblChk" runat="server" width="100%">
                            <tr>
                                <td valign="top" style="width: 80px; white-space: nowrap">
                                    <asp:Label ID="lblChkNo" runat="server" Text="Check No."></asp:Label>
                                </td>
                                <td valign="top" style="width: 170px">
                                    <telerik:RadTextBox ID="rtbCheck" runat="server" Width="119px" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                                <td valign="top" style="width: 75px; white-space: nowrap">
                                    <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                                </td>
                                <td valign="top" style="width: 125px">
                                    <telerik:RadDatePicker ID="rdpFromDate" BorderColor="Black" runat="server" Culture="en-US"
                                        Width="100px" MaxDate="01-01-3000" MinDate="01-01-1800">
                                        <DateInput ID="diExpDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" TabIndex="4">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td valign="top" style="width: 60px; white-space: nowrap">
                                    <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                                </td>
                                <td valign="top" style="width: 150px">
                                    <telerik:RadDatePicker ID="rdpToDate" BorderColor="Black" runat="server" Culture="en-US"
                                        Width="100px" MaxDate="01-01-3000" MinDate="01-01-1800">
                                        <DateInput ID="diTodate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            DisplayDateFormat="MM-dd-yyyy" TabIndex="5">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <br />
                                    <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                        ForeColor="Red" Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpFromDate"
                                        ErrorMessage="To date should be greater than From date" ValidationGroup="vgChecks"></asp:CompareValidator>
                                </td>
                                <td valign="top">
                                    <telerik:RadButton ID="rbGetChecks" runat="server" Text="Get Checks" TabIndex="6"
                                        ValidationGroup="vgChecks" OnClientClicking="rbGetChecks_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgChkRegister" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                            AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="100">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                <ClientEvents OnGridCreated="rgChkRegister_OnGridCreated" OnRowSelected="rgChkRegister_OnRowSelected"
                                    OnCommand="rgChkRegister_OnCommand" />
                                <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="chk_reg_id, pty_id, chk_status_id, chk_bat_id, chk_void_date,bnk_acc_id"
                                DataKeyNames="chk_reg_id, pty_id, chk_status_id, chk_bat_id, chk_void_date, bnk_acc_id"
                                EditMode="InPlace">
                                <NoRecordsTemplate>
                                    No records to display
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridClientSelectColumn UniqueName="SelColumn" CommandName="RowClick">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter ChkEditColumn column"
                                        InsertText="Save" UpdateText="Update" UniqueName="ChkEditColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="fid_ssn" DataType="System.Int32" FilterControlAltText="Filter fid_ssn column"
                                        HeaderText="TIN/SSN" SortExpression="fid_ssn" UniqueName="fid_ssn">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblSSN" runat="server" SkinID="NoBold" Text='<%# Eval("fid_ssn") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblSSN" runat="server" SkinID="NoBold" Text='<%# Eval("fid_ssn") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="member_id" DataType="System.Int32" FilterControlAltText="Filter member_id column"
                                        HeaderText="Member ID" SortExpression="member_id" UniqueName="member_id">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblMemberID" runat="server" SkinID="NoBold" Text='<%# Eval("member_id") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMemberID" runat="server" SkinID="NoBold" Text='<%# Eval("member_id") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="receipient_name" FilterControlAltText="Filter receipient_name column"
                                        HeaderText="Recipient Name" SortExpression="receipient_name" UniqueName="receipient_name">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblReceipntName" runat="server" SkinID="NoBold" Text='<%# Eval("receipient_name") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblReceipntName" runat="server" SkinID="NoBold" Text='<%# Eval("receipient_name") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="chk_date" DataType="System.DateTime" FilterControlAltText="Filter chk_date column"
                                        HeaderText="Check Date" SortExpression="chk_date" UniqueName="chk_date">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblChkDate" runat="server" SkinID="NoBold" Text='<%# Eval("chk_date") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblChkDate" runat="server" SkinID="NoBold" Text='<%# Eval("chk_date") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="120px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="chk_number" DataType="System.Decimal" FilterControlAltText="Filter chk_number column"
                                        HeaderText="Check No" SortExpression="chk_number" UniqueName="chk_number">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblChkNum" runat="server" SkinID="NoBold" Text='<%# Eval("chk_number") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblChkNum" runat="server" SkinID="NoBold" Text='<%# Eval("chk_number") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="chk_void_date" DataType="System.DateTime"
                                        FilterControlAltText="Filter chk_void_date column" HeaderText="Void Date" SortExpression="chk_void_date"
                                        UniqueName="chk_void_date">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblVoidDate" runat="server" SkinID="NoBold" Text='<%# Eval("chk_void_date") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblVoidDate" runat="server" SkinID="NoBold" Text='<%# Eval("chk_void_date") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="120px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="120px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="amount_chk" DataType="System.Decimal" FilterControlAltText="Filter amount_chk column"
                                        HeaderText="Check Amount" SortExpression="amount_chk" UniqueName="AMOUNT_CHK">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblChkAmt" runat="server" SkinID="NoBold" Text='<%# Eval("amount_chk", "{0:n2}") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblChkAmt" runat="server" SkinID="NoBold" Text='<%# Eval("amount_chk", "{0:n2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="110px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="110px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="amount_dep" DataType="System.Decimal" FilterControlAltText="Filter amount_dep column"
                                        HeaderText="Deposit Amount" SortExpression="amount_dep" UniqueName="amount_dep">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblDepAmt" runat="server" SkinID="NoBold" Text='<%# Eval("amount_dep", "{0:n2}") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDepAmt" runat="server" SkinID="NoBold" Text='<%# Eval("amount_dep", "{0:n2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="110px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="amount_void" DataType="System.Decimal" FilterControlAltText="Filter amount_void column"
                                        HeaderText="Amount Voided" SortExpression="amount_void" UniqueName="amount_void">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblVoidAmt" runat="server" SkinID="NoBold" Text='<%# Eval("amount_void", "{0:n2}") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblVoidAmt" runat="server" SkinID="NoBold" Text='<%# Eval("amount_void", "{0:n2}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="110px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="110px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="chk_reg_type" FilterControlAltText="Filter chk_reg_type column"
                                        HeaderText="Check Type" SortExpression="chk_reg_type" UniqueName="chk_reg_type">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblRegType" runat="server" SkinID="NoBold" Text='<%# Eval("chk_reg_type") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRegType" runat="server" SkinID="NoBold" Text='<%# Eval("chk_reg_type") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="110px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="110px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="chk_status" DataType="System.Int32" FilterControlAltText="Filter chk_status column"
                                        HeaderText="Status" SortExpression="chk_status" UniqueName="chk_status">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblStatus" runat="server" SkinID="NoBold" Text='<%# Eval("chk_status") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblStatus" runat="server" SkinID="NoBold" Text='<%# Eval("chk_status") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="120px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="chk_bat_id" DataType="System.Int32" FilterControlAltText="Filter chk_bat_id column"
                                        HeaderText="Check Batch" SortExpression="chk_bat_id" UniqueName="chk_bat_id">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblChk" runat="server" SkinID="NoBold" Text='<%# Eval("chk_bat_id") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblChk" runat="server" SkinID="NoBold" Text='<%# Eval("chk_bat_id") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="100px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="memo" FilterControlAltText="Filter memo column"
                                        HeaderText="Memo" SortExpression="memo" UniqueName="memo">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" Text='<%# Bind("memo") %>' MaxLength="80"
                                                Width="95%" TabIndex="51" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMemo" runat="server" SkinID="NoBold" Text='<%# Eval("memo") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="350px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:SqlDataSource ID="sdsCheckRegister" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT
                                              cs.chk_status_id
                                            , cr.chk_reg_id  
                                            , p.pty_id
                                            , p.fid_ssn                                                fid_ssn        
                                            , p.member_id                                              member_id        
                                            , pty_pkg.get_pty_name(p.pty_id)                           receipient_name
                                            , TO_CHAR(cr.chk_date, 'MM-DD-RRRR')                       chk_date             
                                            , cr.chk_number                                            chk_number
                                            , TO_CHAR(cr.chk_void_date, 'MM-DD-RRRR')                  chk_void_date
                                            , TRIM(TO_CHAR(cr.amount_chk, '9,999,999.99'))             amount_chk
                                            , TRIM(TO_CHAR(cr.amount_dep, '9,999,999.99'))             amount_dep
                                            , TRIM(TO_CHAR(cr.amount_void, '9,999,999.99'))            amount_void
                                            , cr.chk_reg_type                                          chk_reg_type
                                            , cs.chk_status                                            chk_status
                                            , cr.chk_bat_id                                            chk_bat_id
                                            , cr.bnk_acc_id                                            bnk_acc_id
                                            , cr.memo                                                  memo
                                    FROM 
                                            check_register       cr
                                            JOIN parties          p  ON (p.pty_id = cr.pty_id)
                                            JOIN check_status    cs  ON (cs.chk_status_id = cr.chk_status_id)
                                             "></asp:SqlDataSource>
                    </td>
                </tr>
                <tr align="right">
                    <td>
                        <telerik:RadButton ID="rbDetails" runat="server" Text="Details" AutoPostBack="false"
                            OnClientClicking="rbDetails_OnClientClicking" Style="text-align: left" Width="60px">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tblAction" runat="server" width="100%">
                            <tr>
                                <td style="width: 64%"></td>
                                <td style="width: 5%">
                                    <asp:Label ID="lblAction" runat="server" Text="Action"></asp:Label>
                                </td>
                                <td style="width: 10%">
                                    <telerik:RadComboBox ID="rcbCheck" runat="server" Width="350px" MarkFirstMatch="true"
                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="Void current check and issue a new check number" Value="Void-Replace" />
                                            <telerik:RadComboBoxItem Text="Void current check, cancel claims, create reprocess claims"
                                                Value="Void-Reprocess" />
                                            <telerik:RadComboBoxItem Text="Void current check and cancel the claims" Value="Void-Cancel" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                                <td align="right">
                                    <telerik:RadButton ID="rbProcess" runat="server" Text="Process" AutoPostBack="true"
                                        OnClientClicking="rbProcess_OnClientClicking" Width="60px">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <table id="tblDetails" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwCheckDetails" runat="server" Modal="true" VisibleStatusbar="false"
                            Title="Check Details" VisibleOnPageLoad="false" Behaviors="Move, Close" Width="800px"
                            Height="400px">
                            <ContentTemplate>
                                <table id="tblChkDetails" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadDataForm ID="rdfCheckDetails" runat="server" ResolvedRenderMode="Classic"
                                                DataSourceID="sdsCheckDetails" DataKeyNames="CHK_REG_ID" DataSourceCount="0">
                                                <ValidationSettings CommandsToValidate="PerformInsert, Update" ValidationGroup="vgCheckDetails" />
                                                <EmptyDataTemplate>
                                                    <table id="tblChkDetails" runat="server" width="100%">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblBnkCode" runat="server" Text="Bank Code"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbBankCode" runat="server" ReadOnly="true" Width="100px"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbBankDesc" runat="server" ReadOnly="true" Width="230px"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblChkNum" runat="server" Text="Chk Num"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadNumericTextBox ID="rtbLastChkNo" runat="server" MaxLength="20" BorderColor="Black"
                                                                    NumberFormat-DecimalDigits="0" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadNumericTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFormTyp" runat="server" Text="Form Type"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbFormType" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblCheckStatus" runat="server" Text="Check Status"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbCheckStatus" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblAmount" runat="server" Text="$ Amount"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadNumericTextBox ID="rntbAmount" runat="server" MaxLength="20" BorderColor="Black"
                                                                    NumberFormat-DecimalDigits="0" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    <NegativeStyle Resize="None" />
                                                                    <NumberFormat DecimalDigits="2" />
                                                                </telerik:RadNumericTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblVoidDate" runat="server" Text="Void Date"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpVoidDate" BorderColor="Black" runat="server" Culture="en-US"
                                                                    DateInput-ReadOnly="true" Width="100px" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                    DatePopupButton-Visible="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    <DateInput ID="diVoidDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCheckkDate" runat="server" Text="Chk Date"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpChkDate" BorderColor="Black" runat="server" Culture="en-US"
                                                                    DatePopupButton-Visible="false" Width="100px" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" DateInput-ReadOnly="true">
                                                                    <DateInput ID="diChkDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblBatchID" runat="server" Text="Batch ID"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbBatch" runat="server" ReadOnly="true">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbGroup" runat="server" ReadOnly="true">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbGrpName" runat="server">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblLocation" runat="server" Text="Reporting Location"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbLocation" runat="server" ReadOnly="true">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblSSn" runat="server" Text="SSN/TIN"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbSsn" runat="server" ReadOnly="true">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbMemberID" runat="server" ReadOnly="true">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblRecipient" runat="server" Text="Recipient"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbRecpnt" runat="server" ReadOnly="true">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbAddress" runat="server" ReadOnly="true">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblClmCount" runat="server" Text="Total Claim Count"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbCount" runat="server" ReadOnly="true">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbMemo" runat="server" ReadOnly="true">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </EmptyDataTemplate>
                                                <EditItemTemplate>
                                                    <table id="tblChkDetails" runat="server" width="100%">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblBnkCode" runat="server" Text="Bank Code"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbBankCode" runat="server" ReadOnly="true" Width="100px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    Text='<%# Bind("bnk_acc_code") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbBankDesc" runat="server" ReadOnly="true" Width="250px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    Text='<%# Bind("description") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblChkNum" runat="server" Text="Chk Num"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadNumericTextBox ID="rtbLastChkNo" runat="server" Text='<%# Bind("chk_number") %>'
                                                                    Style="text-align: right" Width="100px" MaxLength="20" NumberFormat-DecimalDigits="0"
                                                                    ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    <NegativeStyle Resize="None" />
                                                                    <NumberFormat GroupSeparator="" />
                                                                </telerik:RadNumericTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFormTyp" runat="server" Text="Form Type"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbFormType" runat="server" ReadOnly="true" Text='<%# Bind("frm_typ_code") %>'
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblCheckStatus" runat="server" Text="Check Status"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbCheckStatus" runat="server" ReadOnly="true" Text='<%# Bind("chk_status") %>'
                                                                    Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblAmount" runat="server" Text="$ Amount"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadNumericTextBox ID="rntbAmount" runat="server" Text='<%# Bind("amount_chk") %>'
                                                                    ReadOnly="true" Style="text-align: right" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    NumberFormat-DecimalDigits="0" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    <NegativeStyle Resize="None" />
                                                                    <NumberFormat DecimalDigits="2" />
                                                                </telerik:RadNumericTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblVoidDate" runat="server" Text="Void Date"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpVoidDate" BorderColor="Black" runat="server" Culture="en-US"
                                                                    DateInput-ReadOnly="true" Width="100px" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("chk_void_date", "{0:MM-dd-yyyy}") %>'
                                                                    MinDate="01-01-1800" ClientEvents-OnKeyPress="RestrictEnterKey" DatePopupButton-Visible="false">
                                                                    <DateInput ID="diVoidDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCheckkDate" runat="server" Text="Chk Date"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="rdpChkDate" BorderColor="Black" runat="server" Culture="en-US"
                                                                    AutoPostBack="false" DateInput-ReadOnly="true" Width="100px" MaxDate="01-01-3000"
                                                                    DbSelectedDate='<%# Bind("chk_date", "{0:MM-dd-yyyy}") %>' MinDate="01-01-1800"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" DatePopupButton-Visible="false">
                                                                    <DateInput ID="diChkDate" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                        DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblBatchID" runat="server" Text="Batch ID"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbBatch" Style="text-align: right" runat="server" Width="100px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    ReadOnly="true" Text='<%# Bind("chk_bat_id") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbGroup" runat="server" ReadOnly="true" Text='<%# Bind("grp_num") %>'
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbGrpName" runat="server" Text='<%# Bind("name") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="250px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblLocation" runat="server" Text="Reporting Location"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbLocation" runat="server" ReadOnly="true" Text='<%# Bind("rep_loc_code") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblSSn" runat="server" Text="SSN/TIN"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbSSN" runat="server" ReadOnly="true" Text='<%# Bind("fid_ssn") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbMemberID" runat="server" ReadOnly="true" Text='<%# Bind("member_id") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblRecipient" runat="server" Text="Recipient"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbRecpnt" runat="server" ReadOnly="true" Text='<%# Bind("recipient_name") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbAddress" runat="server" ReadOnly="true" Width="300px"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    Text='<%# Bind("address") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblClmCount" runat="server" Text="Total Claim Count"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbCount" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    Width="100px" onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Bind("claim_count") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbMemo" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                    Width="250px" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Text='<%# Bind("memo") %>'>
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                </ItemTemplate>
                                            </telerik:RadDataForm>
                                            <asp:SqlDataSource ID="sdsCheckDetails" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
                                                            DISTINCT     
                                                                  cg.chk_reg_id
                                                                , ba.bnk_acc_code                                       bnk_acc_code
                                                                , ba.description          			                    description
                                                                , cg.chk_number                                         chk_number
                                                                , cs.chk_status 			                            chk_status 
                                                                , TRIM(TO_CHAR(NVL(cg.amount_chk, 0), '9,999,999.99'))  amount_chk
                                                                , TO_CHAR(cg.chk_void_date, 'MM-DD-RRRR') 	            chk_void_date
                                                                , TO_CHAR(cg.chk_date, 'MM-DD-RRRR')                    chk_date
                                                                , cg.chk_bat_id    				                        chk_bat_id  
                                                                , p.fid_ssn 			                                fid_ssn
                                                                , p.member_id 			                                member_id
                                                                , pty_pkg.get_pty_name(p.pty_id)                        recipient_name
                                                                , cg.memo    			                                memo
                                                                , cf.frm_typ_code                                       frm_typ_code    
                                                                , r.rep_loc_code                                        rep_loc_code
                                                                , clm_pkg.get_address(p.add_id)                         address
                                                                , g.grp_num                                             grp_num
                                                                , g.name                                                name
                                                                , chk_pkg.get_clm_count(cg.chk_reg_id)                  claim_count
                                                         FROM
                                                                check_register                   cg 
                                                                JOIN check_reg_payment_details   crpd ON (crpd.chk_reg_id = cg.chk_reg_id)
                                                                JOIN claim_details               cd   ON (crpd.clm_det_id = cd.clm_det_id)
                                                                JOIN claim_hdrs                  ch   ON (ch.clm_hdr_id = cd.clm_hdr_id)
                                                                JOIN claim_form_types            cf   ON (cf.frm_typ_id = ch.frm_typ_id)  
                                                                JOIN claim_detail_payments       cdp  ON (cdp.cdp_id = crpd.cdp_id)
                                                                JOIN payments                    p    ON (p.pym_id = cdp.pym_id)                                                                               
                                                                JOIN reporting_locations         r    ON (r.rep_loc_id = cd.rep_loc_id)
                                                                JOIN groups                      g    ON (g.grp_id = crpd.grp_id)
                                                                LEFT JOIN bank_accounts               ba   ON (ba.bnk_acc_id = cg.bnk_acc_id)
                                                                JOIN check_status                cs   ON (cs.chk_status_id = cg.chk_status_id)
                                                                JOIN parties                     p    ON (p.pty_id = cg.pty_id)   
                                                                JOIN claim_form_types            cf   ON (ch.frm_typ_id = cf.frm_typ_id)
                                                         WHERE
                                                                cg.chk_reg_id = :P_CHK_REG_ID">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfChkRegID" Name="P_CHK_REG_ID" PropertyName="Value"
                                                        DefaultValue="0" DbType="Int32" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                        <td>
                                            <asp:HiddenField ID="hfChkRegID" runat="server" />
                                            <asp:HiddenField ID="hfChkStatusID" runat="server" />
                                            <asp:HiddenField ID="hfPtyID" runat="server" />
                                            <asp:HiddenField ID="hfChkVoidDate" runat="server" />
                                            <asp:HiddenField ID="hfChkBnkMsg" runat="server" />
                                            <asp:HiddenField ID="hfReissueBnkId" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                    <td>
                        <asp:SqlDataSource ID="sdsEmpty" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT 
                                               cr.chk_number                                chk_number 
                                        FROM
                                              check_register cr
                                        WHERE 
                                            chk_reg_id = :P_CHK_REG_ID">
                            <SelectParameters>
                                <asp:Parameter Name="P_CHK_REG_ID" DbType="Int32" DefaultValue="0" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                    <td>
                        <asp:Button ID="btnConfirm" runat="server" Style="visibility: hidden" />
                        <asp:Button ID="btnDetails" runat="server" Style="visibility: hidden" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
