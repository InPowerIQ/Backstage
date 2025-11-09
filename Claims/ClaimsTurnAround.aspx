<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimsTurnAround.aspx.vb"
    Inherits="Claims_ClaimsTurnAround" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmClaimsTurnAround" runat="server" EnablePageMethods="true"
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
    <telerik:RadAjaxLoadingPanel ID="ralpClaimStatus" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramClaimStatus" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblClaimsTurnAround">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblClaimsTurnAround" LoadingPanelID="ralpClaimStatus" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rbsClaimTurnAround" runat="server">
        <script type="text/javascript">
            var alertFlag = "";
            var ClmStaCode = "";
            var completeFlag = "";
            var clmStaID = "";
            var rowIndex = "";


            function pageload() {
                // $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function rcbUser_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbUser_OnClientItemsRequested(sender, args) {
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

            function rcbUser_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    var lastName = args.get_item().get_attributes().getAttribute("last_name");
                    var fistName = args.get_item().get_attributes().getAttribute("first_name");
                    var name = lastName + "," + fistName;
                    $find("<%=rtbClaimName.clientID %>").set_value(name);
                }
            }

            function rcbUser_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbClaimName.ClientID %>").set_value("ALL USERS");
                    sender.clearSelection();
                }
            }

            function rdpReceivedBefore_OnValueChanged(sender, args) {
                if (sender.get_selectedDate() != null) {
                    var FromDate = sender.get_selectedDate().format("dd-MMM-yyyy");
                    PageMethods.GetFromDate(FromDate, GetFromDateSuccess, GetFromDateFailure)
                    function GetFromDateSuccess(result) {
                        if (result != "SUCCESS") {
                            alert(result);
                        }
                    }
                    function GetFromDateFailure(result) {
                        alert(result.get_message());
                    }
                }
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

            function rgClaimTurnAround_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (200 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = 240 + "px";
                }
            }

            function BindClaimsTurnAroundSlot(sender) {
                rowIndex = sender.parentElement.parentElement.parentElement.rowIndex - 1;
                ClmStaCode = $find("<%= rgClaimTurnAround.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_code");
                completeFlag = $find("<%= rgClaimTurnAround.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("complete_flag");
                clmStaID = $find("<%= rgClaimTurnAround.ClientID %>").get_masterTableView().get_dataItems(0)[rowIndex].getDataKeyValue("clm_sta_id");
                $find("<%=rtbCurrentStatus.ClientID %>").set_value(ClmStaCode);
                if (completeFlag == "Y") {
                    $find("<%= rtbCompleted.ClientID %>").set_value("Yes");
                }
                else {
                    $find("<%= rtbCompleted.ClientID %>").set_value("No");
                }
                document.getElementById("<%= hfColumnName.ClientID %>").value = "SLOT";
                document.getElementById("<%=hfClmStaID.ClientID %>").value = clmStaID;
                document.getElementById("<%=hfCompleteFlag.ClientID %>").value = completeFlag;
                document.getElementById("<%=hfClmStaCode.ClientID %>").value = ClmStaCode;
            }

            function rtbSlot1_onclick(sender, args) {
                BindClaimsTurnAroundSlot(sender);
                $find("<%=rtbAgingSlot.ClientID %>").set_value(">10 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 1;

            }
            function rtbSlot2_onclick(sender, args) {
                BindClaimsTurnAroundSlot(sender);
                $find("<%=rtbAgingSlot.ClientID %>").set_value("8-10 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 2;
            }
            function rtbSlot3_onclick(sender, args) {
                BindClaimsTurnAroundSlot(sender);
                $find("<%=rtbAgingSlot.ClientID %>").set_value("7 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 3;
            }

            function rtbSlot4_onclick(sender, args) {
                BindClaimsTurnAroundSlot(sender);
                $find("<%=rtbAgingSlot.ClientID %>").set_value("6 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 4;

            }
            function rtbSlot5_onclick(sender, args) {
                BindClaimsTurnAroundSlot(sender);
                $find("<%=rtbAgingSlot.ClientID %>").set_value("5 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 5;
            }
            function rtbSlot6_onclick(sender, args) {
                BindClaimsTurnAroundSlot(sender);
                $find("<%=rtbAgingSlot.ClientID %>").set_value("1-4 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 6;
            }
            function rtbTotal_onclick(sender, args) {
                BindClaimsTurnAroundSlot(sender);
                $find("<%=rtbAgingSlot.ClientID %>").set_value("Total");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 7;
            }

            function BindTotalSlot() {
                $find("<%=rtbCurrentStatus.ClientID %>").set_value("ALL");
                $find("<%= rtbCompleted.ClientID %>").set_value("");
                document.getElementById("<%= hfColumnName.ClientID %>").value = "TOTAL_SLOT";
                document.getElementById("<%=hfClmStaID.ClientID %>").value = "";
                document.getElementById("<%=hfCompleteFlag.ClientID %>").value = "";
            }

            function rtbTotalSlot1_onclick(sender, args) {
                BindTotalSlot();
                $find("<%=rtbAgingSlot.ClientID %>").set_value(">10 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 1;
            }
            function rtbTotalSlot2_onclick(sender, args) {
                BindTotalSlot();
                $find("<%=rtbAgingSlot.ClientID %>").set_value("8-10 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 2;
            }
            function rtbTotalSlot3_onclick(sender, args) {
                BindTotalSlot();
                $find("<%=rtbAgingSlot.ClientID %>").set_value("7 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 3;
            }
            function rtbTotalSlot4_onclick(sender, args) {
                BindTotalSlot();
                $find("<%=rtbAgingSlot.ClientID %>").set_value("6 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 4;
            }
            function rtbTotalSlot5_onclick(sender, args) {
                BindTotalSlot();
                $find("<%=rtbAgingSlot.ClientID %>").set_value("5 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 5;
            }
            function rtbTotalSlot6_onclick(sender, args) {
                BindTotalSlot();
                $find("<%=rtbAgingSlot.ClientID %>").set_value("1-4 Days");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 6;
            }
            function rtbFtrTotal_onclick(sender, args) {
                BindTotalSlot();
                $find("<%=rtbAgingSlot.ClientID %>").set_value("Total");
                document.getElementById("<%= hfSlotNumber.ClientID %>").value = 7;
            }


            function onRequestStart(sender, args) {
                if ((args.get_eventTarget().indexOf("rbPrintReport") >= 0)) {
                    args.set_enableAjax(false);
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }


            function rbPrintReport_OnClientClicking(sender, args) {
                if ($telerik.findControl(document, "rtbFtrTotal").get_value() == 0) {
                    args.set_cancel(true);
                }
                else {
                    $find('<%= ralpClaimStatus.ClientID %>').show('<%= tblClaimsTurnAround.ClientID %>');
                    //Added by Freeda.S.N for GetServerCurrentDate on(02-Nov-2016)
                    wsBackStage.GetServerCurrentDate(ServerCurrentDateSuccess, GetServerCurrentDateFailure);
                }
            }

            function ServerCurrentDateSuccess(retDate) {
                var pdfName = retDate.format('MMddHmmss');
                var paramList = "";
                var PeriodFrom = $find("<%= rdpReceivedBefore.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                var claimType = $find("<%=rcbFor.ClientID %>").get_value();
                var OrgUserID = $find("<%=rcbUser.ClientID %>").get_value();
                var reportOption = $find("<%= rcbReportOption.ClientID%>").get_value();
                paramList = "+P_RECEIVED_DATE=" + PeriodFrom + "+P_CLAIMS_TYPE=" + claimType + "+P_ORG_USR_ID=" + OrgUserID + "+P_CLM_STA_ID= " + document.getElementById("<%=hfClmStaID.ClientID %>").value + "+P_SLOT_NUMBER=" + document.getElementById("<%=hfSlotNumber.ClientID %>").value + "+P_FROM_DATE=" + PeriodFrom + "+P_COMPLETE_FLAG=" + document.getElementById("<%=hfCompleteFlag.ClientID %>").value + "+P_PARAMETER=" + document.getElementById("<%=hfColumnName.ClientID %>").value;
                if (reportOption == "B") {
                    paramList = paramList + "+P_PRINT_DETAILS=Y" + "+P_PRINT_SUMMARY=Y"
                }
                else {
                    paramList = paramList + "+P_PRINT_DETAILS=N" + "+P_PRINT_SUMMARY=Y"
                }
                //wsBackStage.RunTelerikReportWithButtonOff("ClaimsTurnaround", paramList, "ClaimsTurnaround_" + pdfName, "pdf", RunTelerikReportWithButtonOffSuccess, RunTelerikReportWithButtonOffFailure);
                PageMethods.RunClaimsTurnaroundReport(paramList, RunTelerikReportWithButtonOffSuccess, RunTelerikReportWithButtonOffFailure);
 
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
                $find('<%= ralpClaimStatus.ClientID %>').hide('<%= tblClaimsTurnAround.ClientID %>');
            }
            function RunTelerikReportWithButtonOffFailure(result) {
                $find('<%= ralpClaimStatus.ClientID %>').hide('<%= tblClaimsTurnAround.ClientID %>');
                alert(result.get_message());
            }

            function rbGetSummary_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgReceivedBefore")) {
                    args.set_cancel(true);
                }
                else {
                    $find("<%=rtbAgingSlot.ClientID %>").set_value("");
                    $find("<%=rtbCurrentStatus.ClientID %>").set_value("");
                    $find("<%= rtbCompleted.ClientID %>").set_value("");
                    document.getElementById("<%= hfColumnName.ClientID %>").value = "";
                    document.getElementById("<%=hfClmStaID.ClientID %>").value = "";
                    document.getElementById("<%=hfCompleteFlag.ClientID %>").value = "";
                    document.getElementById("<%= hfSlotNumber.ClientID %>").value = "";
                    document.getElementById("<%=hfClmStaCode.ClientID %>").value = "";
                    //Added by Freeda.S.N for GetServerCurrentDate on(02-Nov-2016)
                    wsBackStage.GetServerCurrentDate(GetServerCurrentDateSuccess, GetServerCurrentDateFailure);
                }
            }

            function GetServerCurrentDateSuccess(retDate) {
                var OpenPdf = retDate;
                if ($find("<%= rdpReceivedBefore.ClientID %>").get_selectedDate() > OpenPdf) {
                    alert("Please Check the Date Range");
                    $find("<%=btnClaimsTurnAround.ClientID %>").click();
                    return false;
                }
            }

            function GetServerCurrentDateFailure(retVal) {
                alert(retVal.get_message());
            }
           

            //
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblClaimsTurnAround" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <table id="tblUser" runat="server">
                        <tr>
                            <td valign="top" style="width: 30px">
                                <asp:Label ID="lblUser" runat="server" Text="User">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 180px">
                                <telerik:RadComboBox ID="rcbUser" runat="server" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                    EmptyMessage="" Filter="StartsWith" DropDownWidth="360px" AutoPostBack="false"
                                    TabIndex="1" MarkFirstMatch="true" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbUser_OnClientItemsRequesting"
                                    AppendDataBoundItems="true" DataTextField="username" OnClientSelectedIndexChanged="rcbUser_OnClientSelectedIndexChanged"
                                    OnClientDropDownClosed="rcbUser_OnClientDropDownClosed" DataValueField="org_usr_id"
                                    OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequested="rcbUser_OnClientItemsRequested">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 120px;">
                                                    <asp:Label ID="lblUserName" runat="server" Text="Username">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 120px;">
                                                    <asp:Label ID="lblLastName" runat="server" Text="Last Name">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 120px;">
                                                    <asp:Label ID="lblFirstName" runat="server" Text="First Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" valign="top" style="width: 120px;">
                                                #= Text #
                                            </td>
                                            <td align="left" valign="top" style="width: 120px;">
                                                #= Attributes.first_name #
                                            </td>
                                            <td align="left" valign="top" style="width:120x;">
                                                #= Attributes.last_name #
                                            </td>
                                        </tr>
                                    </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetOrganizationUser">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top" style="width: 70px">
                                <asp:Label ID="lblClaimName" runat="server" Text="Name">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 270px">
                                <telerik:RadTextBox ID="rtbClaimName" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="230px" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 20px">
                                <asp:Label ID="lblAsOf" runat="server" Text="As Of">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 130px">
                                <telerik:RadTextBox ID="rtbAsOf" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="2" Width="150px" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="width: 30px">
                                <asp:Label ID="lblFor" runat="server" Text="For"></asp:Label>
                            </td>
                            <td valign="top" style="width: 180px">
                                <telerik:RadComboBox ID="rcbFor" runat="server" AppendDataBoundItems="true" Filter="StartsWith"
                                    TabIndex="3" MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                    OnClientKeyPressing="OnClientKeyPressing">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All Claims" Value="A" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Pending Only" Value="P" />
                                        <telerik:RadComboBoxItem runat="server" Text="Exclude Pendings" Value="E" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top" style="width: 100px">
                                <asp:Label ID="lblReceivedBefore" runat="server" Text="Received Before:"></asp:Label>
                            </td>
                            <td valign="top" style="width: 200px">
                                <telerik:RadDatePicker ID="rdpReceivedBefore" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                    Width="100px" MaxDate="01-01-3000" MinDate="01-01-1800">
                                    <DateInput ID="diReceivedBefore" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                        <ClientEvents OnValueChanged="rdpReceivedBefore_OnValueChanged" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfReceivedBefore" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br>
                                <asp:RequiredFieldValidator ID="rfvReceivedBefore" runat="server" ControlToValidate="rdpReceivedBefore"
                                    Display="Dynamic" ErrorMessage="Please enter Received Before" ForeColor="Red" ValidationGroup="vgReceivedBefore"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbGetSummary" runat="server" Text="Get Summary" ToolTip="Enter value for Get Summary"
                                    TabIndex="5" OnClientClicking="rbGetSummary_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblClaimsTurnAround" runat="server" Text="UnPaid Claim Status Summary in Days"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgClaimTurnAround" runat="server" Width="950px" GridLines="None"
                                    AllowFilteringByColumn="false" ShowFooter="true">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgClaimTurnAround_OnGridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="complete_flag,clm_sta_code"
                                        ClientDataKeyNames="complete_flag,clm_sta_code,clm_sta_id">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="Current Status">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCurrentStatus" runat="server" SkinID="NoBold" Text='<%# Eval("clm_sta_code") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Completed?">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCompleted" runat="server" SkinID="NoBold" Text='<%# IIf(Eval("complete_flag")="Y","Yes","No") %>'></asp:Label>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <asp:Label ID="lblFtrTotal" runat="server" SkinID="NoBold" Text="TOTAL"></asp:Label>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText=">10">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbSlot1" runat="server" Width="90px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbSlot1_onclick(this, event);"
                                                        Text='<%# Eval("slot1") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbTotalSlot1" runat="server" Width="90px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbTotalSlot1_onclick(this, event);" Style="text-align: right; font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="8-10">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbSlot2" runat="server" Width="90px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbSlot2_onclick(this, event);"
                                                        Text='<%# Eval("slot2") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbTotalSlot2" runat="server" Width="90px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbTotalSlot2_onclick(this, event);" Style="text-align: right; font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="7">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbSlot3" runat="server" Width="90px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbSlot3_onclick(this, event);"
                                                        Text='<%# Eval("slot3") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbTotalSlot3" runat="server" Width="90px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbTotalSlot3_onclick(this, event);" Style="text-align: right; font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="6">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbSlot4" runat="server" Width="90px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbSlot4_onclick(this, event);"
                                                        Text='<%# Eval("slot4") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbTotalSlot4" runat="server" Width="90px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbTotalSlot4_onclick(this, event);" Style="text-align: right; font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="5">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbSlot5" runat="server" Width="90px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbSlot5_onclick(this, event);"
                                                        Text='<%# Eval("slot5") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbTotalSlot5" runat="server" Width="90px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbTotalSlot5_onclick(this, event);" Style="text-align: right; font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="1-4">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbSlot6" runat="server" Width="90px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbSlot6_onclick(this, event);"
                                                        Text='<%# Eval("slot6") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbTotalSlot6" runat="server" Width="90px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbTotalSlot6_onclick(this, event);" Style="text-align: right; font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Total">
                                                <ItemTemplate>
                                                    <telerik:RadTextBox ID="rtbTotal" runat="server" Width="90px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" onclick="rtbTotal_onclick(this, event);"
                                                        Text='<%# Eval("TotalSlot") %>' Style="text-align: right">
                                                    </telerik:RadTextBox>
                                                </ItemTemplate>
                                                <FooterTemplate>
                                                    <telerik:RadTextBox ID="rtbFtrTotal" runat="server" Width="90px" ReadOnly="true"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        onclick="rtbFtrTotal_onclick(this, event);" Style="text-align: right; background-color: Yellow;
                                                        font-weight: bold">
                                                    </telerik:RadTextBox>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                                <FooterStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsClaimTurnAround" runat="server" ProviderName="System.Data.OracleClient">
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="width: 100px">
                                <asp:Label ID="lblCurrentStatus" runat="server" Text="Current Status"></asp:Label>
                            </td>
                            <td valign="top" style="width: 200px">
                                <telerik:RadTextBox ID="rtbCurrentStatus" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 70px">
                                <asp:Label ID="lblCompleted" runat="server" Text="Completed?"></asp:Label>
                            </td>
                            <td valign="top" style="width: 110px">
                                <telerik:RadTextBox ID="rtbCompleted" runat="server" Width="90px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 65px">
                                <asp:Label ID="lblAgingSlot" runat="server" Text="Aging Slot"></asp:Label>
                            </td>
                            <td valign="top" style="width: 200px">
                                <telerik:RadTextBox ID="rtbAgingSlot" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="width: 100px">
                                <asp:Label ID="lblReportOption" runat="server" Text="Report Option"></asp:Label>
                            </td>
                            <td valign="top" style="width: 150px">
                                <telerik:RadComboBox ID="rcbReportOption" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="Summary Only" Value="S" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Summary and Details" Value="B" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top" style="width: 100px">
                                <telerik:RadButton ID="rbPrintReport" runat="server" Text="Print Report" AutoPostBack="false"
                                    OnClientClicking="rbPrintReport_OnClientClicking" ToolTip="Enter value for Print Report">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfParam" runat="server" Value="" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfColumnName" runat="server" />
                    <asp:HiddenField ID="hfSlotNumber" runat="server" />
                    <asp:HiddenField ID="hfClmStaID" runat="server" />
                    <asp:HiddenField ID="hfCompleteFlag" runat="server" />
                    <asp:HiddenField ID="hfClmStaCode" runat="server" />
                    <telerik:RadButton ID="btnClaimsTurnAround" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
     
    </form>
</body>
</html>
