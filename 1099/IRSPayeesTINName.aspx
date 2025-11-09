<%@ Page Language="VB" AutoEventWireup="false" CodeFile="IRSPayeesTINName.aspx.vb"
    Inherits="_1099_IRSPayeesTINName" %>

<%@ Register Src="~/Tools/ucIRSPayees.ascx" TagName="ucIRSPayees" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpIRSPayeesTIN" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmIRSPayeesTIN" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramIRSPayeesTIN" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblIRSPayeesTIN">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblIRSPayeesTIN" LoadingPanelID="ralpIRSPayeesTIN" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="IRSPayeesAddress" runat="server">
            <script type="text/javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function ibSearchPayee_OnClientClick(sender) {
                    ucIRSPayeeSearch();
                    return false;
                }

                function ucIRSPayeeSearchReturn(IRSPayeeID, TIN, Year, FirstName, SecondName, Address, ECSAddress, City, State, Zip, Phone, AccNum) {
                    document.getElementById("<%= hfIRSPayeeID.ClientID %>").value = IRSPayeeID;
                    $find("<%= rbRebind.ClientID %>").click();
                }


                function rbUpdate_OnClientClicking(sender, args) {
                    if (Page_ClientValidate("vgIRSPayeesTIN") == false) {
                        Page_BlockSubmit = false;
                        return false;
                    }

                    if (document.getElementById("<%= hfIRSPayeeID.ClientID %>").value == "") {
                        alert("No Changes to save")
                    } else {
                        ws1099.CheckPrinted1099(document.getElementById("<%= hfIRSPayeeID.ClientID %>").value,
                        function CheckPrinted1099Success(result) {
                            if (result.split("|")[0] == "SUCCESS") {
                                if (result.split("|")[1] != undefined) {
                                    if (confirm("For this Payee, the system found '" + result.split("|")[1] + "' Form(s) of 1099 to be Re-Printed if the current information changes. Are you sure to update the details of this payee and want to RE-PRINT those form(s)?")) {
                                        if (($find(sender.get_id().replace("rbUpdate", "rtbTin")).get_value() != document.getElementById(sender.get_id().replace("rbUpdate", "hfDBTIN")).value) || ($find(sender.get_id().replace("rbUpdate", "rtbFirstPayeeName")).get_value() != document.getElementById(sender.get_id().replace("rbUpdate", "hfDBFirstPayeeName")).value) || ($find(sender.get_id().replace("rbUpdate", "rtbSecPayeeName")).get_value() != document.getElementById(sender.get_id().replace("rbUpdate", "hfDBSecondPayeeName")).value)) {
                                            document.getElementById("<%= hfupdateIRSPrint.ClientID %>").value = "TINNAME|";
                                        }
                                        if (($find(sender.get_id().replace("rbUpdate", "rtbAddress")).get_value() != document.getElementById(sender.get_id().replace("rbUpdate", "hfDBAddress")).value) || ($find(sender.get_id().replace("rbUpdate", "rtbCity")).get_value() != document.getElementById(sender.get_id().replace("rbUpdate", "hfDBCity")).value) || ($find(sender.get_id().replace("rbUpdate", "rtbState")).get_value() != document.getElementById(sender.get_id().replace("rbUpdate", "hfDBState")).value) || ($find(sender.get_id().replace("rbUpdate", "rtbZip")).get_value() != document.getElementById(sender.get_id().replace("rbUpdate", "hfDBZip")).value)) {
                                            if (document.getElementById("<%= hfupdateIRSPrint.ClientID %>").value == "") {
                                                document.getElementById("<%= hfupdateIRSPrint.ClientID %>").value = "|ADDR";
                                            }
                                            else {
                                                document.getElementById("<%= hfupdateIRSPrint.ClientID %>").value = document.getElementById("<%= hfupdateIRSPrint.ClientID %>").value + "ADDR";
                                            }
                                        }

                                        document.getElementById("<%= hfDBValues.ClientID %>").value = document.getElementById(sender.get_id().replace("rbUpdate", "hfDBTIN")).value + "|" + document.getElementById(sender.get_id().replace("rbUpdate", "hfDBFirstPayeeName")).value + "|" + document.getElementById(sender.get_id().replace("rbUpdate", "hfDBSecondPayeeName")).value + "|" + document.getElementById(sender.get_id().replace("rbUpdate", "hfDBAddress")).value + "|" + document.getElementById(sender.get_id().replace("rbUpdate", "hfDBCity")).value + "|" + document.getElementById(sender.get_id().replace("rbUpdate", "hfDBState")).value + "|" + document.getElementById(sender.get_id().replace("rbUpdate", "hfDBZip")).value;
                                        $find(sender.get_id().replace("rbUpdate", "rbHiddenUpdate")).click();
                                    } else {

                                    }
                                } else {
                                    document.getElementById("<%= hfupdateIRSPrint.ClientID %>").value = "";
                                    $find(sender.get_id().replace("rbUpdate", "rbHiddenUpdate")).click();
                                }
                            } else if (result.split("|")[0] == "FAILURE") {
                                alert(result.split("|")[1]);
                            }
                        },
                        function CheckPrinted1099Failure(result) {
                            alert(result.get_message());
                        });
                    }
                }


                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

                function rbDelete_OnClientClicking(sender, args) {
                    if (Page_ClientValidate("vgIRSPayeesTIN") == false) {
                        Page_BlockSubmit = false;
                        args.set_cancel(true);
                    } else {
                        if (!confirm("Are you sure you want to delete?")) {
                            args.set_cancel(true);
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblIRSPayeesTIN" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <asp:HiddenField ID="hfIRSPayeeID" runat="server" Value="0" />
                    <asp:HiddenField ID="hfupdateIRSPrint" runat="server" />
                    <asp:HiddenField ID="hfDBValues" runat="server" />
                    <telerik:RadButton ID="rbRebind" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <UC:ucIRSPayees ID="ucIRSPayees" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadDataForm ID="rdfIRSPayeesTIN" runat="server" DataSourceCount="0" ResolvedRenderMode="Classic"
                        DataSourceID="edsIRSPayeesTIN" DataKeyNames="IRS_PAYEE_ID" ValidationSettings-ValidationGroup="vgIRSPayeesTIN">
                        <ItemTemplate>
                        </ItemTemplate>
                        <InsertItemTemplate>
                            <table style="white-space: nowrap; table-layout: fixed; width: 100%;">
                                <tr>
                                    <td style="width: 40px;">
                                        <asp:ImageButton ID="ibSearchPayee" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Payee" Width="18px" Height="18px" OnClientClick="return ibSearchPayee_OnClientClick(this);" />
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblTin" runat="server" Text="TIN:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 115px;">
                                        <telerik:RadTextBox ID="rtbTin" runat="server" MaxLength="9" ReadOnly="true" Style="text-transform: uppercase;"
                                            Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblTinMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 56px;">
                                        <asp:Label ID="lblTinType" runat="server" Text="TIN Type:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 85px;">
                                        <telerik:RadComboBox ID="rcbTinType" runat="server" Width="80px" Enabled="false">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="EIN" Value="1" runat="server" />
                                                <telerik:RadComboBoxItem Text="SSN/TIN" Value="2" runat="server" Selected="true" />
                                                <telerik:RadComboBoxItem Text="N/A" Value="3" runat="server" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td style="width: 30px;">
                                        <asp:Label ID="lblYear" runat="server" Text="Year:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 115px;">
                                        <telerik:RadNumericTextBox ID="rntbYear" runat="server" DataType="INT32" MaxLength="4"
                                            ReadOnly="true" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            <NumberFormat DecimalDigits="0" GroupSeparator="" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblYearMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblFirstPayeeName" runat="server" Text="First Payee Name:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td colspan="5">
                                        <telerik:RadTextBox ID="rtbFirstPayeeName" runat="server" ReadOnly="true" Style="text-transform: uppercase;"
                                            MaxLength="40" Width="545px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblFirstPayeeNameMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblSecPayeeName" runat="server" Text="Second Payee Name:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td colspan="5">
                                        <telerik:RadTextBox ID="rtbSecPayeeName" runat="server" ReadOnly="true" Style="text-transform: uppercase;"
                                            MaxLength="40" Width="545px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblAddress" runat="server" Text="Address:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td colspan="5">
                                        <telerik:RadTextBox ID="rtbAddress" runat="server" ReadOnly="true" Style="text-transform: uppercase;"
                                            MaxLength="40" Width="545px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblAddressMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblCity" runat="server" Text="City:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td colspan="5">
                                        <table cellpadding="0" cellspacing="0">
                                            <tr>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbCity" runat="server" ReadOnly="true" MaxLength="40" Style="text-transform: uppercase;"
                                                        Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblCityMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                    <asp:Label ID="lblState" runat="server" Text="State:" Font-Bold="true"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                    <telerik:RadTextBox ID="rtbState" runat="server" ReadOnly="true" MaxLength="2" Style="text-transform: uppercase;"
                                                        Width="40px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblStateMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                    <asp:Label ID="lblZip" runat="server" Text="Zip:" Font-Bold="true"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                    <telerik:RadTextBox ID="rtbZip" runat="server" ReadOnly="true" MaxLength="9" Style="text-transform: uppercase;"
                                                        Width="91px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblZipMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblPhone" runat="server" Text="Phone:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbPhone" runat="server" MaxLength="15" ReadOnly="true" Style="text-transform: uppercase;"
                                            Width="115px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="padding-left: 10px;">
                                        <asp:Label ID="lblAccNum" runat="server" Text="Account Number:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="padding-left: 60px;">
                                        <telerik:RadTextBox ID="rtbAccNum" runat="server" ReadOnly="true" Style="text-transform: uppercase;"
                                            MaxLength="20" Width="164px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                    </td>
                                    <td colspan="5">
                                        <table>
                                            <tr>
                                                <td>
                                                    <asp:CheckBox ID="cbForCorp" runat="server" Text="Foreign Corp?" Checked="false"
                                                        Enabled="false" />&nbsp;&nbsp;&nbsp;
                                                </td>
                                                <td>
                                                    <asp:CheckBox ID="cbSecNotice" runat="server" Text="2nd Notice?" Checked="true" Enabled="false" />&nbsp;&nbsp;&nbsp;
                                                </td>
                                                <td>
                                                    <asp:CheckBox ID="cb1099" runat="server" Text="1099?" Checked="true" Enabled="false" />
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </InsertItemTemplate>
                        <EditItemTemplate>
                            <table style="white-space: nowrap; table-layout: fixed; width: 100%;">
                                <tr>
                                    <td style="width: 40px;">
                                        <asp:ImageButton ID="ibSearchPayee" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Payee" Width="18px" Height="18px" OnClientClick="return ibSearchPayee_OnClientClick(this);" />
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblTin" runat="server" Text="TIN:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 115px;">
                                        <telerik:RadTextBox ID="rtbTin" runat="server" MaxLength="9" Text='<%# Bind("PAYEE_TIN") %>'
                                            Style="text-transform: uppercase;" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:HiddenField ID="hfDBTIN" runat="server" Value='<%# Eval("PAYEE_TIN") %>' />
                                        <asp:Label ID="lblTinMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 56px;">
                                        <asp:Label ID="lblTinType" runat="server" Text="TIN Type:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 85px;">
                                        <telerik:RadComboBox ID="rcbTinType" runat="server" Width="80px" SelectedValue='<%# Bind("TIN_TYPE") %>'
                                            Enabled="false">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="EIN" Value="1" runat="server" />
                                                <telerik:RadComboBoxItem Text="SSN/TIN" Value="2" runat="server" />
                                                <telerik:RadComboBoxItem Text="N/A" Value="3" runat="server" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td style="width: 30px;">
                                        <asp:Label ID="lblYear" runat="server" Text="Year:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 115px;">
                                        <telerik:RadNumericTextBox ID="rntbYear" runat="server" DataType="INT32" MaxLength="4"
                                            DbValue='<%# Bind("IRS_YEAR") %>' ReadOnly="true" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                            <NumberFormat DecimalDigits="0" GroupSeparator="" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblYearMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                    </td>
                                    <td style="width: 115px;">
                                        <asp:RequiredFieldValidator ID="rfvTin" runat="server" ControlToValidate="rtbTin"
                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter TIN" ValidationGroup="vgIRSPayeesTIN"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="width: 56px;">
                                    </td>
                                    <td style="width: 85px;">
                                    </td>
                                    <td style="width: 30px;">
                                    </td>
                                    <td style="width: 115px;">
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblFirstPayeeName" runat="server" Text="First Payee Name:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td colspan="5">
                                        <telerik:RadTextBox ID="rtbFirstPayeeName" runat="server" Text='<%# Bind("FIRST_PAYEE_NAME") %>'
                                            Style="text-transform: uppercase;" MaxLength="40" Width="545px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:HiddenField ID="hfDBFirstPayeeName" runat="server" Value='<%# Eval("FIRST_PAYEE_NAME") %>' />
                                        <asp:Label ID="lblFirstPayeeNameMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                    </td>
                                    <td colspan="5">
                                        <asp:RequiredFieldValidator ID="rfvFirstPayeeName" runat="server" ControlToValidate="rtbFirstPayeeName"
                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter First Payee Name"
                                            ValidationGroup="vgIRSPayeesTIN"></asp:RequiredFieldValidator>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblSecPayeeName" runat="server" Text="Second Payee Name:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td colspan="5">
                                        <telerik:RadTextBox ID="rtbSecPayeeName" runat="server" Text='<%# Bind("SECOND_PAYEE_NAME") %>'
                                            Style="text-transform: uppercase;" MaxLength="40" Width="545px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:HiddenField ID="hfDBSecondPayeeName" runat="server" Value='<%# Eval("SECOND_PAYEE_NAME") %>' />
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblAddress" runat="server" Text="Address:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td colspan="5">
                                        <telerik:RadTextBox ID="rtbAddress" runat="server" Text='<%# Bind("ADDRESS") %>'
                                            Style="text-transform: uppercase;" MaxLength="40" Width="545px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:HiddenField ID="hfDBAddress" runat="server" Value='<%# Eval("ADDRESS") %>' />
                                        <asp:Label ID="lblAddressMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                    </td>
                                    <td colspan="5">
                                        <asp:RequiredFieldValidator ID="rfvAddress" runat="server" ControlToValidate="rtbAddress"
                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Address" ValidationGroup="vgIRSPayeesTIN"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblCity" runat="server" Text="City:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td colspan="5">
                                        <table cellpadding="0" cellspacing="0">
                                            <tr>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbCity" runat="server" Text='<%# Bind("CITY") %>' MaxLength="40"
                                                        Style="text-transform: uppercase;" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:HiddenField ID="hfDBCity" runat="server" Value='<%# Eval("CITY") %>' />
                                                    <asp:Label ID="lblCityMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                    <asp:Label ID="lblState" runat="server" Text="State:" Font-Bold="true"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                    <telerik:RadTextBox ID="rtbState" runat="server" Text='<%# Bind("STATE") %>' MaxLength="2"
                                                        Style="text-transform: uppercase;" Width="40px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:HiddenField ID="hfDBState" runat="server" Value='<%# Eval("STATE") %>' />
                                                    <asp:Label ID="lblStateMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                    <asp:Label ID="lblZip" runat="server" Text="Zip:" Font-Bold="true"></asp:Label>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                    <telerik:RadTextBox ID="rtbZip" runat="server" Text='<%# Bind("ZIP") %>' MaxLength="9"
                                                        Style="text-transform: uppercase;" Width="91px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                    <asp:HiddenField ID="hfDBZip" runat="server" Value='<%# Eval("ZIP") %>' />
                                                    <asp:Label ID="lblZipMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                    </td>
                                    <td colspan="5">
                                        <table cellpadding="0" cellspacing="0">
                                            <tr>
                                                <td>
                                                    <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                                        Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter City" ValidationGroup="vgIRSPayeesTIN"></asp:RequiredFieldValidator>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                </td>
                                                <td style="padding-left: 220px;">
                                                    <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rtbState"
                                                        Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter State" ValidationGroup="vgIRSPayeesTIN"></asp:RequiredFieldValidator>
                                                </td>
                                                <td style="padding-left: 10px;">
                                                </td>
                                                <td style="padding-left: 30px;">
                                                    <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                                        Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Zip" ValidationGroup="vgIRSPayeesTIN"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                        <asp:Label ID="lblPhone" runat="server" Text="Phone:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbPhone" runat="server" MaxLength="15" ReadOnly="true" Text='<%# Bind("PHONE") %>'
                                            Style="text-transform: uppercase;" Width="115px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="padding-left: 10px;">
                                        <asp:Label ID="lblAccNum" runat="server" Text="Account Number:" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="padding-left: 60px;">
                                        <telerik:RadTextBox ID="rtbAccNum" runat="server" ReadOnly="true" Text='<%# Bind("ACCOUNT_NUMBER") %>'
                                            Style="text-transform: uppercase;" MaxLength="20" Width="164px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 40px;">
                                    </td>
                                    <td style="width: 120px;">
                                    </td>
                                    <td colspan="5">
                                        <table>
                                            <tr>
                                                <td>
                                                    <asp:CheckBox ID="cbForCorp" runat="server" Text="Foreign Corp?" Enabled="false"
                                                        Checked='<%# If(Eval("FOREIGN_CORP_FLAG") Is DBNull.Value, "FALSE", IIF(Eval("FOREIGN_CORP_FLAG")="Y","TRUE","FALSE")) %>' />&nbsp;&nbsp;&nbsp;
                                                </td>
                                                <td>
                                                    <asp:CheckBox ID="cbSecNotice" runat="server" Text="2nd Notice?" Enabled="false"
                                                        Checked='<%# If(Eval("SECOND_TIN_NOTICE") Is DBNull.Value, "TRUE", IIF(Eval("SECOND_TIN_NOTICE")="Y","TRUE","FALSE")) %>' />&nbsp;&nbsp;&nbsp;
                                                </td>
                                                <td>
                                                    <asp:CheckBox ID="cb1099" runat="server" Text="1099?" Enabled="false" Checked='<%# If(Eval("GENERATE_FLAG") Is DBNull.Value, "TRUE", IIF(Eval("GENERATE_FLAG")="Y","TRUE","FALSE")) %>' />
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="7" align="center">
                                        <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" AutoPostBack="false"
                                            OnClientClicking="rbUpdate_OnClientClicking" ValidationGroup="vgIRSPayeesTIN">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbHiddenUpdate" runat="server" CommandName="Update" Style="display: none;">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" CommandName="Delete"
                                            OnClientClicking="rbDelete_OnClientClicking" ValidationGroup="vgIRSPayeesTIN">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </EditItemTemplate>
                    </telerik:RadDataForm>
                    <asp:EntityDataSource ID="edsIRSPayeesTIN" runat="server" DefaultContainerName="IRSPayeesEntity"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="IRS_PAYEES" Where="it.IRS_PAYEE_ID=@P_IRS_PAYEE_ID">
                        <WhereParameters>
                            <asp:ControlParameter ControlID="hfIRSPayeeID" Name="P_IRS_PAYEE_ID" DefaultValue="0"
                                Type="Int32" PropertyName="Value" />
                        </WhereParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <fieldset style="width: 770px;">
                        <legend>
                            <table>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblOldInfo" runat="server" Text="Old Information"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </legend>
                        <table>
                            <telerik:RadDataForm ID="rdfOldInformation" runat="server" DataSourceCount="0" ResolvedRenderMode="Classic"
                                DataSourceID="edsIRSPayeesTIN" DataKeyNames="IRS_PAYEE_ID" ValidationSettings-ValidationGroup="">
                                <ItemTemplate>
                                </ItemTemplate>
                                <InsertItemTemplate>
                                    <table>
                                        <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblOldTIN" runat="server" Text="TIN:"></asp:Label>
                                            </td>
                                            <td colspan="6">
                                                <telerik:RadTextBox ID="rtbOldTin" runat="server" ReadOnly="true" MaxLength="9" Text='<%# Bind("PAYEE_TIN") %>'
                                                    Style="text-transform: uppercase;" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblOldFirstPayeeName" runat="server" Text="First Payee Name:" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td colspan="6">
                                                <telerik:RadTextBox ID="rtbOldFirstPayeeName" runat="server" ReadOnly="true" Text='<%# Bind("FIRST_PAYEE_NAME") %>'
                                                    Style="text-transform: uppercase;" MaxLength="40" Width="645px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblOldSecondPayeeName" runat="server" Text="Second Payee Name:" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td colspan="6">
                                                <telerik:RadTextBox ID="rtbOldSecondPayeeName" runat="server" ReadOnly="true" Text='<%# Bind("SECOND_PAYEE_NAME") %>'
                                                    Style="text-transform: uppercase;" MaxLength="40" Width="645px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblOldAddress" runat="server" Text="Address:"></asp:Label>
                                            </td>
                                            <td colspan="6">
                                                <telerik:RadTextBox ID="rtbOldAddress" runat="server" ReadOnly="true" Style="text-transform: uppercase;"
                                                    MaxLength="40" Width="645px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblOldCity" runat="server" Text="City:" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td style="width: 425px;">
                                                <telerik:RadTextBox ID="rtbOldCity" runat="server" ReadOnly="true" MaxLength="40"
                                                    Style="text-transform: uppercase;" Width="420px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 40px;">
                                                <asp:Label ID="lblOldState" runat="server" Text="State:" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td style="width: 45px;">
                                                <telerik:RadTextBox ID="rtbOldState" runat="server" ReadOnly="true" MaxLength="2"
                                                    Style="text-transform: uppercase;" Width="40px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 25px;">
                                                <asp:Label ID="lblOldZip" runat="server" Text="Zip:" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbOldZip" runat="server" ReadOnly="true" MaxLength="9" Style="text-transform: uppercase;"
                                                    Width="95px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <table>
                                        <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblOldTIN" runat="server" Text="TIN:"></asp:Label>
                                            </td>
                                            <td colspan="6">
                                                <telerik:RadTextBox ID="rtbOldTin" runat="server" ReadOnly="true" MaxLength="9" Text='<%# Bind("PAYEE_TIN") %>'
                                                    Style="text-transform: uppercase;" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblOldFirstPayeeName" runat="server" Text="First Payee Name:" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td colspan="6">
                                                <telerik:RadTextBox ID="rtbOldFirstPayeeName" runat="server" ReadOnly="true" Text='<%# Bind("FIRST_PAYEE_NAME") %>'
                                                    Style="text-transform: uppercase;" MaxLength="40" Width="545px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblOldSecondPayeeName" runat="server" Text="Second Payee Name:" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td colspan="6">
                                                <telerik:RadTextBox ID="rtbOldSecondPayeeName" runat="server" ReadOnly="true" Text='<%# Bind("SECOND_PAYEE_NAME") %>'
                                                    Style="text-transform: uppercase;" MaxLength="40" Width="545px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblOldAddress" runat="server" Text="Address:"></asp:Label>
                                            </td>
                                            <td colspan="6">
                                                <telerik:RadTextBox ID="rtbOldAddress" runat="server" ReadOnly="true" Text='<%# Bind("ADDRESS") %>'
                                                    Style="text-transform: uppercase;" MaxLength="40" Width="645px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="white-space: nowrap;">
                                                <asp:Label ID="lblOldCity" runat="server" Text="City:" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td style="width: 425px;">
                                                <telerik:RadTextBox ID="rtbOldCity" runat="server" ReadOnly="true" Text='<%# Bind("CITY") %>'
                                                    MaxLength="40" Style="text-transform: uppercase;" Width="420px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 40px;">
                                                <asp:Label ID="lblOldState" runat="server" Text="State:" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td style="width: 45px;">
                                                <telerik:RadTextBox ID="rtbOldState" runat="server" ReadOnly="true" MaxLength="2"
                                                    Text='<%# Bind("STATE") %>' Style="text-transform: uppercase;" Width="40px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 25px;">
                                                <asp:Label ID="lblOldZip" runat="server" Text="Zip:" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbOldZip" runat="server" ReadOnly="true" Text='<%# Bind("ZIP") %>'
                                                    MaxLength="9" Style="text-transform: uppercase;" Width="95px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </EditItemTemplate>
                            </telerik:RadDataForm>
                        </table>
                    </fieldset>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
