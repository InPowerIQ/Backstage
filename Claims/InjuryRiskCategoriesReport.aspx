<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InjuryRiskCategoriesReport.aspx.vb" Inherits="Claims_InjuryRiskCategoriesReport" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmInjuryRiskCatgsReport" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmInjuryRiskCatgsReport" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpInjuryRiskCatgsReport" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbInjuryRiskCatgsReport" runat="server">
                <script type="text/javascript">

                    var alertFlag = "Yes";
                    function pageLoad() {                      
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                         $find("<%= rcbGroup.ClientID %>").get_inputDomElement().focus();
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
                        if (!Page_ClientValidate("vgInjuryRisk")) {
                            args.set_cancel(true);
                            return false;
                        }
                        else {
                            $find("<%=ralpInjuryRiskCatgsReport.ClientID %>").show("<%=tblInjury.ClientID %>");
                            var FromDate = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var ToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var paramlist = "+P_GRP_ID=" + $find("<%= rcbGroup.ClientID %>").get_value() + "+P_FROM_DATE=" + FromDate + "+P_TO_DATE=" + ToDate;
                            PageMethods.RunInjuryReport(paramlist, RunReportSuccess, RunReportFailure);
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
                        $find("<%=ralpInjuryRiskCatgsReport.ClientID %>").hide("<%=tblInjury.ClientID %>");
                        return false;
                    }

                    function RunReportFailure(retVal) {
                        $find("<%=ralpInjuryRiskCatgsReport.ClientID %>").hide("<%=tblInjury.ClientID %>");
                        alert(retVal.get_message());
                        return false;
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


                </script>
            </telerik:RadScriptBlock>

            <table id="tblInjury" style="white-space: nowrap" runat="server">
                <tr>
                    <td>
                        <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;">
                        <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Groups" OnClientClick="return imgFind_OnClientClick(this);" />
                    </td>
                    <td style="width: 80px">
                        <asp:Label ID="lblGroup" runat="server" Text="Group Num :" Height="20px"></asp:Label>
                    </td>
                    <td style="width: 210px">
                        <telerik:RadComboBox ID="rcbGroup" runat="server" Width="160px" DropDownWidth="370px"
                            EmptyMessage="All Groups" AppendDataBoundItems="true" Height="200px" EnableLoadOnDemand="true"
                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                            Filter="StartsWith" OnClientKeyPressing="rcbGroup_OnClientKeyPressing" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                            OnClientItemsRequested="rcbGroup_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                            OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" AutoPostBack="false"
                            TabIndex="1">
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
                            <WebServiceSettings Path="InjuryRiskCategoriesReport.aspx" Method="GetGroups">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td style="width: 50px">
                        <asp:Label ID="lblName" runat="server" Text=" Name :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="320px"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;"></td>
                    <td valign="top" style="white-space: nowrap; width: 80px;">
                        <asp:Label ID="lblFrom" runat="server" Text="From Date :"></asp:Label>
                    </td>
                    <td valign="top" style="white-space: nowrap; width: 80px;">
                        <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" MinDate="01-01-1900"
                            MaxDate="01-01-3000">
                            <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event)" DateInput-DateFormat="MM-dd-yyyy"
                                DisplayDateFormat="MM-dd-yyyy" TabIndex="2">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblReqFrmDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                    <td valign="top" style="white-space: nowrap; vertical-align: top; width: 80px;">
                        <asp:Label ID="lblToDate" runat="server" Text="To Date :"></asp:Label>
                    </td>
                    <td valign="top" style="white-space: nowrap; width: 80px;">
                        <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" MinDate="01-01-1900"
                            MaxDate="01-01-3000">
                            <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event)" DateInput-DateFormat="MM-dd-yyyy"
                                DisplayDateFormat="MM-dd-yyyy" TabIndex="3">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblReqToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td colspan="3" style="white-space: nowrap; vertical-align: top; padding-left: 110px">
                        <asp:RequiredFieldValidator ID="rfvFrmDate" runat="server" ControlToValidate="rdpFromDate"
                            ErrorMessage="Please enter from date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgInjuryRisk">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td colspan="2" style="white-space: nowrap; vertical-align: top; padding-left: 85px">
                        <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                            ErrorMessage="Please enter to date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgInjuryRisk">
                        </asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvToDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                            ControlToCompare="rdpFromDate" ValidationGroup="vgInjuryRisk" Operator="GreaterThan"
                            ErrorMessage="To Date should be greater than from Date" Display="Dynamic" Font-Bold="false"
                            Font-Size="10pt" ForeColor="Red">
                        </asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td valign="top" colspan="5" align="center">
                        <telerik:RadButton ID="rbGenReport" runat="server" Text="Generate Report" AutoPostBack="false"
                            OnClientClicking="rbGenReport_OnClientClicking" TabIndex="4">
                        </telerik:RadButton>
                    </td>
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
