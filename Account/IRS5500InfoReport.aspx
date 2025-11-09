<%@ Page Language="VB" AutoEventWireup="false" CodeFile="IRS5500InfoReport.aspx.vb"
    Inherits="Account_IRS5500InfoReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmIRS5500Info" runat="server">
    <telerik:RadScriptManager ID="rsmIRS5500Info" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpIRS5500" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbIRS5500Info" runat="server">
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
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

            function cvGroup_ClientValidationFunction(sender, args) {
                var rcbGroup = $find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup"));
                var hfGrpID = document.getElementById("<%= hfGrpID.ClientID %>").value;
                if (hfGrpID == "") {
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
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
                if (!Page_ClientValidate("valIRS5500Info")) {
                    Page_BlockSubmit = false;
                    return false;
                }
                $find('<%= ralpIRS5500.ClientID %>').show('<%= divIRS5500.ClientID %>');
                var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                var p_from_date = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                var p_to_date = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                var param = "+P_grp_id=" + p_grp_id + "+p_from_earned_date=" + p_from_date + "+p_to_earned_date=" + p_to_date;
                var trdxparam = "+P_GRP_ID=" + p_grp_id + "+P_FROM_EARNED_DATE=" + p_from_date + "+P_TO_EARNED_DATE=" + p_to_date;
                //Added by Veeralakshmi S,Rekha M on  11-Aug-2020 
                // If NewTechnolgy and rdf radio buttons are created.
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunPremiumirs5500Report(trdxparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("premium_irs5500", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("premium_irs5500", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                    }
                    else {
                        PageMethods.RunPremiumirs5500Report(trdxparam, GetReportFileNameSuccess, GetReportFileNameFailure);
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
                    alert(retVal[0]);
                }
                $find('<%= ralpIRS5500.ClientID %>').hide('<%= divIRS5500.ClientID %>');
            }

            function GetReportFileNameFailure(result) {
                $find('<%= ralpIRS5500.ClientID %>').hide('<%= divIRS5500.ClientID %>');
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
    <div id="divIRS5500" runat="server" style="width:750px;">
        <table>
            <tr>
                <td colspan="6">
                    <asp:Label ID="lblMandPara" runat="server" Text="Mandatory Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td style="width: 20px;">
                    <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                        ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                </td>
                <td>
                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                </td>
                <td style="width: 155px;">
                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />                                                            
                </td>
                <td style="width:10px;">
                    <asp:Label ID="lblMandGroup" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
                <td>
                    <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                </td>
                <td style="width: 313px">
                    <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" ReadOnly="true"
                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="2"></td>
                <td>
                    <telerik:RadTextBox ID="rtbHiddenText" Width="0px" runat="server" Style="display: none;">
                    </telerik:RadTextBox>
                    <asp:CustomValidator ID="cvGroup" runat="server" Display="Dynamic" ControlToValidate="rtbHiddenText"
                        ValidateEmptyText="true" ErrorMessage="Please select Group" ValidationGroup="valIRS5500Info"
                        Font-Size="12px" ForeColor="Red" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                </td>
                <td colspan="3"></td>
            </tr>
            <tr>
                <td>
                </td>
                <td>
                    <asp:Label ID="lblFromDate" runat="server" Text="Contract From Date"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="2">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblFromMand" runat="server" Text="*" ForeColor="Red"></asp:Label>                    
                </td>
                <td></td>
                <td>
                    <asp:Label ID="lblToDate" runat="server" Text="To"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                        DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                        <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="3">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblToMand" runat="server" Text="*" ForeColor="Red"></asp:Label>                    
                </td>
            </tr>
            <tr>
                <td colspan="2"></td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                        ValidationGroup="valIRS5500Info" InitialValue="" ErrorMessage="Please select From Date"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                </td>
                <td colspan="2"></td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                        ValidationGroup="valIRS5500Info" InitialValue="" ErrorMessage="Please select To Date"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvToDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                        ControlToCompare="rdpFromDate" ValidationGroup="valIRS5500Info" Operator="GreaterThanEqual"
                        ErrorMessage="Please check the Date Range" Font-Names="Segoe UI" Display="Dynamic"
                        Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                    </asp:CompareValidator>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td style="width: 270px;">
                </td>
                <td>
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="valIRS5500Info"
                        TabIndex="4" AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfGrpID" runat="server" Value="" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />  
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
