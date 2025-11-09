<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AthletesInformation.aspx.vb" Inherits="ADS_AthletesInformation" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAthInfo" runat="server">
        <telerik:RadScriptManager ID="rsmAthInfo" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAthInfo" runat="server"></telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbAthInfo" runat="server">
            <script type="text/javascript" language="javascript">
                // Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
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

                function rcbGroupNum_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfGroupId.ClientID %>").value = sender.get_value();
                        $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    }
                }

                function rcbGroupNum_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%=rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                    }
                }

                function rcbGroupNum_OnClientKeyPressing(sender, args) {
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

                function rbPrintExcel_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgAthInfo")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        $find("<%=ralpAthInfo.ClientID%>").show("<%=tblAthInfo.ClientID%>");
                        var param = "+P_GRP_ID=" + document.getElementById("<%=hfGroupId.ClientID%>").value;
                        PageMethods.RunAthletesInformationReport(param, RunReportSuccess, RunReportFailure);
                    }
                }

                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[1]);
                    }
                    $find("<%=ralpAthInfo.ClientID%>").hide("<%=tblAthInfo.ClientID%>");
                }

                function RunReportFailure(result) {
                    $find("<%=ralpAthInfo.ClientID%>").hide("<%=tblAthInfo.ClientID%>");
                    alert(result.get_message());
                }


            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblAthInfo" runat="server" style="height: 20%; table-layout: fixed; width: 46%">
                <tr>
                    <td style="vertical-align: middle; width: 50px">
                        <asp:Label ID="lblGroup" runat="server" Text="Group:"></asp:Label>
                    </td>
                    <td style="vertical-align: middle; width: 160px">
                        <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                    </td>
                    <td style="vertical-align: middle; width: 20px">
                        <asp:Label ID="rfvlblGroup" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </td>
                    <td style="vertical-align: middle; width: 50px">
                        <asp:Label ID="lblGrpName" runat="server" Text="Name: "></asp:Label>
                    </td>
                    <td style="vertical-align: middle; width: 310px">
                        <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                            onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                    <td style="vertical-align: top">
                        <telerik:RadButton ID="rbPrintExcel" runat="server" Text="Print (Excel)" AutoPostBack="false"
                            OnClientClicked="rbPrintExcel_OnClientClicked" TabIndex="2" ToolTip="Print (Excel)">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                    </td>
                </tr>
                <tr>
                    <td></td>
                    <td style="vertical-align: middle; width: 160px">
                        <asp:RequiredFieldValidator ID="rfvGroup" runat="server" ControlToValidate="rtbName" ErrorMessage="Please select Group"
                            Display="Dynamic" ValidationGroup="vgAthInfo" Font-Bold="false" Font-Size="8pt" Font-Names="Verdana" ForeColor="Red"></asp:RequiredFieldValidator>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfGroupId" runat="server" />
        </div>
    </form>
</body>
</html>
