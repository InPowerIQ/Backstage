<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexManualRun.aspx.vb" Inherits="Flex_FlexManulRun" %>

<%@ Register Src="~/Tools/ucCbPlanSearch.ascx" TagName="ucCbPlanSearch" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmFlexManual" runat="server">
    <telerik:RadScriptManager ID="rsmFlexManual" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpFlexManualRun" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramFlexManualRun" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblFlexManual">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblFlexManual" LoadingPanelID="ralpFlexManualRun" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <asp:HiddenField ID="hfGrpID" runat="server" />
        <telerik:RadScriptBlock ID="rsbFlexManual" runat="server">
            <script language="javascript" type="text/javascript">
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

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                    else {
                        $find("<%= rtbName.ClientID %>").set_value("");
                    }
                    document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                    document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = sender.get_value();
                    $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").clearSelection();
                    $find("<%= rtbDesc.ClientID %>").set_value("");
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


                function rbPayContribution_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgManGroup")) {
                        args.set_cancel(true);
                    }
                    else {
                        alert("This process will take a few minutes. Please wait for the 'Completed' message. Click 'Ok' to continue.")
                    }

                }


                function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("Descrip"));
                    }
                    else {
                        $find("<%= rtbDesc.ClientID %>").set_value("");
                    }

                }

                function rcbGroup_OnClientTextChange(sender, args) {
                    var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup");
                    if (rcbGroup.get_value() == "") {
                        $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").clearSelection();
                        $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_items().clear();
                        document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = sender.get_value();
                        $find("<%= rtbDesc.ClientID %>").set_value("");
                        $find("<%= rtbName.ClientID %>").set_value("");
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rcbPlans_OnClientTextChange(sender, args) {
                    if ($find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value() == "") {
                        $find("<%= rtbDesc.ClientID %>").set_value("");
                    }
                }
                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblFlexManual" style="table-layout: fixed">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblGroup" runat="server" Text="Group Num"></asp:Label>
                </td>
                <td valign="top">
                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                    <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" Display="Dynamic" ControlToValidate="rtbName"
                        ValidationGroup="vgManGroup" ErrorMessage="Please select the Group" ForeColor="Red"></asp:RequiredFieldValidator>
                </td>
                <td valign="top">
                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbName" runat="server" Width="320px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                        onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblPlan" runat="server" Text="Plan"></asp:Label>
                </td>
                <td valign="top">
                    <UC:ucCbPlanSearch ID="ucCbPlanSearch" runat="server" />
                    <asp:RequiredFieldValidator ID="rfvPlan" runat="server" Display="Dynamic" ControlToValidate="rtbDesc"
                        ValidationGroup="vgManGroup" ErrorMessage="<br />Please select the Plan" ForeColor="Red"></asp:RequiredFieldValidator>
                </td>
                <td valign="top">
                    <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbDesc" runat="server" Width="320px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                        ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td valign="top" style="padding-left: 180px">
                    <telerik:RadButton ID="rbContribution" runat="server" Text="Run Contribution" ToolTip="Enter value for Run Contribution"
                        OnClientClicking="rbPayContribution_OnClientClicking" AutoPostBack="true" ValidationGroup="vgManGroup"
                        TabIndex="3">
                    </telerik:RadButton>
                </td>
                <td valign="top">
                    <telerik:RadButton ID="rbPayment" runat="server" Text="Run Payment" ToolTip="Enter value for Run Payment"
                        OnClientClicking="rbPayContribution_OnClientClicking" AutoPostBack="true" ValidationGroup="vgManGroup"
                        TabIndex="4">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
