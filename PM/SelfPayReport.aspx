<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SelfPayReport.aspx.vb" Inherits="PM_selfpayreport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmSelfpay" runat="server">
        <asp:ScriptManager ID="smSelfPay" runat="server" AsyncPostBackTimeout="86400" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </asp:ScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSelfPayReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbSelfPayReport" runat="server">
            <script type="text/javascript" language="javascript">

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

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                        var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                        rtbGroupName.set_value(grpname);
                        var grp_id = sender.get_selectedItem().get_value();
                        document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                    }
                }

                function rcbGroup_OnDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                    document.getElementById("<%=hfGrpId.ClientID %>").value = "";
                    }
                    Page_ClientValidate("VgGroup");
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

                function rbPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("VgGroup")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%=ralpSelfPayReport.ClientID%>").show("<%=tblSelfPayReport.ClientID%>");
                        var RevDate = new Date;
                        var ExcelDate = RevDate.format("yyyyMMddHmmss");
                        var ParamList = "+P_GRP_ID=" + $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value();
                        PageMethods.RunSelfPayReport(ParamList, RunReportSuccess, RunReportFailure);
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[0]);
                }
                $find("<%= ralpSelfPayReport.ClientID %>").hide("<%= tblSelfPayReport.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpSelfPayReport.ClientID %>").hide("<%= tblSelfPayReport.ClientID %>");
                    alert(retval.get_message());
                }

                function cvGroup_ClientValidationFunction(sender, args) {
                    var rcbGroup = $find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup"));
                    if (rcbGroup.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblSelfPayReport" runat="server">
            <tr>
                <td>
                    <table style="white-space: nowrap;">
                        <tr>
                            <td height="30px" valign="top">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group: "></asp:Label>
                            </td>
                            <td width="165px" align="left" valign="top">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                <telerik:RadTextBox ID="rtbGrpHidden" runat="server" Height="0px" Width="0px" Style="display: none;"></telerik:RadTextBox>
                                <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rtbgrpHidden"
                                    Font-Size="13px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select Group"
                                    ValidationGroup="VgGroup" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 10px;"></td>
                            <td valign="top">
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print ( Excel )" Width="100px" TabIndex="2" AutoPostBack="false"
                                    OnClientClicking="rbPrint_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>


                </td>
            </tr>
        </table>

        <table>
            <tr>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGrpID" runat="server" />
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                </td>
            </tr>
        </table>

    </form>
</body>
</html>
