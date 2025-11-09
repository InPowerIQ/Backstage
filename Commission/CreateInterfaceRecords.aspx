<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreateInterfaceRecords.aspx.vb"
    Inherits="Commission_CreateInterfaceRecords" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmCreateInterfaceRecords" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCreateInterfaceRecords" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramCreateInterfaceRecords" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblCreateInterfaceRecords">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCreateInterfaceRecords" LoadingPanelID="ralpCreateInterfaceRecords" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock ID="rsbCreateInterfaceRecords" runat="server">
            <script type="text/javascript">

                function pageLoad() {                      
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    var now = new Date();
                    var prevMonthLastDate = new Date(now.getFullYear(), now.getMonth(), 0);
                    var prevMonthFirstDate = new Date(now.getFullYear() - (now.getMonth() > 0 ? 0 : 1), (now.getMonth() - 1 + 12) % 12, 1);
                    $find("<%= rdpFromDate.ClientID %>").set_selectedDate(prevMonthFirstDate);
                    $find("<%= rdpToDate.ClientID %>").set_selectedDate(prevMonthLastDate); 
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

                function cbShowUnprocessedItems_onclick(sender) {                    
                    if (document.getElementById("<%=cbShowUnprocessedItems.ClientID %>").checked) {
                        var FromDate = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var ToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        $find("<%= ralpCreateInterfaceRecords.ClientID %>").show("<%= tblCreateInterfaceRecords.ClientID %>");
                        PageMethods.CommReceiptExport(FromDate, ToDate, CommReceiptExport_Success, CommReceiptExport_Failure);
                    } 
                }

                function CommReceiptExport_Success(result) {
                    if (result[0].split("|")[0] == "ERROR")
                        alert(result[0].split("|")[1]);
                    else {
                        if (result[0] != "SUCCESS")
                            alert(result[0]);
                        PageMethods.ChkPlansAllocated(result[1], result[2], ChkPlansAllocated_Success, ChkPlansAllocated_Failure);
                    }

                }
                function CommReceiptExport_Failure(result) {
                    alert(result.get_message());
                }

                function ChkPlansAllocated_Success(result) {
                    if (result[0].split("|")[0] == "ERROR")
                        alert(result[0].split("|")[1]);
                    else {
                        if (result[0] != "SUCCESS")
                            alert(result[0]);
                        PageMethods.UnAssignedAgent(result[1], result[2], UnAssignedAgent_Success, UnAssignedAgent_Failure);
                    }
                }

                function ChkPlansAllocated_Failure(result) {
                    alert(result.get_message());
                }

                function UnAssignedAgent_Success(result) {
                    if (result[0].split("|")[0] == "ERROR")
                        alert(result[0].split("|")[1]);
                    else {
                        if (result[0] != "SUCCESS")
                            alert(result[0]);
                        PageMethods.UnResolvedItems(result[1], result[2], UnResolvedItems_Success, UnResolvedItems_Failure);
                    }
                }

                function UnAssignedAgent_Failure(result) {
                    alert(result.get_message());
                }

                function UnResolvedItems_Success(result) {
                    if (result[0].split("|")[0] == "ERROR")
                        alert(result[0].split("|")[0]);
                    else {
                        if (result[0] != "SUCCESS" && result[0] != null) {
                            $find("<%= ralpCreateInterfaceRecords.ClientID %>").hide("<%= tblCreateInterfaceRecords.ClientID %>");
                            alert(result[0]);
                        }
                    }
                    $find("<%= ralpCreateInterfaceRecords.ClientID %>").hide("<%= tblCreateInterfaceRecords.ClientID %>");
                }
                function UnResolvedItems_Failure(result) {
                    $find("<%= ralpCreateInterfaceRecords.ClientID %>").hide("<%= tblCreateInterfaceRecords.ClientID %>");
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
        <table id="tblCreateInterfaceRecords" runat="server">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblFrom" runat="server" Text="From"></asp:Label>
                </td>
                <td valign="top">                                  
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="80px" DatePopupButton-Visible="false">
                        <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td width="10px">
                </td>
                <td>
                    <asp:Label ID="lblTo" runat="server" Text="To"></asp:Label>
                </td>
                <td valign="top">                         
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="80px" DatePopupButton-Visible="false">
                        <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td width="10px">
                </td>
                <td valign="top">
                    <asp:CheckBox ID="cbShowUnprocessedItems" runat="server" TabIndex="3" Checked="false" onclick="return cbShowUnprocessedItems_onclick(this)" onkeydown="return PreventBackSpaceTemp(this, event);"/>
                </td>
                <td valign="top">
                    <asp:Label ID="lblShowUnprocessedItems" runat="server" Text="Show Unprocessed Items Messages"></asp:Label>
                </td>
            </tr>
            <tr>                
                <td valign="top">
                    <asp:CheckBox ID="cbCreateFundAllocation" runat="server" TabIndex="4" Checked="false" onkeydown="return PreventBackSpaceTemp(this, event);"/>
                </td>
                <td valign="top">
                    <asp:Label ID="lblCreateFundAllocation" runat="server" Text="Create Fund Allocations"></asp:Label>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:CheckBox ID="cbExportCommissionReceipts" runat="server" Checked="false" TabIndex="5" onkeydown="return PreventBackSpaceTemp(this, event);"/>
                </td>
                <td valign="top">
                    <asp:Label ID="lblExportCommissionReceipts" runat="server" Text="Export Commission Receipts"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="2" align="center" valign="top">
                    <telerik:RadButton ID="rbPrepareExportBatch" runat="server" Text="Prepare Export Batch"
                         TabIndex="6" Wrap="false">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
