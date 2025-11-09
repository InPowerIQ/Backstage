<%@ Page Language="VB" AutoEventWireup="false" CodeFile="OpenInjuriesReport.aspx.vb" Inherits="Claims_OpenInjuriesReport" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .column2 {
            float: left;
            width: 130px;
            margin: 0;
            padding: 0 5px 0 0;
        }

        .rcbItem ul, .rcbHovered ul, .rcbDisabled ul {
            width: 100%;
            display: inline;
            margin: 0;
            padding: 0;
            list-style-type: none;
        }

        .rcbHeader ul, .rcbFooter ul {
            width: 100%;
            margin: 0;
            padding: 0;
            list-style-type: none;
            min-height: 0;
            _zoom: 1;
        }

        .rcbHeader ul:after, .rcbFooter ul:after {
            content: "";
            clear: both;
            display: block;
        }

        div.RadComboBoxDropDown .rcbCheckBox, div.RadComboBoxDropDown .rcbCheckAllItemsCheckBox {
            vertical-align: middle;
            float: left;
            margin: 0;
            padding: 0 5px 0 0;
            line-height: 14px;
        }
    </style>
</head>
<body>
    <form id="fmOpenInjuriesReport" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmOpenInjuriesReport" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpOpenInjuriesReport" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbOpenInjuriesReport" runat="server">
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
                        if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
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

                    function rcbGroup_OnClientItemsRequesting(sender, args) {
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



                    function rbPrintExcel_OnClientClicking(sender, args) {

                        if (!Page_ClientValidate("vgOpenInjury")) {
                            args.set_cancel(true);
                        }
                        else {
                            var p_from_date = "";
                            var p_to_date = "";
                            $find("<%=ralpOpenInjuriesReport.ClientID %>").show("<%=tblOpenInjuriesReport.ClientID %>");
                            var p_grp_id = document.getElementById("<%= hfGrpId.ClientID %>").value;
                            var p_status = $find("<% = rcbStatusType.ClientID %>").get_value();
                            if ($find("<%=rdpInjuryDateFrom.ClientID %>").get_selectedDate() != null) {
                                p_from_date = $find("<%=rdpInjuryDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            }
                            if ($find("<%=rdpInjuryDateTo.ClientID %>").get_selectedDate() != null) {
                                p_to_date = $find("<%=rdpInjuryDateTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            }

                            var paramlist = "+P_GRP_ID=" + p_grp_id + "+P_FROM_DATE=" + p_from_date + "+P_TO_DATE=" + p_to_date + "+P_STATUS=" + p_status;
                            PageMethods.RunOpenInjuriesReport(paramlist, RunReportSuccess, RunReportFailure);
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
                        $find("<%=ralpOpenInjuriesReport.ClientID %>").hide("<%=tblOpenInjuriesReport.ClientID %>");
                        return false;
                    }

                    function RunReportFailure(retVal) {
                        $find("<%=ralpOpenInjuriesReport.ClientID %>").hide("<%=tblOpenInjuriesReport.ClientID %>");
                        alert(retVal.get_message());
                        return false;
                    }

                    function rcbGroup_OnClientItemChecked(sender, args) {
                        var GrpIds = "";
                        var i;
                        for (i = 0; i < sender.get_checkedItems().length; i++) {
                            if (GrpIds == "") {
                                GrpIds = sender.get_checkedItems()[i].get_value();
                            }
                            else {
                                GrpIds = GrpIds + ',' + sender.get_checkedItems()[i].get_value();
                            }
                        }
                        document.getElementById("<%= hfGrpId.ClientID %>").value = GrpIds;
                        return false;
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblOpenInjuriesReport" style="white-space: nowrap" runat="server">
                <tr>
                    <td style="width: 70px; height: 30px" valign="top">
                        <asp:Label ID="lblGroup" runat="server" Text="Group Num :"></asp:Label>
                    </td>
                    <td style="width: 150px" valign="top">
                        <telerik:RadComboBox ID="rcbGroup" runat="server" Width="200px" DropDownWidth="400px"
                            AppendDataBoundItems="true" EnableLoadOnDemand="true" TabIndex="1" CheckBoxes="true"
                            MarkFirstMatch="true" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" EnableCheckAllItemsCheckBox="true"
                            OnClientItemsRequested="rcbGroup_OnClientItemsRequested" HighlightTemplatedItems="true"
                            OnClientItemChecked="rcbGroup_OnClientItemChecked" ChangeTextOnKeyBoardNavigation="true"
                            OnClientCheckAllChecked="rcbGroup_OnClientItemChecked" Localization-CheckAllString="All Groups"
                            Localization-ItemsCheckedString="Group Selected"
                            Localization-AllItemsCheckedString="All Groups">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 150px; vertical-align: top">
                                            <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                            </asp:Label>
                                        </td>
                                        <td align="left" style="vertical-align: top;">
                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                <ul>
                                    <li class="column2">#= Text #</li>
                                    <li>#= Attributes.name #</li>                                                                                   
                                </ul>                               
                            </ClientItemTemplate>
                            <WebServiceSettings Path="OpenInjuriesReport.aspx" Method="GetGroups">
                            </WebServiceSettings>
                        </telerik:RadComboBox>

                        <asp:Label ID="lblrfvGroup" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvGroup" runat="server" ControlToValidate="rcbGroup" ErrorMessage="Please select the Group Num"
                            ForeColor="Red" ValidationGroup="vgOpenInjury" Display="Dynamic"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top" align="left" style="width: 100px; padding-left: 30px">
                        <asp:Label ID="lblStatus" runat="server" Text="Status :"></asp:Label>
                    </td>
                    <td valign="top" align="left">
                        <telerik:RadComboBox ID="rcbStatusType" runat="server" Width="90px" MarkFirstMatch="true" TabIndex="4"
                            HighlightTemplatedItem="true" Filter="StartsWith" DropDownWidth="130px">
                            <Items>
                                <telerik:RadComboBoxItem Text="ALL" Value="ALL" />
                                <telerik:RadComboBoxItem Text="OPEN" Value="OPEN" Selected="true" />
                                <telerik:RadComboBoxItem Text="CLOSED" Value="CLOSED" />
                            </Items>
                        </telerik:RadComboBox>
                    </td>
                </tr>
                <tr>
                    <td valign="top" style="height: 30px">
                        <asp:Label ID="lblInjDateFrom" runat="server" Text="Injury Date From : " Height="35px">
                        </asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpInjuryDateFrom" runat="server" Width="100px" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                            <DateInput ID="diInjuryDateFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2">
                            </DateInput>
                        </telerik:RadDatePicker>
                        
                    </td>
                    <td valign="top" style="width: 80px; padding-left: 30px">
                        <asp:Label ID="lblInjuryDateTo" runat="server" Text="Injury Date To : ">
                        </asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpInjuryDateTo" runat="server" Width="100px" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                            <DateInput ID="diInjuryDateTo" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <br />
                        <asp:CompareValidator ID="rfvInjuryDateTo" runat="server" Type="Date" Display="Dynamic" ControlToValidate="rdpInjuryDateTo"
                            Operator="GreaterThanEqual" ControlToCompare="rdpInjuryDateFrom" ValidationGroup="vgOpenInjury" ErrorMessage="To Date should be greater than From Date"
                            ForeColor="Red"></asp:CompareValidator>
                        
                    </td>
                </tr>
               
                <tr>
                    <td valign="top" align="center" colspan="4">
                        <telerik:RadButton ID="rbPrintExcel" runat="server" Text="Print Excel" AutoPostBack="false"
                            OnClientClicking="rbPrintExcel_OnClientClicking" ValidationGroup="vgOpenInjury" TabIndex="5">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfGrpId" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
