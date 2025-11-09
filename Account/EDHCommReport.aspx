<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EDHCommReport.aspx.vb" Inherits="Account_EDHCommReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmEDHCommRep" runat="server">
    <telerik:RadScriptManager ID="rsmEDHCommRep" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCommRep" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbEDHCommRep" runat="server">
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

            function rbGenerateReport_OnClientClicking(sender, args) {           
                if (!Page_ClientValidate("valCommRep")) {
                    return false;
                }
                $find('<%= ralpCommRep.ClientID %>').show('<%= tblCommRep.ClientID %>');
                var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                var p_as_of_date = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                var param = "+P_GRP_ID=" + p_grp_id + "+P_ASOFDATE=" + p_as_of_date;
                 //Added By Sruthi V (05-07-2020) for report path calling via new web service
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunEDHCommReport(param, "xlsx", GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("edh_commission", "DELIMITEDDATA", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("edh_commission", "DELIMITEDDATA", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                    }
                    else {
                        PageMethods.RunEDHCommReport(param, "xlsx", GetReportFileNameSuccess, GetReportFileNameFailure);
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
                    alert(retVal[1]);
                }
                $find('<%= ralpCommRep.ClientID %>').hide('<%= tblCommRep.ClientID %>');
            }

            function GetReportFileNameFailure(result) {
                $find('<%= ralpCommRep.ClientID %>').hide('<%= tblCommRep.ClientID %>');
                alert(result.get_message());
            }
            //Added By Sruthi V (05-07-2020) for report path calling via new web service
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
    <div>
        <table id="tblCommRep" runat="server" style=" white-space:nowrap;">
            <tr>
                <td colspan="4">
                    <asp:Label ID="lblMandPara" runat="server" Text="Mandatory Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td></td>
                <td height="30px">
                    <asp:Label ID="lblAsOfDate" runat="server" Text="As of Date"></asp:Label>
                </td>
                <td colspan="2">
                    <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diAsOfDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="1">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblMand" runat="server" Text="*" ForeColor="Red"></asp:Label>                    
                </td>
            </tr>
            <tr>
                <td colspan="2"></td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" ControlToValidate="rdpAsOfDate"
                        ValidationGroup="valCommRep" InitialValue="" ErrorMessage="Please select As of Date"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                    <asp:Label ID="lblOptPara" runat="server" Text="Optional Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td style="width:20px;">
                     <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg" ToolTip="Search Group"
                                                                Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                                <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                </td>
                <td height="30px">
                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                </td>
                <td>
                    <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td style="width: 313px">
                    <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" ReadOnly="true"
                        ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </td>                
            </tr>
            <tr>
                <td align="center" colspan="4">
                    <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" ValidationGroup="valCommRep"
                        TabIndex="3" AutoPostBack="false" OnClientClicking="rbGenerateReport_OnClientClicking">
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
