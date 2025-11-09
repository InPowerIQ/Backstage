<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimPaidByCPTCode.aspx.vb"
    Inherits="PM_ClaimPaidByCPTCode" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="frmClaimPaidByCPTCode" runat="server">
    <telerik:RadScriptManager ID="rsmClaimPaidByCPTCode" runat="server" EnablePageMethods="true"
        AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClaimPaidByCPTCode" runat="server" />
    <telerik:RadScriptBlock ID="rsbClmPaidByCPTCode" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";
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

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                }
            }

            function ClaimPaidByCPTCode_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                            return false;
                        }
                    }
                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }


            function ClaimPaidByCPTCode_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }


            function rcbGroupNum_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGrpName.ClientID %>").set_value("");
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
                if (!Page_ClientValidate("vgClaimPaidByCPTCode")) {
                    args.set_cancel(true);
                }
                else {
                    var ToDate = $find("<%= rdpUpto.ClientID %>").get_selectedDate();
                    var FromDate = $find("<%= rdpFrom.ClientID %>").get_selectedDate();
                    if (ToDate != null && FromDate != null) {
                        PageMethods.CalculatePeriod(ToDate.format("dd-MMM-yyyy"), FromDate.format("dd-MMM-yyyy"), function CalculateMonthPeriod_Success(result) {
                            if (result[0] != "SUCCESS") {
                                alert(result[0]);
                            }
                            else {
                                if (result[1] > 1) {
                                    alert("DOS From and DOS To Date should not exceed one month");
                                    return false;
                                }
                                else {
                                    $find('<%= ralpClaimPaidByCPTCode.ClientID %>').show('<%= tblClaimPaidByCPTCode.ClientID %>');
                                    wsBackStage.GetServerCurrentDate(ServerCurrentDateSuccess, GetServerCurrentDateFailure);
                                }
                            }
                        }, function CalulateMonthPeriod_Failure(result) {
                            alert(result.get_message());
                        });
                    }
                }
            }

            function ServerCurrentDateSuccess(retDate) {
                var rcbGroupNum = $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                var paramList = "";
                if (rcbGroupNum != "") {
                    paramList = "+P_GRP_ID=" + rcbGroupNum;
                }
                var paramList = paramList + "+P_CLM_SOURCE=" + $find("<%= rcbClaimSource.ClientID%>").get_value() + "+P_FROM_DATE=" + $find("<%= rdpFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                    "+P_TO_DATE= " + $find("<%= rdpUpto.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                PageMethods.RunClaimPaidByCPTCode(paramList, RunTelerikReportWithButtonOffSuccess, RunTelerikReportWithButtonOffFailure);               
            }

            function GetServerCurrentDateFailure(retDate) {
                alert(retDate.get_message());
            }


            function RunTelerikReportWithButtonOffSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(result.split("|")[0]);
                }
                $find('<%= ralpClaimPaidByCPTCode.ClientID %>').hide('<%= tblClaimPaidByCPTCode.ClientID %>');
            }

            function RunTelerikReportWithButtonOffFailure(result) {
                $find('<%= ralpClaimPaidByCPTCode.ClientID %>').hide('<%= tblClaimPaidByCPTCode.ClientID %>');
                alert(result.get_message());
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblClaimPaidByCPTCode" runat="server" width="600px">
            <tr>
                <td valign="top" width="100px">
                    <asp:Label ID="lblGroups" runat="server" Text="School#">
                    </asp:Label>
                </td>
                <td valign="top" width="160px">
                    <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td valign="top" colspan="2">
                    <telerik:RadTextBox ID="rtbGrpName" ReadOnly="true" runat="server" Width="350px"
                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top" width="100px">
                    <asp:Label ID="lblDateFrom" runat="server" Text="DOS From">
                    </asp:Label>
                </td>
                <td valign="top" width="160px">
                    <telerik:RadDatePicker ID="rdpFrom" runat="server" Width="110px" MinDate="01-01-1900"
                        MaxDate="01-01-3000">
                        <DateInput ID="diFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManFrom" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvDateFrom" runat="server" ControlToValidate="rdpFrom"
                        ValidationGroup="vgClaimPaidByCPTCode" ErrorMessage="</br>Please select DOS From Date"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                </td>
                <td valign="top" width="70px">
                    <asp:Label ID="lblUpto" runat="server" Text="DOS To">
                    </asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpUpto" runat="server" Width="110px" MinDate="01-01-1900"
                        MaxDate="01-01-3000">
                        <DateInput ID="diupto" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvUpto" runat="server" ControlToValidate="rdpUpto"
                        ValidationGroup="vgClaimPaidByCPTCode" ErrorMessage="</br>Please select DOS To Date"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvDate" runat="server" ControlToCompare="rdpFrom" ControlToValidate="rdpUpto"
                        Operator="GreaterThanEqual" Type="Date" ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please check the Date Range"
                        ValidationGroup="vgClaimPaidByCPTCode">
                    </asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td valign="top" width="100px">
                    <asp:Label ID="lblClmSorce" runat="server" Text="Claim Source">
                    </asp:Label>
                </td>
                <td valign="top" colspan="3">
                    <telerik:RadComboBox ID="rcbClaimSource" runat="server" Width="150px" OnClientKeyPressing="ClaimPaidByCPTCode_OnClientKeyPressing"
                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                        TabIndex="4">
                        <Items>
                            <telerik:RadComboBoxItem runat="server" Text="ADS" Value="ADS" />
                            <telerik:RadComboBoxItem runat="server" Text="COUNSEL" Value="COUNSEL" />
                            <telerik:RadComboBoxItem runat="server" Text="EMR" Value="EMR" />
                            <telerik:RadComboBoxItem runat="server" Text="EXTERNAL" Value="EXTERNAL" />
                            <telerik:RadComboBoxItem runat="server" Text="PM" Value="PM" />
                        </Items>
                    </telerik:RadComboBox>
                    <asp:Label ID="lblClmSourceMan" runat="server" ForeColor="Red" Text="*"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="4" valign="top" align="center">
                    <telerik:RadButton ID="rbPrint" runat="server" ValidationGroup="vgClaimPaidByCPTCode" Width="70px"
                        ToolTip="Enter Value for Print" TabIndex="5" Text="Print" AutoPostBack="false"
                        OnClientClicking="rbPrint_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
        <asp:HiddenField runat="server" ID="hfParam" />
    </div>
    </form>
</body>
</html>
