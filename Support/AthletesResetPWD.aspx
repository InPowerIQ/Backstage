<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AthletesResetPWD.aspx.vb" Inherits="Support_AthletesResetPWD" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAtheleticsResetPwd" runat="server">
        <telerik:RadScriptManager ID="rsmResetPwd" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadWindowManager ID="rwmResetPwd" runat="server" Localization-Cancel="No" Localization-OK="Yes" Skin="Web20">
        </telerik:RadWindowManager>
        <telerik:RadAjaxLoadingPanel ID="ralpResetPWD" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbResetPWD" runat="server">
            <script type="text/javascript">
                var grpNum;
                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        grpNum = "";
                        grpNum = args._item._text;
                        $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpId.ClientID %>").value = sender.get_value();
                    }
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
                function rbResetPWD_OnClientClicking(sender, args) {
                    if ($find("<%= ucGroupForGridgrp.ClientID%>" + "_rcbGroup").get_value() == "") {
                        $find("<%= rtbGroupName.ClientID%>").set_value("");
                    }
                    ValidatorEnable(document.getElementById('<%=rfvGroupName.ClientID %>'), true);
                    if (!Page_ClientValidate("vgReset")) {
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        if ($find("<%= rtbGroupName.ClientID%>").get_value != null) 
                        {
                            $find("<%=rwResetPwdCancel.ClientID%>").show("<%=tblResetPWD.ClientID%>");
                            return false;
                        }
                    }
                }
                function rbResetPWD_OnClientClicked(sender, args) {
                    var GroupName = document.getElementById("<%= rtbGroupName.ClientID %>").value;
                    document.getElementById("<%= lnkYes.ClientID %>").focus();
                    var span = document.getElementById('GrpName');
                    var verbiage = "This will reset the password for all active athletes associated with " + '<span SkinID="custom" style="font-size: 14px;font-weight:bold">' + grpNum + "-" + GroupName + '</span>' + ".";
                    span.innerHTML = verbiage;
                }

                function CloseCancelVisitsWindow(sender, args) {
                    $find("<%= rwResetPwdCancel.ClientID %>").close();
                    alert("You have cancelled this action");
                    return false;
                }

                function lnkNoReset_OnClientClick(sender, args) {
                    $find("<%=ralpResetPWD.ClientID %>").show("<%=tblResetPWD.ClientID %>");
                    PageMethods.AthResetPwd($find("<%= ucGroupForGridgrp.ClientID%>" + "_rcbGroup").get_value(), AthResetPwdSuccess, AthResetPwdFailure);
                 return false;
                }

                function AthResetPwdSuccess(result) {
                    $find("<%= rwResetPwdCancel.ClientID %>").close();
                    if (result.split("|")[0] == "SUCCESS") {
                        var count = result.split("|")[1];
                        alert("Password successfully reset for " + count + " active athlete(s).");
                    }
                    else if (result.split("|")[0] == "ERROR") {
                        if (result.split("|")[1] == "NO_DATA_FOUND") {
                            alert("There are no athlete(s) found with personal password to reset.")
                        }
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ucGroupForGridgrp.ClientID%>" + "_rcbGroup").set_text("");
                    $find("<%= ucGroupForGridgrp.ClientID%>" + "_rcbGroup").set_value("");
                    $find("<%= ucGroupForGridgrp.ClientID%>" + "_rcbGroup").clearSelection();
                    $find("<%= ucGroupForGridgrp.ClientID%>" + "_rcbGroup").clearItems();
                    $find("<%= rtbGroupName.ClientID%>").set_value("");
                    document.getElementById("<%= hfGrpId.ClientID%>").value = "";
                    $find("<%=ralpResetPWD.ClientID %>").hide("<%=tblResetPWD.ClientID %>");
                    ValidatorEnable(document.getElementById('<%=rfvGroupName.ClientID %>'), false);
                }

                function AthResetPwdFailure(result) {
                    alert(result.get_message());
                    $find("<%=ralpResetPWD.ClientID %>").hide("<%=tblResetPWD.ClientID %>");
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblResetPWD" style="white-space: nowrap" runat="server" cellspacing="0" cellpadding="0" width="500px">
                <tr valign="top">
                    <td>
                        <asp:Label ID="lblSelectGroup" runat="server" Text="Group" Width="92px"></asp:Label>
                    </td>
                    <td>
                        <UC:ucGroupForGrid ID="ucGroupForGridgrp" runat="server" />
                        <asp:RequiredFieldValidator ID="rfvGroupName" runat="server" Display="Dynamic" ValidationGroup="vgReset"
                            ControlToValidate="rtbGroupName" ErrorMessage="Please select the Group " ForeColor="Red">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td style="padding-left: 10px;">
                        <asp:Label ID="lblGroup" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </td>
                    <td width="50px" style="padding-left: 25px;">
                        <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="270px"
                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr valign="top">
                    <td style="padding-top: 15px;">
                        <asp:Label ID="lblResetPWD" runat="server" Text="Reset Password : Only For All Active Students" Width="50px"></asp:Label>
                    </td>
                </tr>
                <tr align="center" valign="top">
                    <td colspan="5" style="padding-top: 15px;">
                        <telerik:RadButton ID="rbResetPWD" runat="server" Text="Reset Password" AutoPostBack="false" TabIndex="2" OnClientClicking="rbResetPWD_OnClientClicking" OnClientClicked="rbResetPWD_OnClientClicked">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfGrpId" runat="server" />
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwResetPwdCancel" runat="server" Width="580px" VisibleStatusbar="false"
                Height="160px" Title="Warning!" Behaviors="Close,Move" KeepInScreenBounds="true"
                Modal="true" Skin="Web20">
                <ContentTemplate>
                    <table width="100%" style="font-family: 'Segoe UI'">
                        <tr style="height: 30px;">
                            <td valign="bottom">
                                <span id="GrpName"></span>
                            </td>
                        </tr>
                        <tr style="height: 30px;">
                            <td valign="bottom">
                                <asp:Label ID="lblAbandon" runat="server" Text="Do you want to cancel this action?"
                                    SkinID="custom" Style="font-size: 14px;">
                                </asp:Label>
                            </td>
                        </tr>
                        <tr style="height: 30px;">
                            <td valign="bottom" align="center">
                                <asp:LinkButton ID="lnkYes" CssClass="lnkStyle" runat="server" Width="60px" Text="Yes" OnClientClick="return  CloseCancelVisitsWindow(this);"
                                    Style="width: 73px !important; height: 21px !important; text-align: center !important; line-height: 21px !important; background-repeat: no-repeat !important; color: #000000 !important; text-decoration: none !important; cursor: pointer !important; border-width: 1px; border-style: solid; border-color: #ccc; background-color: #fff; border-radius: 4px;"></asp:LinkButton>
                                &nbsp;
                            <asp:LinkButton ID="lnkNo" CssClass="lnkStyle" runat="server" Width="60px" Text="No" OnClientClick=" return lnkNoReset_OnClientClick(this);"
                                Style="width: 73px !important; height: 21px !important; text-align: center !important; line-height: 21px !important; background-repeat: no-repeat !important; color: #000000 !important; text-decoration: none !important; cursor: pointer !important; border-width: 1px; border-style: solid; border-color: #ccc; background-color: #fff; border-radius: 4px;"></asp:LinkButton>&nbsp
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>
