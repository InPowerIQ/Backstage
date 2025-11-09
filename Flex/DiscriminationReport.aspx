<%@ Page Language="VB" AutoEventWireup="false" CodeFile="DiscriminationReport.aspx.vb"
    Inherits="Flex_DiscriminationReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmDiscrimination" runat="server">
        <telerik:RadScriptManager ID="rsmDiscrimination" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpDiscrimination" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbDiscrimination" runat="server">
                <script language="javascript" type="text/javascript">

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                    }

                    function rcbGroup_DropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("");
                        }
                    }

                    function rcbCode_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var lblDesc = args.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                            $find("<%= rtbIRS.ClientID %>").set_value(lblDesc);
                        }
                    }

                    function rcbCode_DropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbIRS.ClientID %>").set_value("");
                        }
                    }

                    function rcbCode_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keycode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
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

                    function cvGroup_ClientValidationFunction(sender, args) {
                        var rcbGroup = $find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup"));
                        if (rcbGroup.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }

                    }

                    function rbPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgDiscrimReport")) {
                            return false;
                        }
                        else {
                            $find('<%= ralpDiscrimination.ClientID %>').show('<%= tblDiscrimination.ClientID %>');
                            var rdfparam = "+cg$p_P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").get_value() + "+cg$p_P_IRC_CD=" + $find("<%= rcbCode.ClientID %>").get_text();
                            var trdxparam = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").get_value() + "+P_IRC_CD=" + $find("<%= rcbCode.ClientID %>").get_text();
                            //Report Conversion
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunFlexDescrimiReport(trdxparam, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("flex_descrimi_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("flex_descrimi_rpt", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunFlexDescrimiReport(trdxparam, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }

                    function RunReportSuccess(retVal) {
                        retVal = retVal.split("|");
                        if (retVal[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retVal[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retVal[1]);
                        }
                        $find('<%= ralpDiscrimination.ClientID %>').hide('<%= tblDiscrimination.ClientID %>');
                    }

                    function RunReportFailure(result) {
                        $find('<%= ralpDiscrimination.ClientID %>').hide('<%= tblDiscrimination.ClientID %>');
                        alert(result.get_message());
                    }

                    function getRadWindow() {
                        var oWindow = null;
                        if (Window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblDiscrimination" runat="server">
                <tr>
                    <td valign="top">
                        <table style="table-layout: fixed">
                            <tr>
                                <td valign="middle">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td width="150px" valign="middle">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server"/>                                    
                                </td>
                                <td valign="middle">
                                    <asp:Label ID="lblGrp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <telerik:RadTextBox ID="rtbName" runat="server" Width="320px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td></td>
                                <td>
                                    <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rtbName" Font-Size="Small"
                                        Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select Group"
                                        ValidationGroup="vgDiscrimReport" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                            </tr>
                            <tr>
                                <td valign="middle">
                                    <asp:Label ID="lblCode" runat="server" Text="IRC Code"></asp:Label>
                                </td>
                                <td width="150px" valign="middle">
                                    <telerik:RadComboBox ID="rcbCode" runat="server" Width="150px" MarkFirstMatch="true"
                                        TabIndex="2" OnClientDropDownClosed="rcbCode_DropDownClosed" HighlightTemplatedItems="true"
                                        ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbCode_OnClientKeyPressing"
                                        Filter="StartsWith" OnClientSelectedIndexChanged="rcbCode_OnClientSelectedIndexChanged"
                                        DropDownWidth="350px" AppendDataBoundItems="true" DataSourceID="sdsCode" DataTextField="flx_obj_code" EnableLoadOnDemand="true"
                                        EmptyMessage="Select" DataValueField="flx_obj_hdr_id">
                                        <HeaderTemplate>
                                            <table width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td align="left">
                                                        <asp:Label ID="lblHdrCode" runat="server" Width="100%" Text="Code"></asp:Label>
                                                    </td>
                                                    <td align="left" valign="top">
                                                        <asp:Label ID="lblHdrDescription" runat="server" Width="100%" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td align="left" valign="middle">
                                                        <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Width="100%" Text='<%# Eval("flx_obj_code") %>'></asp:Label>
                                                    </td>
                                                    <td align="left" valign="middle">
                                                        <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Width="100%" Text='<%# Eval("description") %>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="middle">
                                    <asp:Label ID="lblIRCCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <asp:Label ID="lblIRSdesc" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td valign="middle">
                                    <telerik:RadTextBox ID="rtbIRS" runat="server" Width="320px" ReadOnly="True" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);" LabelWidth="128px" Resize="None"
                                        ResolvedRenderMode="Classic">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td></td>
                                <td>
                                    <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rcbCode"
                                        Font-Size="Small" ValidationGroup="vgDiscrimReport" Display="Dynamic" ErrorMessage="Please select IRC Code"
                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td align="center" width="500px" valign="top">
                                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ToolTip="Enter value for Print"
                                        ValidationGroup="vgDiscrimReport" TabIndex="3" OnClientClicking="rbPrint_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
            <asp:SqlDataSource ID="sdsCode" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                 flx_obj_hdr_id
                               , flx_obj_code
                               , description
                            FROM
                                 flex_irs_obj_tbl_hdrs
                            ORDER BY
                                 flx_obj_code      
           "></asp:SqlDataSource>
        </div>
    </form>
</body>
</html>
