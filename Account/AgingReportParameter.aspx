<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AgingReportParameter.aspx.vb"
    Inherits="Account_AgingReportParameter" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAgingRep" runat="server">
    <asp:ScriptManager ID="smAgingRep" runat="server" AsyncPostBackTimeout="86400">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </asp:ScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpAging" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbAgingRep" runat="server">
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
                var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                rtbGroupName.set_value(grpname);
                var grp_id = sender.get_selectedItem().get_value();
                document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
            }

            function rcbGroup_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                }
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

            function ibSearchGroup_OnClientClick(sender) {
                ucSearchGroup('', 'N');
                return false;
            }

            function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                $find("<%= rtbGroupName.ClientID %>").set_value(grp_name);
                document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup");
                rcbGroup.set_text(grp_num);
            }

            function rbPrint_OnClientClicking(sender, args) {
                $find('<%= ralpAging.ClientID %>').show('<%= divAging.ClientID %>');

                var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                var p_as_of_date = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate();

                if (p_as_of_date == null)
                    p_as_of_date = "";
                else
                    p_as_of_date = p_as_of_date.format("dd-MMM-yyyy");

                var param = "+cg$p_P_as_of_date=" + p_as_of_date + "+cg$p_P_DETAIL_FLAG=N+cg$p_P_GRP_ID=" + p_grp_id;
                wsBackStage.GetReportFileName("aging", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
            }

            function GetReportFileNameSuccess(retVal) {
                retVal = retVal.split("|");
                if (retVal[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal[0]);
                }
                $find('<%= ralpAging.ClientID %>').hide('<%= divAging.ClientID %>');
            }

            function GetReportFileNameFailure(result) {
                $find('<%= ralpAging.ClientID %>').hide('<%= divAging.ClientID %>');
                alert(result.get_message());
            }
        </script>
    </telerik:RadScriptBlock>
    <div id="divAging" runat="server" style="width:650px;">
        <table style="white-space:nowrap;">      
            <tr>
                <td></td>
                <td height="30px">
                    <asp:Label ID="lblAsOfDate" runat="server" Text="As of Date"></asp:Label>
                </td>
                <td colspan="3">
                    <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diAsOfDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1">
                        </DateInput>
                    </telerik:RadDatePicker>                    
                </td>
            </tr>      
            <tr>
                <td style="width:20px;">
                     <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg" ToolTip="Search Group"
                                                                Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                                <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                </td>
                <td height="30px">
                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                </td>
                <td width="165px" align="left">
                    <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td>
                    <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                    </telerik:RadTextBox>
                </td>
            </tr>                        
        </table>        
        <table>
            <tr>
                <td style="width:225px;"></td>
                <td>
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="3" AutoPostBack="false"
                     OnClientClicking="rbPrint_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGrpID" runat="server" />      
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />              
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
