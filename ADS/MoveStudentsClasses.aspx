<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MoveStudentsClasses.aspx.vb"
    Inherits="ADS_MoveStudentsClasses" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="FrmMoveStudentCls" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmMoveStudentCls" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpMoveStudentCls" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramMoveStudentCls" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rbMovetheAthlete">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblMoveStudentClasses" LoadingPanelID="ralpMoveStudentCls" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbMoveStudentCls" runat="server">
            <script type="text/javascript" language="javascript">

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

                function rcbGrp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_highlightedItem().get_value();
                        var rtbGrpName = $find("<%= rtbGrpName.ClientID %>");
                        var grpname = sender.get_highlightedItem().get_attributes().getAttribute("name");
                        rtbGrpName.set_value(grpname);
                    }
                }

                function rcbGrp_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = ""
                        var rcbClass = $find("<%=rcbClass.ClientID %>");
                        rcbClass.clearSelection();
                        document.getElementById("<%=fsAll.ClientID %>").style.display = "none";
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

                function rbMovetheAthlete_OnClientClicking(sender, args) {
                    var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup");
                    var GrpNum = rcbGroup.get_text();
                    if (rcbGroup.get_value() == "") {
                        alert("Please select a school");
                        args.set_cancel(true);
                        return false;
                    }

                    var rcbClass = $find("<%=rcbClass.ClientID %>");
                    if (rcbClass.get_value() == "") {
                        alert("Please select a class");
                        args.set_cancel(true);
                        return false;
                    }

                    var result = confirm("Please ensure that you do not press this button for the second time for the same school - " + GrpNum + ". This operation is not reversible. Are you sure you want to continue?");

                    if (result == true) {
                    }
                    else {
                        args.set_cancel(true);
                    }
                }

                function rcbClass_OnClientDropDownOpening(sender, args) {
                    var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup");
                    var GrpNum = rcbGroup.get_text();
                    if (rcbGroup.get_value() == "") {
                        alert("Please select a school");
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblMoveStudentClasses" runat="server">
            <tr>
                <td>
                    <fieldset style="width: 550px;">
                        <table id="tblMoveStudentCls" runat="server">
                            <tr>
                                <td valign="top" width="50px;">
                                    <asp:Label ID="lblGroup" runat="server" Text="School :">
                                    </asp:Label>
                                </td>
                                <td valign="top" width="175px;">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td valign="top" width="300px;">
                                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
            </tr>
            <tr>
                <td align="center" style="padding-top: 10px;">
                    <asp:Label ID="lblOnlyADSStudents" runat="server" Text="Class change will be allowed only for Athletic Students"
                        ForeColor="Red">
                    </asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <fieldset>
                        <table>
                            <tr>
                                <td valign="top" width="50px;" style="padding-left: 135px;">
                                    <asp:Label ID="lblclass" runat="server" Text="Class :">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbClass" runat="server" AllowCustomText="true" EmptyMessage="Select"
                                        EnableLoadOnDemand="true" TabIndex="2" AppendDataBoundItems="true" Filter="StartsWith"
                                        MarkFirstMatch="true" OnClientDropDownOpening="rcbClass_OnClientDropDownOpening"
                                        AutoPostBack="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="FRESHMAN Only" Value="FRESHMAN" />
                                            <telerik:RadComboBoxItem Text="SOPHOMORE Only" Value="SOPHOMORE" />
                                            <telerik:RadComboBoxItem Text="JUNIOR Only" Value="JUNIOR" />
                                            <telerik:RadComboBoxItem Text="FIRST YEAR Only" Value="FIRST YEAR" />
                                            <telerik:RadComboBoxItem Text="SECOND YEAR Only" Value="SECOND YEAR" />
                                            <telerik:RadComboBoxItem Text="THIRD YEAR Only" Value="THIRD YEAR" />
                                            <telerik:RadComboBoxItem Text="FOURTH YEAR Only" Value="FOURTH YEAR" />
                                            <telerik:RadComboBoxItem Text="ALL" Value="ALL" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
            </tr>
            <tr>
                <td>
                    <fieldset id="fsAll" runat="server" visible="false" style="width: 550px;">
                        <table id="tblClass" runat="server" width="100%">
                            <tr id="Header" runat="server" visible="false">
                                <td colspan="2" valign="top" width="300px;" style="padding-left: 55px;">
                                    <asp:Label ID="lblPresentClass" runat="server" Text="PRESENT CLASS">
                                    </asp:Label>
                                </td>
                                <td valign="top" width="200px;">
                                    <asp:Label ID="lblMovedto" align="center" runat="server" Text="WILL BE MOVED TO">
                                    </asp:Label>
                                </td>
                            </tr>
                            <tr id="Freshman" runat="server" visible="false">
                                <td colspan="2" valign="top" style="padding-left: 55px;">
                                    <asp:Label ID="lblFreshman" runat="server" Text="FRESHMAN" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblSophomore" runat="server" Text="SOPHOMORE" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                            </tr>
                            <tr id="Sophomore" runat="server" visible="false">
                                <td colspan="2" valign="top" style="padding-left: 55px;">
                                    <asp:Label ID="lblSopho" runat="server" Text="SOPHOMORE" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblJunior" runat="server" Text="JUNIOR" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                            </tr>
                            <tr id="Junior" runat="server" visible="false">
                                <td colspan="2" valign="top" style="padding-left: 55px;">
                                    <asp:Label ID="lblJuniorclass" runat="server" Text="JUNIOR" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblSenior" runat="server" Text="SENIOR" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                            </tr>
                            <tr id="FirstYear" runat="server" visible="false">
                                <td colspan="2" valign="top" style="padding-left: 55px;">
                                    <asp:Label ID="Label1" runat="server" Text="FIRST YEAR" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="Label2" runat="server" Text="SECOND YEAR" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                            </tr>
                            <tr id="SecondYear" runat="server" visible="false">
                                <td colspan="2" valign="top" style="padding-left: 55px;">
                                    <asp:Label ID="Label3" runat="server" Text="SECOND YEAR" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="Label4" runat="server" Text="THIRD YEAR" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                            </tr>
                            <tr id="ThirdYear" runat="server" visible="false">
                                <td colspan="2" valign="top" style="padding-left: 55px;">
                                    <asp:Label ID="Label5" runat="server" Text="THIRD YEAR" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="Label6" runat="server" Text="FOURTH YEAR" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                            </tr>
                            <tr id="FourthYear" runat="server" visible="false">
                                <td colspan="2" valign="top" style="padding-left: 55px;">
                                    <asp:Label ID="Label7" runat="server" Text="FOURTH YEAR" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="Label8" runat="server" Text="FIFTH YEAR" SkinID="NoBold">
                                    </asp:Label>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
            </tr>
            <tr>
                <td valign="top" align="center" style="padding-right: 35px; padding-top: 5px;">
                    <telerik:RadButton ID="rbMovetheAthlete" runat="server" Text="Move the Athlete" ToolTip="Move the Athlete"
                        TabIndex="3" OnClientClicking="rbMovetheAthlete_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
