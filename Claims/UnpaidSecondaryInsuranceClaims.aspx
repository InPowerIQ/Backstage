<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UnpaidSecondaryInsuranceClaims.aspx.vb"
    Inherits="Claims_UnpaidSecondaryInsuranceClaims" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmUnpaidSecInsRpt" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmUnpaidSecInsRpt" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                    </asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                    </asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                    </asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpUnpaidSecInsRpt" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbUnpaidSecInsRpt" runat="server">
                <script type="text/javascript">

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

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                    function imgFind_OnClientClick(sender, args) {
                        ucSearchGroup(" g.school_flag='Y' ", "N");
                        return false;
                    }

                    function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                        $find("<%= rcbGroup.ClientID %>").set_text(GrpNum);
                    $find("<%= rcbGroup.ClientID %>").set_value(GrpID);
                    $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                    }

                    function rcbGroup_OnClientKeyPressing(sender, args) {
                        if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                            sender.showDropDown();
                        }
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbGroup_OnClientItemsRequested(sender, args) {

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
                            else if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    sender.get_items().clear();
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    return false;
                                }
                            }

                        }
                    }

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find("<%=rtbGrpName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                    }

                    function rcbGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.clearItems();
                            $find("<%= rtbGrpName.ClientID%>").set_value("");
                        }
                    }

                    function rbGenReport_OnClientClicking(sender, args) {
                        if (($find("<%=rdpInjuryDateFrom.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpInjuryDateTo.ClientID %>").get_selectedDate() == null)) {
                        alert("Please enter both Injury Date FROM and TO");
                        return false;
                    }
                    if (($find("<%=rdpInjuryDateFrom.ClientID %>").get_selectedDate() == null) && ($find("<%=rdpInjuryDateTo.ClientID %>").get_selectedDate() != null)) {
                        alert("Please enter both Injury Date FROM and TO")
                        return false;
                    }
                    if (!Page_ClientValidate("vgUnpaidSec")) {
                        args.set_cancel(true);
                    }
                    else {
                        var p_injury_date_from = "";
                        var p_injury_date_to = "";
                        $find("<%=ralpUnpaidSecInsRpt.ClientID %>").show("<%=tblUnpaidSec.ClientID %>");
                        var p_grp_id = $find("<%= rcbGroup.ClientID %>").get_value()
                        var p_status_type = $find("<% = rcbStatusType.ClientID %>").get_value();
                        if (($find("<%=rdpInjuryDateFrom.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpInjuryDateTo.ClientID %>").get_selectedDate() != null)) {
                            p_injury_date_from = $find("<%=rdpInjuryDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            p_injury_date_to = $find("<%=rdpInjuryDateTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            }
                            var paramlist = "+P_GRP_ID=" + p_grp_id + " +P_INJURY_DATE_FROM=" + p_injury_date_from + "+P_INJURY_DATE_TO=" + p_injury_date_to + "+P_STATUS_TYPE=" + p_status_type;
                            PageMethods.RunUnpaidSecInsReport(paramlist, RunReportSuccess, RunReportFailure);
                            return false;
                        }
                    }

                    function RunReportSuccess(retVal) {
                        if (retVal.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[1]);
                    }
                    $find("<%=ralpUnpaidSecInsRpt.ClientID %>").hide("<%=tblUnpaidSec.ClientID %>");
                        return false;
                    }

                    function RunReportFailure(retVal) {
                        $find("<%=ralpUnpaidSecInsRpt.ClientID %>").hide("<%=tblUnpaidSec.ClientID %>");
                        alert(retVal.get_message());
                        return false;
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblUnpaidSec" style="white-space: nowrap" runat="server">
                <tr>
                    <td colspan="5">
                        <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                    </td>
                </tr>
                <tr style="height: 40px;">
                    <td style="width: 20px;" valign="top">
                        <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Groups" OnClientClick="return imgFind_OnClientClick(this);" />
                    </td>
                    <td style="width: 70px" valign="top">
                        <asp:Label ID="lblGroup" runat="server" Text="Group Num :"></asp:Label>
                    </td>
                    <td style="width: 175px" valign="top">
                        <telerik:RadComboBox ID="rcbGroup" runat="server" Width="160px" DropDownWidth="370px"
                            EmptyMessage="Select" AppendDataBoundItems="true" EnableLoadOnDemand="true" TabIndex="1"
                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                            Filter="StartsWith" OnClientKeyPressing="rcbGroup_OnClientKeyPressing" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                            OnClientItemsRequested="rcbGroup_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                            OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 80px;">
                                            <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                            </asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                 <table>
                                     <tr>
                                         <td  align="left" style="width: 80px;">
                                             #= Text #
                                         </td>                                         
                                         <td align="left">
                                              #= Attributes.name # 
                                         </td>
                                     </tr>
                                 </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="UnpaidSecondaryInsuranceClaims.aspx" Method="GetGroups">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td valign="top" colspan="2">
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="320px"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td valign="top" align="right" style="padding-left: 31px" colspan="2">
                        <asp:Label ID="lblInjuryDateFrom" runat="server" Text="Injury Date From : " Height="35px">
                        </asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpInjuryDateFrom" runat="server" Width="136px">
                            <DateInput ID="diInjuryDateFrom" runat="server" DisplayDateFormat="MM-dd-yyyy" TabIndex="2">
                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                    <td valign="top" style="width: 80px">
                        <asp:Label ID="lblInjuryDateTo" runat="server" Text="Injury Date To : ">
                        </asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpInjuryDateTo" runat="server" Width="132px">
                            <DateInput ID="diInjuryDateTo" runat="server" DisplayDateFormat="MM-dd-yyyy" TabIndex="3">
                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:CompareValidator ID="rfvInjuryDateTo" runat="server" Type="Date" Display="Dynamic" ControlToValidate="rdpInjuryDateTo"
                            Operator="GreaterThanEqual" ControlToCompare="rdpInjuryDateFrom" ValidationGroup="vgUnpaidSec" ErrorMessage=" <br/> To date should be greater than from date"
                            ForeColor="Red"></asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td valign="top" align="left" colspan="2" style="width: 100px; padding-left: 35px">
                        <asp:Label ID="lblStatus" runat="server" Text="Status :">
                        </asp:Label>
                    </td>
                    <td valign="top" align="left" colspan="3" style="height: 35px">
                        <telerik:RadComboBox ID="rcbStatusType" runat="server" Width="130px" MarkFirstMatch="true"
                            TabIndex="4" HighlightTemplatedItems="true" Filter="StartsWith" DropDownWidth="130px">
                            <Items>
                                <telerik:RadComboBoxItem Text="UNPAID" Value="UNPAID" Selected="true" />
                                <telerik:RadComboBoxItem Text="PAID" Value="PAID" />
                                <telerik:RadComboBoxItem Text="BOTH" Value="BOTH" />
                            </Items>
                        </telerik:RadComboBox>
                    </td>
                </tr>
                <tr>
                    <td valign="top" colspan="5" align="center">
                        <telerik:RadButton ID="rbGenReport" runat="server" Text="Generate Report" AutoPostBack="false"
                            OnClientClicking="rbGenReport_OnClientClicking" ValidationGroup="vgUnpaidSec" TabIndex="5">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
