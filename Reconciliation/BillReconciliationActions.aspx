<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillReconciliationActions.aspx.vb"
    Inherits="Reconciliation_BillReconciliationActions" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucReconciliationGroup.ascx" TagName="ucReconciliationGroup"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucReconciliationCarrier.ascx" TagName="ucReconciliationCarrier"
    TagPrefix="UC" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .clsBorderTd
        {
            border: #cbdff2 1px solid;
        }
    </style>
</head>
<body>
    <form id="formBillReconciliationActions" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmBillReconciliationActions" runat="server" EnablePageMethods="true"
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
        <telerik:RadAjaxLoadingPanel ID="ralBillReconciliationActions" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbBillReconciliationActions" runat="server">
            <script type="text/javascript" language="javascript">
                var alertFlag = "YES";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrp.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                        document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrp.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = "";
                        $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").clearSelection();
                        $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").get_items().clear();
                        $find("<%= rtbCarrier.ClientID %>").set_value("");
                    }
                }

                function rcbCarrier_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbCarrier.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    }
                }

                function rcbCarrier_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbCarrier.ClientID %>").set_value("");
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbBilRecChgCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var RecChgDesc = args.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                        $find(sender.get_id().replace("rcbBilRecChgCode", "rtbRecChgDesc")).set_value(RecChgDesc);

                    }
                }

                function rcbBilRecChgCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.set_value("");
                        $find("<%= rtbRecChgDesc.ClientID %>").set_value("");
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
                function rbPrint_OnClientClicking(sender, args) {
                  
                  if (!Page_ClientValidate("valReconAction")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find('<%= ralBillReconciliationActions.ClientID %>').show('<%= tblBillReconciliationActions.ClientID%>');
                        var rcbGroup = $find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value();
                        var rcbCarrier = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").get_value();
                        var startDate;
                        if ($find("<%= rdpStartDate.ClientID %>").get_selectedDate() != null) {
                            startDate = $find("<%= rdpStartDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        else {
                            startDate = "";
                        }
                        var endDate;
                        if ($find("<%= rdpEndDate.ClientID %>").get_selectedDate() != null) {
                            endDate = $find("<%= rdpEndDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        else {
                            endDate = "";
                        }
                        var rcbStatus = $find("<%= rcbStatus.ClientID %>").get_value();
                        var rcbBilRecChgCode = $find("<%= rcbBilRecChgCode.ClientID %>").get_value();
                        var rcbUserActionStatus = $find("<%= rcbUserActionStatus.ClientID %>").get_value();
                        var rcbECSBillType = $find("<%= rcbECSBillType.ClientID %>").get_value();
                        if (document.getElementById("<%= chkCobra.ClientID %>").checked) {
                            var param = "+P_GRP_ID=" + rcbGroup + "+P_CARRIER_PTY_ID=" + rcbCarrier + "+P_BILL_START_DATE=" + startDate + "+P_BILL_END_DATE=" + endDate + "+P_BRH_STATUS=" + rcbStatus + "+P_BIL_REC_CHG_ID=" + rcbBilRecChgCode + "+P_USER_ACTION_STATUS=" + rcbUserActionStatus + "+P_ECS_COBRA_FLAG=" + "Y" + "+P_ECS_BILL_TYPE=" + rcbECSBillType;
                        }
                        else {
                            var param = "+P_GRP_ID=" + rcbGroup + "+P_CARRIER_PTY_ID=" + rcbCarrier + "+P_BILL_START_DATE=" + startDate + "+P_BILL_END_DATE=" + endDate + "+P_BRH_STATUS=" + rcbStatus + "+P_BIL_REC_CHG_ID=" + rcbBilRecChgCode + "+P_USER_ACTION_STATUS=" + rcbUserActionStatus + "+P_ECS_BILL_TYPE=" + rcbECSBillType;
                        }
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.CarrierBillReconAction(param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("carrier_bill_recon_action", "PDF", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }

                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("carrier_bill_recon_action", "PDF", param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.CarrierBillReconAction(param, RunReportSuccess, RunReportFailure);
                            }

                        }
                    }
                }
                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%= ralBillReconciliationActions.ClientID %>').hide('<%= tblBillReconciliationActions.ClientID %>');
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find('<%= ralBillReconciliationActions.ClientID %>').hide('<%= tblBillReconciliationActions.ClientID %>');
                        alert(retval.split("|")[0]);
                    }
                }

                function RunReportFailure(retval) {
                    $find('<%= ralBillReconciliationActions.ClientID %>').hide('<%= tblBillReconciliationActions.ClientID %>');
                    alert(retval.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblBillReconciliationActions" style="table-layout: fixed" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" height="25px" width="120px" align="left">
                                            <asp:Label ID="lblGrp" runat="server" Text="Group" Width="110px"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <UC:ucReconciliationGroup ID="ucReconciliationGroup" runat="server" />
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbGrp" runat="server" ReadOnly="true" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" height="25px">
                                            <asp:Label ID="lblCarrier" runat="server" Text="Carrier" Width="110px"></asp:Label>
                                        </td>
                                        <td>
                                            <UC:ucReconciliationCarrier ID="ucReconciliationCarrier" runat="server" />
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbCarrier" runat="server" ReadOnly="true" Width="300px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" height="25px">
                                            <asp:Label ID="lblECSBillType" runat="server" Text="ECS Bill Type"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbECSBillType" runat="server" EmptyMessage="Select" DataValueField="code"
                                                DataSourceID="sdsECSBillType" DataTextField="code" TabIndex="3" Width="150px"
                                                EnableLoadOnDemand="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                AppendDataBoundItems="true">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" width="150px" valign="top">
                                                                <asp:Label ID="lblECSBillType" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="white-space: nowrap; width: 100%">
                                            <asp:Label ID="lblRecon" runat="server" Text="Reconciliation Status" Width="110px"></asp:Label>
                                        </td>
                                        <td valign="top" width="160px">
                                            <telerik:RadComboBox ID="rcbStatus" runat="server" Width="150px" Filter="StartsWith"
                                                EnableLoadOnDemand="true" TabIndex="4" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select" DataSourceID="sdsrcbStatus"
                                                DataTextField="status" DataValueField="status">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" width="150px" valign="top">
                                                                <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" height="25px">
                                            <asp:Label ID="lblUserActionStatus" runat="server" Text="User Action Status" Width="110px"></asp:Label>
                                        </td>
                                        <td valign="top" width="160px">
                                            <telerik:RadComboBox ID="rcbUserActionStatus" runat="server" Width="150px" EmptyMessage="Select"
                                                TabIndex="5" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                                EnableLoadOnDemand="true" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                DropDownWidth="150px" DataSourceID="sdsrcbUserActionStatus" DataTextField="user_action_status"
                                                DataValueField="user_action_status">
                                                <HeaderTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td align="left" width="150px" valign="top">
                                                                <asp:Label ID="lblUsrActionStatus" runat="server" Text="User Action Status"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top">
                                            <asp:CheckBox ID="chkCobra" runat="server" TabIndex="6" Text="Cobra Only ?" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" height="25px" style="white-space: nowrap; width: 100%">
                                            <asp:Label ID="lblRecChargCode" runat="server" Text="Reconciliation Change Code"
                                                Width="155px"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbBilRecChgCode" runat="server" DataSourceID="sdsBillReconChangeCode"
                                                Width="150px" DataTextField="bil_rec_chg_code" DataValueField="bil_rec_chg_id"
                                                HighlightTemplatedItems="true" Height="180px" EnableLoadOnDemand="true" AppendDataBoundItems="True"
                                                TabIndex="7" MarkFirstMatch="true" EmptyMessage="Select" Filter="StartsWith"
                                                OnClientDropDownClosed="rcbBilRecChgCode_OnClientDropDownClosed" ChangeTextOnKeyBoardNavigation="true"
                                                DropDownWidth="450px" OnClientSelectedIndexChanged="rcbBilRecChgCode_OnClientSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 150px; vertical-align : top " align="left" >
                                                                <asp:Label ID="lblHdrchgCode" runat="server" Text="Bill Rec Chg Code"></asp:Label>
                                                            </td>
                                                            <td style="vertical-align: top" align="left">
                                                                <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 150px; vertical-align: top" align="left">
                                                                <asp:Label ID="lblChgCode" runat="server" SkinID="NoBold" Text='<%# Eval("bil_rec_chg_code") %>'></asp:Label>
                                                            </td>
                                                            <td style="vertical-align: top" align="left">
                                                                <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbRecChgDesc" runat="server" ReadOnly="true" Width="300px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <fieldset class="clsBorderTd">
                                    <legend>
                                        <asp:Label ID="lblECSBillPeriod" runat="server" Text="ECS Bill Period"></asp:Label></legend>
                                    <table>
                                        <tr>
                                            <td style="padding-left: 150px" valign="top" align="right">
                                                <asp:Label ID="lblStdate" runat="server" Text="Start Date" Width="60px"></asp:Label>
                                            </td>
                                            <td valign="top" width="110px" align="right">
                                                <telerik:RadDatePicker ID="rdpStartDate" runat="server" MinDate="01-01-1900" MaxDate="12-31-3000"
                                                    Width="100px">
                                                    <DateInput ID="diStartDate" DateFormat="MM-dd-yyyy" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        TabIndex="8">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                            <td valign="top" width="50px" align="right">
                                                <asp:Label ID="lblEndDate" runat="server" Text="End Date" Width="65px"></asp:Label>
                                            </td>
                                            <td valign="top" width="110px" align="right">
                                                <telerik:RadDatePicker ID="rdpEndDate" runat="server" MinDate="01-01-1900" MaxDate="12-31-3000"
                                                    Width="100px">
                                                    <DateInput ID="diEndDate" DateFormat="MM-dd-yyyy" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        TabIndex="9">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpEndDate"
                                                    ForeColor="Red" Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpStartDate"
                                                    ErrorMessage="<br/> Invalid date range" ValidationGroup="valReconAction">
                                                </asp:CompareValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                            <td valign="bottom">
                                <telerik:RadButton ID="rbPrint" TabIndex="10" runat="server" Text="Print" Width="80px"
                                    OnClientClicking="rbPrint_OnClientClicking" ValidationGroup="valReconAction"
                                    ToolTip="Enter value for print">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfGrpID" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:SqlDataSource ID="sdsECSBillType" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                                      bil_typ_code  code
                                                        , bil_typ_id    
	                                               FROM
	                                                    bill_types                                           
                                                 "></asp:SqlDataSource>
                            </td>
                            <td>
                                <asp:SqlDataSource ID="sdsBillReconChangeCode" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                                      bil_rec_chg_code  
                                                        , description  
                                                        , bil_rec_chg_id
	                                                FROM
	                                                    bill_recon_change_codes 
                                                    ORDER BY
                                                        bil_rec_chg_code  "></asp:SqlDataSource>
                            </td>
                            <td>
                                <asp:SqlDataSource ID="sdsrcbStatus" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand=" SELECT DISTINCT
                                                        brh.status
                                                    FROM 
                                                        bill_reconciliation_hdrs brh
                                                    ORDER BY
                                                        brh.status
                                                  "></asp:SqlDataSource>
                            </td>
                            <td>
                                <asp:SqlDataSource ID="sdsrcbUserActionStatus" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT DISTINCT 
                                                        USER_ACTION_STATUS 
                                                    FROM 
                                                        bill_reconciliation_details
                                                    ORDER BY
                                                        user_action_status
                                               "></asp:SqlDataSource>
                            </td>
                        </tr>
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
                    </table>
                </td>
                 <td>
                     <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
