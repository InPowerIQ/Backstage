<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EmployeeDataFile.aspx.vb" Inherits="Payroll_EmployeeDataFile" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmEmpDataFile" runat="server">
        <telerik:RadScriptManager ID="rsmEmployeeDataFile" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpEmployeeDataFile" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbEmployeeDataFile" runat="server">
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

                function imgbtnFind_OnClientClick(sender) {
                    ucSearchGroup("", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_value(GrpID);
                    $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                    return false;
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function rcbGroupDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                    }
                }

                function rbPrint_OnClientClicking(sender, args) {
                    if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() == "") {
                        alert("Please select Group");
                        args.set_cancel(true);
                    }
                    else {
                        $find('<%= ralpEmployeeDataFile.ClientID %>').show('<%= tblEmpDataFile.ClientID %>');
                        var param = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        PageMethods.RunEmployeeDataFileReport(param, RunReportSuccess, RunReportFailure);
                    }
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfparam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbfile.ClientID  %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpEmployeeDataFile.ClientID %>').hide('<%= tblEmpDataFile.ClientID %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpEmployeeDataFile.ClientID %>').hide('<%= tblEmpDataFile.ClientID  %>');
                    alert(returnMsg.get_message());
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 13) || (args.get_keyCode == 10)) {
                        args.set_cancel(true);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charcode || evt.keyCode;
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
        <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
        <div>
            <table id="tblEmpDataFile" runat="server" style="table-layout: fixed; height:50px">
                <tr>
                    <td style="width: 30px; white-space: nowrap" valign="top">
                        <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            Width="20px" Height="20px" OnClientClick="return imgbtnFind_OnClientClick(this);"
                            ToolTip="Find Groups" />
                    </td>
                    <td style="width: 80px; white-space: nowrap" valign="top">
                        <asp:Label ID="lblGrp" runat="server" Text="Group Num"></asp:Label>
                    </td>
                    <td style="width: 160px; white-space: nowrap" valign="top">
                        <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                    </td>
                    <td style="width: 80px; white-space: nowrap" valign="top">
                        <asp:Label ID="lblName" runat="server" Text="Group Name"></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="320px"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                    <td valign="top">
                        <asp:HiddenField ID="hfparam" runat="server" />
                        <telerik:RadButton ID="rbfile" runat="server" Style="display: none;" />
                        <telerik:RadButton ID="rbPrint" runat="server" Text="Generate Excel" OnClientClicking="rbPrint_OnClientClicking"
                            ToolTip="Enter value for Generate Excel" AutoPostBack="false">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
