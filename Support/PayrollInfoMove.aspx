<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollInfoMove.aspx.vb"
    Inherits="Support_PayrollInfoMove" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPayrollInfoMove" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralPayrollInfoMove" runat="server" BackgroundPosition="Center"
        IsSticky="false" />
    <telerik:RadScriptManager ID="rsmPayrollInfoMove" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadWindowManager ID="rwmPayrollInfoMove" runat="server" Localization-Cancel="No"
         Localization-OK="Yes" Skin="Web20">
    </telerik:RadWindowManager>
    <telerik:RadScriptBlock ID="rsbPayrollInfoMove" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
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

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode) == "9" || (args.get_domEvent().keyCode) == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function ClearFields(sender, args) {
                // Group
                $find("<%=rcbGroup.ClientID %>").set_text("");
                $find("<%=rcbGroup.ClientID %>").clearItems();
                $find("<%=rtbGroupName.ClientID %>").set_value("");
                //Old SSN
                $find("<%=rcbOldSSN.ClientID %>").set_text("");
                $find("<%=rcbOldSSN.ClientID %>").set_value("");
                $find("<%=rcbOldSSN.ClientID %>").clearSelection();
                $find("<%=rcbOldSSN.ClientID %>").clearItems();
                $find("<%=rtbName.ClientID%>").set_value("");
                $find("<%=rtbHireDate.ClientID%>").set_value("");
                $find("<%=rtbTermDate.ClientID %>").set_value("");
                //New SSN
                $find("<%=rcbNewSSN.ClientID %>").set_text("");
                $find("<%=rcbNewSSN.ClientID %>").set_value("");
                $find("<%=rcbNewSSN.ClientID %>").clearSelection();
                $find("<%=rcbNewSSN.ClientID %>").clearItems();
                $find("<%=rtbNewName.ClientID%>").set_value("");
                $find("<%=rtbNewHireDate.ClientID%>").set_value("");
                $find("<%=rtbNewTermDate.ClientID %>").set_value("");
                document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                document.getElementById("<%= hfNewGrpInsID.ClientID %>").value = "";
                document.getElementById("<%= hfGrpInsID.ClientID %>").value = "";
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    ClearFields();
                }
            }
            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                }
            }

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
            }

            function OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        sender.commitChanges();
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("err_msg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbOldSSN_OnClientItemsRequesting(sender, args) {
                if (document.getElementById("<%= hfGrpID.ClientID %>").value != "") {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                }
                else {
                    alert("Please select the Group");
                    args.set_cancel(true);
                }
            }


            function rcbOldSSN_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%=rcbOldSSN.ClientID %>").set_text("");
                    $find("<%=rcbOldSSN.ClientID %>").set_value("");
                    $find("<%=rcbOldSSN.ClientID %>").clearItems();
                    $find("<%=rtbName.ClientID%>").set_value("");
                    $find("<%=rtbHireDate.ClientID%>").set_value("");
                    $find("<%=rtbTermDate.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpInsID.ClientID %>").value = "";
                }
            }

            function rcbOldSSN_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("EmpName"));
                    $find("<%= rtbHireDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("HireDate"));
                    $find("<%= rtbTermDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("TerminationDate"));
                    document.getElementById("<%= hfGrpInsID.ClientID %>").value = sender.get_value();
                }
            }

            function rcbNewSSN_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%=rcbNewSSN.ClientID %>").set_text("");
                    $find("<%=rcbNewSSN.ClientID %>").set_value("");
                    $find("<%=rcbNewSSN.ClientID %>").clearItems();
                    $find("<%=rtbNewName.ClientID%>").set_value("");
                    $find("<%=rtbNewHireDate.ClientID%>").set_value("");
                    $find("<%=rtbNewTermDate.ClientID %>").set_value("");
                    document.getElementById("<%= hfNewGrpInsID.ClientID %>").value = "";
                }
            }

            function rcbNewSSN_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbNewName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("EmpName"));
                    $find("<%= rtbNewHireDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("HireDate"));
                    $find("<%= rtbNewTermDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("TerminationDate"));
                    document.getElementById("<%= hfNewGrpInsID.ClientID %>").value = sender.get_value();
                }
            }
            function rcbNewSSN_OnClientItemsRequesting(sender, args) {
                if (document.getElementById("<%= hfGrpID.ClientID %>").value != "" && document.getElementById("<%= hfGrpInsID.ClientID %>").value != "") {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    args.get_context()["grp_ins_id"] = document.getElementById("<%= hfGrpInsID.ClientID %>").value;
                }
                else {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                        alert("Please select the Group");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value != "" && document.getElementById("<%= hfGrpInsID.ClientID %>").value == "") {
                        alert("Please select OLD - Employment Record");
                        args.set_cancel(true);
                    }
                }
            }



            function rbConfirmToMove_OnClientClicking(sender, args) {
                var OldGrpInsId = document.getElementById("<%= hfGrpInsID.ClientID %>").value;
                var NewGrpInsId = document.getElementById("<%= hfNewGrpInsID.ClientID %>").value;

                if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                    alert("Please select the Group");
                    return false;
                }
                if (OldGrpInsId == "") {
                    alert("Please select OLD - Employment Record");
                    return false;
                }
                if (NewGrpInsId == "") {
                    alert("Please select NEW - Employment Record");
                    return false;
                }
                if (OldGrpInsId == NewGrpInsId) {
                    alert("Please select Different Employment Record to Move");
                    return false;
                }
                radconfirm("Are you sure want to move this Payroll/Employment Information ( This is NOT REVERSIBLE ). Discontinue?", function callbackfun(arg) {
                    if (arg)
                        args.set_cancel(true);
                    else {
                        $find("<%= ralPayrollInfoMove.ClientID %>").show("<%= tblPayrollInfoMove.ClientID %>");
                        PageMethods.ConfirmToMove(NewGrpInsId, OldGrpInsId, ConfirmToMoveSuccess, ConfirmToMoveFailure)
                        function ConfirmToMoveSuccess(result) {
                             if (result == "SUCCESS") {
                                $find("<%= ralPayrollInfoMove.ClientID %>").hide("<%= tblPayrollInfoMove.ClientID %>");
                                alert("Payroll Information Moved..");
                                ClearFields();
                            }
                            else {
                                alert(result);
                            }
                            return false;
                        }
                        function ConfirmToMoveFailure(result) {
                            alert(result.get_message());
                        }
                    }
                }, 450, 100, null, 'Confirm');


            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblPayrollInfoMove" runat="server">
        <tr>
            <td>
                <table>
                    <tr>
                        <td valign="top" width="50px">
                            <asp:Label ID="lblGroupNumber" runat="server" Text="Group ">
                            </asp:Label>
                        </td>
                        <td valign="top" align="left" width="150px">
                            <telerik:RadComboBox ID="rcbGroup" runat="server" EmptyMessage="" EnableLoadOnDemand="true"
                                TabIndex="1" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                                OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                OnClientItemsRequested="OnClientItemsRequested" Width="130px" DropDownWidth="640px"
                                MarkFirstMatch="true">
                                <HeaderTemplate>
                                    <table width="600px">
                                        <tr>
                                            <td valign="top" align="left" style="width: 120px">
                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 260px">
                                                <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 260px">
                                                <asp:Label ID="lblLegalName" runat="server" Text="Legal Name"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                        <table width="600px">
                            <tr>
                                <td valign="top" align="left" style="width: 120px">
                                    #= Text #
                                </td>
                                <td valign="top" align="left" style="width: 260px">
                                    #= Attributes.name #
                                </td>
                                <td valign="top" align="left" style="width: 260px">
                                    #= Attributes.legalName #
                                </td>
                            </tr>
                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="PayrollInfoMove.aspx" Method="GetGroups">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top" width="50px">
                            <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="250px"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                            <asp:HiddenField ID="hfGrpID" runat="server" />
                        </td>
                        <td>
                            <asp:HiddenField ID="hfGrpInsID" runat="server" />
                            <asp:HiddenField ID="hfNewGrpInsID" runat="server" />
                            <asp:Button ID="btnClear" runat="server" Style="display: none" />
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblOldEmployment" runat="server" Text="Employee Payroll with OLD Employment"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td valign="top" width="100px">
                                                        <asp:Label ID="lblOldSSN" runat="server" Text="Old SSN:">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbOldSSN" runat="server" EmptyMessage="" EnableLoadOnDemand="true"
                                                            Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbOldSSN_OnClientDropDownClosed"
                                                            OnClientSelectedIndexChanged="rcbOldSSN_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbOldSSN_OnClientItemsRequesting"
                                                            OnClientItemsRequested="OnClientItemsRequested" TabIndex="2" Width="150px" DropDownWidth="700px"
                                                            MarkFirstMatch="true">
                                                            <HeaderTemplate>
                                                                <table width="670px">
                                                                    <tr>
                                                                        <td valign="top" align="left" style="width: 120px">
                                                                            <asp:Label ID="lblFidSSN" runat="server" Text="Fid SSN"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" align="left" style="width: 220px">
                                                                            <asp:Label ID="lblEmpName" runat="server" Text="Emp Name"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" align="left" style="width: 180px">
                                                                            <asp:Label ID="lblHireDate" runat="server" Text="Hire Date"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" align="left" style="width: 150px">
                                                                            <asp:Label ID="lblTerminationDate" runat="server" Text="Termination Date"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                        <table width="670px">
                            <tr>
                                <td valign="top" align="left" style="width: 120px">
                                    #= Text #
                                </td>
                                <td valign="top" align="left" style="width: 220px">
                                    #= Attributes.EmpName #
                                </td>
                                <td valign="top" align="left" style="width: 180px">
                                    #= Attributes.HireDate #
                                </td>
                                 <td valign="top" align="left" style="width: 150px">
                                    #= Attributes.TerminationDate #
                                </td>
                            </tr>
                        </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="PayrollInfoMove.aspx" Method="GetOldSSN">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" width="50px">
                                                        <asp:Label ID="lblName" runat="server" Text="Name:">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" width="50px">
                                                        <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="280px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" width="50px">
                                                        <asp:Label ID="lblHireDate" runat="server" Text="Hire Date:">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" width="50px">
                                                        <telerik:RadTextBox ID="rtbHireDate" runat="server" ReadOnly="true" Width="100px"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" width="50px">
                                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date:">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" width="50px">
                                                        <telerik:RadTextBox ID="rtbTermDate" runat="server" ReadOnly="true" Width="100px"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                        </td>
                        <td>
                            <table>
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblNewEmployment" runat="server" Text="Payroll needs to move to this Employment"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td valign="top" width="100px">
                                                        <asp:Label ID="lblNewSSN" runat="server" Text="New SSN:">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbNewSSN" runat="server" EmptyMessage="" EnableLoadOnDemand="true"
                                                            TabIndex="3" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbNewSSN_OnClientDropDownClosed"
                                                            OnClientSelectedIndexChanged="rcbNewSSN_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbNewSSN_OnClientItemsRequesting"
                                                            OnClientItemsRequested="OnClientItemsRequested" Width="150px" DropDownWidth="700px"
                                                            MarkFirstMatch="true">
                                                            <HeaderTemplate>
                                                                <table width="670px">
                                                                    <tr>
                                                                        <td valign="top" align="left" style="width: 120px">
                                                                            <asp:Label ID="lblNewFidSSN" runat="server" Text="Fid SSN"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" align="left" style="width: 220px">
                                                                            <asp:Label ID="lblNewEmpName" runat="server" Text="Emp Name"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" align="left" style="width: 180px">
                                                                            <asp:Label ID="lblNewHireDate" runat="server" Text="Hire Date"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" align="left" style="width: 150px">
                                                                            <asp:Label ID="lblNewTerminationDate" runat="server" Text="Termination Date"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                        <table width="670px">
                            <tr>
                                <td valign="top" align="left" style="width: 120px">
                                    #= Text #
                                </td>
                                <td valign="top" align="left" style="width: 220px">
                                    #= Attributes.EmpName #
                                </td>
                                <td valign="top" align="left" style="width: 180px">
                                    #= Attributes.HireDate #
                                </td>
                                 <td valign="top" align="left" style="width: 150px">
                                    #= Attributes.TerminationDate #
                                </td>
                            </tr>
                        </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="PayrollInfoMove.aspx" Method="GetNewSSN">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" width="50px">
                                                        <asp:Label ID="lblNewName" runat="server" Text="Name:">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" width="50px">
                                                        <telerik:RadTextBox ID="rtbNewName" runat="server" ReadOnly="true" Width="280px"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" width="50px">
                                                        <asp:Label ID="lblNewHireDate" runat="server" Text="Hire Date:">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" width="50px">
                                                        <telerik:RadTextBox ID="rtbNewHireDate" runat="server" ReadOnly="true" Width="100px"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" width="50px">
                                                        <asp:Label ID="lblNewTermDate" runat="server" Text="Term Date:">
                                                        </asp:Label>
                                                    </td>
                                                    <td valign="top" width="50px">
                                                        <telerik:RadTextBox ID="rtbNewTermDate" runat="server" ReadOnly="true" Width="100px"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td align="center">
                <table>
                    <tr>
                        <td valign="top">
                            <telerik:RadButton ID="rbConfirmToMove" runat="server" Text="Confirm to Move" Width="120px"
                                ToolTip="Enter value for Confirm to Move" ValidationGroup="vgConfirmToMove" TabIndex="4"
                                OnClientClicking="rbConfirmToMove_OnClientClicking" AutoPostBack="false">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <div>
    </div>
    </form>
</body>
</html>
