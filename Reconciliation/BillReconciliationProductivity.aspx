<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillReconciliationProductivity.aspx.vb"
    Inherits="Reconciliation_BillReconciliationProductivity" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBillReconProd" runat="server">
    <telerik:RadScriptManager ID="rsmBillReconProd" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpBillReconProd" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbPayBillInfo" runat="server">
        <script language="javascript" type="text/javascript">

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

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

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbUser_OnClientSelectedIndexChanged(sender, eventArgs) {
                if (sender.get_selectedItem() != null) {
                    var rcbUser = sender.get_id();
                    var lbllastName = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                    var lblFirstName = eventArgs.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
                    $find(sender.get_id().replace("rcbUser", "rtbname")).set_value(lbllastName + ", " + lblFirstName);
                }
            }

            function rcbUser_OnClientDropDownOpening(sender, args) {
                if (sender.get_value() == "") {
                    if (document.getElementById("<%= rcbUser.ClientID %>").value == "") {
                        $find("<%= rtbname.ClientID %>").set_value("ALL USER");
                    }
                }
            }

            function rbGetReport_OnClientClicking(sender, args) {
                var todayDate = new Date();
                if (!Page_ClientValidate("valDate")) {
                    args.set_cancel(true);
                }
                else if ((new Date(document.getElementById("<%= rdpFrom.ClientID %>").value) > todayDate) || (new Date(document.getElementById("<%= rdpTo.ClientID %>").value) > todayDate)) {
                    alert("Please Check the Date Range");
                    args.set_cancel(true);
                }
            }
             function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
            function rbGetReport_OnClientClicked(sender, args) {
               
                var fromdate;
                var todate;
                $find("<%= ralpBillReconProd.ClientID%>").show("<%= tblBillReconProd.ClientID%>");
                var username = $find("<%= rcbUser.ClientID%>").get_value();
                if ($find("<%= rdpFrom.ClientID%>").get_selectedDate() != null) {
                    fromdate = $find("<%= rdpFrom.ClientID%>").get_selectedDate().format("dd-MMM-yy");
                }
                else {
                    fromdate = "";
                }
                if ($find("<%= rdpTo.ClientID%>").get_selectedDate() != null) {
                    todate = $find("<%= rdpTo.ClientID%>").get_selectedDate().format("dd-MMM-yy");
                }
                else {
                    todate = "";
                }
                var reporderby = $find("<%= rcbRepOrderBy.ClientID%>").get_value();
                var param = "+P_USER_NAME=" + username + "+P_FROM_DATE=" + fromdate + "+P_UPTO_DATE=" + todate + "+P_SORT_BY=" + reporderby;
                   if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunBillReconProductivityReport(param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                             wsBackStage.GetReportFileName("bill_recon_productivity", "PDF", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                               wsBackStage.GetReportFileName("bill_recon_productivity", "PDF", param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunBillReconProductivityReport(param, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                        
            
            
            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= ralpBillReconProd.ClientID%>").hide("<%= tblBillReconProd.ClientID%>");
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[0]);
                }
            }

            function RunReportFailure(retval) {
                $find("<%= ralpBillReconProd.ClientID%>").hide("<%= tblBillReconProd.CLientID%>");
                alert(retval.get_message());
            }

            function rcbUser_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rcbUser.ClientID %>").clearSelection();
                    $find("<%= rtbname.ClientID %>").set_value("ALL USER");
                }
            }          
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblBillReconProd" runat="server" style="table-layout: fixed;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td width="100px" valign="top">
                                <asp:Label ID="lblUser" runat="server" Text="User"></asp:Label>
                            </td>
                            <td valign="top" width="180px">
                                <telerik:RadComboBox ID="rcbUser" runat="server" DataSourceID="sdsOrgUsr" DropDownWidth="400px"
                                    TabIndex="1" OnClientSelectedIndexChanged="rcbUser_OnClientSelectedIndexChanged"
                                    DataValueField="org_usr_id" OnClientDropDownOpening="rcbUser_OnClientDropDownOpening"
                                    OnClientDropDownClosed="rcbUser_OnClientDropDownClosed" AllowCustomText="true"
                                    DataTextField="username" OnClientKeyPressing="OnClientKeyPressing" Width="90%"
                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                    EmptyMessage="Select" Height="200px" Filter="StartsWith">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 120px;" align="left">
                                                    <asp:Label ID="lblhdrUsrName" runat="server" Text="Username"></asp:Label>
                                                </td>
                                                <td style="width: 120px;" align="left">
                                                    <asp:Label ID="lblHdrlastName" runat="server" Text="Last Name"></asp:Label>
                                                </td>
                                                <td style="width: 120px;" align="left">
                                                    <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 120px;" align="left">
                                                    <asp:Label ID="lblUsrName" runat="server" SkinID="NoBold" Text='<%# Eval("username") %>'></asp:Label>
                                                </td>
                                                <td style="width: 120px;" align="left">
                                                    <asp:Label ID="lbllastName" runat="server" SkinID="NoBold" Text='<%# Eval("last_name") %>'></asp:Label>
                                                </td>
                                                <td style="width: 120px;" align="left">
                                                    <asp:Label ID="lblFirstName" runat="server" SkinID="NoBold" Text='<%# Eval("first_name") %>'></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblorgUsrId" runat="server" Text='<%# Eval("org_usr_id") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                            <td width="65px" valign="top">
                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td width="180px" valign="top">
                                <telerik:RadTextBox ID="rtbname" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" Width="300px">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td width="100px" valign="top">
                                <asp:Label ID="lblTxnFrm" runat="server" Text="Transaction From"></asp:Label>
                            </td>
                            <td valign="top" width="180px">
                                <telerik:RadDatePicker ID="rdpFrom" runat="server" MinDate="01-01-1900" MaxDate="12-31-3000">
                                    <DateInput ID="dirdpFrom" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);" DateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td width="65px" valign="top">
                                <asp:Label ID="lblThrough" runat="server" Text="Through"></asp:Label>
                            </td>
                            <td width="180px" valign="top">
                                <telerik:RadDatePicker ID="rdpTo" runat="server" MinDate="01-01-1900" MaxDate="12-31-3000">
                                    <DateInput ID="dirdpTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="3" onkeydown="PreventBackSpaceTemp(this, event);" DateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpTo" Display="Dynamic"
                                    ForeColor="Red" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpFrom"
                                    ErrorMessage="<br/> Please Check the Date Range" ValidationGroup="valDate">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                        <tr>
                            <td width="100px" valign="top">
                                <asp:Label ID="lblRepOrderBy" runat="server" Text="Report Order By"></asp:Label>
                            </td>
                            <td colspan="4" valign="top" width="180px">
                                <telerik:RadComboBox ID="rcbRepOrderBy" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                    TabIndex="4" EmptyMessage="Select">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="User Name - Txn Date" Value="USERNAME_DATE" />
                                        <telerik:RadComboBoxItem runat="server" Text="Txn Date - User Name" Value="DATE_USERNAME"
                                            Selected="true" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td align="center" colspan="6">
                                <telerik:RadButton ID="rbGetReport" runat="server" Text="Get Report" TabIndex="5"
                                    ValidationGroup="valDate" OnClientClicking="rbGetReport_OnClientClicking" OnClientClicked="rbGetReport_OnClientClicked"
                                    ToolTip="Enter Value for Get Report">
                                </telerik:RadButton>
                                <asp:SqlDataSource ID="sdsOrgUsr" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand=" SELECT
                                              ou.org_usr_id
                                            , ou.username
                                            , ou.last_name 
                                            , ou.first_name
                                        FROM
                                             organization_users ou                                                    
                                       ORDER BY
                                              ou.username"></asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
                 <td>
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
