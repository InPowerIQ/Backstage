<%@ Page Language="VB" AutoEventWireup="false" CodeFile="KAMSSummary.aspx.vb" Inherits="ADS_KAMS_Summary" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmKAMSSummary" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmKAMSSummary" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpKAMSSummary" runat="server"></telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbKAMSSummary" runat="server">
                <script type="text/javascript" language="javascript">                   

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 38) || (args.get_keyCode() == 40)) {
                            args.set_cancel(true);
                        }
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

                    function PreventBackSpaceTemp(sender, e) {
                        if (sender.readOnly) {
                            var evt = e || window.event;
                            if (evt) {
                                var keyCode = evt.charCode || evt.keyCode;
                                if (keyCode === 8 || keyCode === 13) {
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
                        if ((args.get_domEvent().keyCode == "38") || (args.get_domEvent().keyCode == "40")) {
                            if (sender.get_dropDownVisible() == false) {
                                sender.showDropDown();
                            }
                        }
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbGroup_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        }
                    }

                    function rcbGroup_DropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.clearItems();
                            $find("<%= rtbGrpName.ClientID%>").set_value("");
                        }
                    }

                    function rbPrint_OnClientClicking(sender, args) {                        
                        var fromDate = $find("<%= rdpFromDate.ClientID%>").get_selectedDate();
                        var toDate = $find("<%=rdpToDate.ClientID%>").get_selectedDate();
                        if (fromDate != null && toDate != null && toDate < fromDate) {
                            alert("To date should be greater than From date")
                            args.set_cancel(true);
                        }
                    }

                    function rbPrint_onClientClicked(sender, args) {
                        $find("<%=ralpKAMSSummary.ClientID %>").show("<%=tblKAMSSummary.ClientID %>");
                        var fromDate = "";
                        var toDate = "";
                        var grpId = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").get_value();
                        if ($find("<%= rdpFromDate.ClientID%>").get_selectedDate() != null) {
                            fromDate = $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        if ($find("<%= rdpToDate.ClientID%>").get_selectedDate() != null) {
                            toDate = $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        PageMethods.CallTRDXReport(grpId, fromDate, toDate, RunReportSuccess, RunReportFailure);
                    }

                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfReportParam.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retval.split("|")[1]);
                        }
                        $find("<%= ralpKAMSSummary.ClientID %>").hide("<%= tblKAMSSummary.ClientID %>");
                    }

                    function RunReportFailure(result) {
                        $find("<%= ralpKAMSSummary.ClientID %>").hide("<%= tblKAMSSummary.ClientID %>");
                        alert(result.get_message());
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblKAMSSummary" runat="server" width="50%">
                <tr>
                    <td style="vertical-align: middle; width: 50px">
                        <asp:Label ID="lblGroup" runat="server" Text="Group Num :"></asp:Label>
                    </td>
                    <td style="vertical-align: middle; width: 160px">
                        <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                    </td>
                    <td>
                        <asp:Label ID="lblName" runat="server" Text="Name :"></asp:Label>
                    </td>
                    <td colspan="2">
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="320px"
                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td style="width: 80px;">
                        <asp:Label ID="lblFromDate" runat="server" Text="From Date :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker" Width="100px" MinDate="01-01-1900"
                            MaxDate="01-01-3000">
                            <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event)" DateFormat="MM-dd-yyyy"
                                TabIndex="3">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                    <td style="width: 60px;">
                        <asp:Label ID="lblToDate" runat="server" Text="To Date :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpToDate" CssClass="rsAdvDatePicker" runat="server" Width="100px" MinDate="01-01-1900"
                            MaxDate="01-01-3000">
                            <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event)" DateFormat="MM-dd-yyyy"
                                TabIndex="4">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                </tr>
                <tr>
                    <td colspan="4" valign="top" align="center" style="padding-right: 220px">
                        <telerik:RadButton ID="rbPrint" runat="server" Text="Print (Excel)" AutoPostBack="false"
                            OnClientClicked="rbPrint_onClientClicked" OnClientClicking="rbPrint_OnClientClicking" TabIndex="4">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfReportParam" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
