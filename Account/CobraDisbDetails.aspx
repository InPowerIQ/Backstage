<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraDisbDetails.aspx.vb"
    Inherits="Account_CobraDisbDetails" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd" />
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCbrDisbDet" runat="server">
    <asp:ScriptManager ID="smCbrDisbDet" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </asp:ScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCobraDisbDet" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbCbrDisbDet" runat="server">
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
                var grpname;
                if (sender.get_text() != "")
                    grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                else
                    grpname = "";
                rtbGroupName.set_value(grpname);
                document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
            }

            function rcbGroup_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    sender.clearSelection();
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
                ucSearchGroup("g.cobra_admin='T'", 'N');
                return false;
            }

            function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                $find("<%= rtbGroupName.ClientID %>").set_value(grp_name);
                document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup");
                rcbGroup.set_text(grp_num);
            }

            function rcbDisbType_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function rbViewDisb_OnClientClicking(sender, args) {
                $find('<%= ralpCobraDisbDet.ClientID %>').show('<%= divControls.ClientID %>');

                var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                var p_status = $find("<%= rcbDisbType.ClientID %>").get_value();
                var p_stmt_from_date, p_stmt_to_date = "";

                p_stmt_from_date = $find("<%= rdpStatDate.ClientID %>").get_selectedDate();

                if (p_stmt_from_date != null) {
                    p_stmt_to_date = new Date(p_stmt_from_date.getFullYear(), p_stmt_from_date.getMonth() + 1, 0);  //last date of the month of from date.
                    p_stmt_from_date = p_stmt_from_date.format("MM-dd-yyyy");
                    p_stmt_to_date = p_stmt_to_date.format("MM-dd-yyyy");
                }
                else
                    p_stmt_from_date = "";

                var rdfParam = "+P_grp_id=" + p_grp_id + "+p_status=" + p_status + "+p_stmt_from_date=" + p_stmt_from_date + "+p_stmt_to_date=" + p_stmt_to_date;
                var trdxParam = "+P_GRP_ID=" + p_grp_id + "+P_STATUS=" + p_status + "+P_STMT_FROM_DATE=" + p_stmt_from_date + "+P_STMT_TO_DATE=" + p_stmt_to_date;
                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                // If NewTechnology and rdf radio buttons are created
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunCobraDisbDetailsReport(trdxParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("cobra_reimb_detail", "PDF", rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                        }
                    }
                }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("cobra_reimb_detail", "PDF", rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                    }
                    else {
                        PageMethods.RunCobraDisbDetailsReport(trdxParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                    }
                }                
            }

            function GetReportFileNameSuccess(retVal) {
                retVal = retVal.split("|");
                if (retVal[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    //changed by madan on 12-31-19 to show the error message directly
                    alert(retVal[1]);
                }
                $find('<%= ralpCobraDisbDet.ClientID %>').hide('<%= divControls.ClientID %>');
            }

            function GetReportFileNameFailure(result) {
                $find('<%= ralpCobraDisbDet.ClientID %>').hide('<%= divControls.ClientID %>');
                alert(result.get_message());
            }

            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }
        </script>
    </telerik:RadScriptBlock>
    <div id="divControls" runat="server" style="width:750px;">
        <table id="tblControls" style="white-space: nowrap;">
            <tr>
                <td colspan="5">
                    <asp:Label ID="lblMandPara" runat="server" Text="Mandatory Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td>
                    <asp:Label ID="lblDisbType" runat="server" Text="Disbursement Type"></asp:Label>
                </td>
                <td style="width: 170px;">
                    <telerik:RadComboBox ID="rcbDisbType" runat="server" MarkFirstMatch="true" EmptyMessage="Select"
                        HighlightTemplatedItems="true" Filter="StartsWith" TabIndex="1" OnClientKeyPressing="rcbDisbType_OnClientKeyPressing"
                        Width="150px">
                        <Items>
                            <telerik:RadComboBoxItem runat="server" Text="CREDITED" Value="CREDITED" Selected="true" />
                            <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                            <telerik:RadComboBoxItem runat="server" Text="REFUND" Value="REFUND" />
                        </Items>
                    </telerik:RadComboBox>                    
                </td>
                <td>
                    <asp:Label ID="lblStmtDate" runat="server" Text="Statement Date"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpStatDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                        Calendar-ShowRowHeaders="false" Width="100px">
                        <DateInput ID="diStatDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="2">
                        </DateInput>
                    </telerik:RadDatePicker>                    
                </td>
            </tr>            
            <tr>
                <td colspan="5">
                    <asp:Label ID="lblOptPara" runat="server" Text="Optional Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                        ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                </td>
                <td height="30px">
                    <asp:Label ID="lblGrpNum" runat="server" Text="Group"></asp:Label>
                </td>
                <td width="160px" align="left">
                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td>
                    <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                    </telerik:RadTextBox>
                    <asp:HiddenField ID="hfGrpID" runat="server" Value="" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td style="width: 230px;">
                </td>
                <td>
                    <telerik:RadButton ID="rbViewDisb" Text="View Disbursement" runat="server" TabIndex="4"
                        AutoPostBack="false" OnClientClicking="rbViewDisb_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
