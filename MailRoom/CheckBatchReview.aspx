<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CheckBatchReview.aspx.vb"
    Inherits="MailRoom_CheckBatchReveiew" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmChkBatch" runat="server">
    <telerik:RadScriptManager ID="rsmChkBatReview" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpChkBatReview" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbChkBatReview" runat="server">
        <script type="text/javascript" language="javascript">

            var alertFlag = "YES";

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

            function radComboBox_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                        sender.commitChanges();
                    }
                }
            }

            function rcbBatch_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbBatName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("batch_name"));
                    $find("<%= rdpBatchDate.ClientID %>").get_dateInput().set_value(args.get_item().get_attributes().getAttribute("batch_date"));
                    document.getElementById('<%= hfChkBatID.ClientID %>').value = sender.get_value();
                }
            }

            function rcbBatch_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbBatName.ClientID %>").set_value("");
                    $find("<%= rdpBatchDate.ClientID %>").set_selectedDate("");
                    document.getElementById('<%= hfChkBatID.ClientID %>').value = "";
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

            function rcbBatch_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbBatch_OnClientItemsRequested(sender, args) {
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function rbReview_OnClientClicked(sender, args) {
                $find('<%= ralpChkBatReview.ClientID %>').show('<%= tblChkBatReview.ClientID %>');
                var paramList = "+P_CHK_BAT_ID=" + document.getElementById("<%= hfChkBatID.ClientID %>").value +
                                "+P_THRESHOLD=" + $find("<%= rntbThreshold.ClientID %>").get_value() +
                                "+P_PRINT_OPTION=" + $find("<%= rcbPrintSection.ClientID %>").get_value() +
                                "+P_ORDERBY=" + $find("<%= rcbRepOrder.ClientID %>").get_value();
                 // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                // If NewTechnolgy and rdf radio buttons are created
                var ReportName = "ChkBatchReview";
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunCheckBatchReviewReport(ReportName, paramList, RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("chk_batch_review", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("chk_batch_review", "PDF", paramList, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunCheckBatchReviewReport(ReportName, paramList, RunReportSuccess, RunReportFailure);
                    }
                }
            }


            function RunReportSuccess(retval) {

                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find('<%= ralpChkBatReview.ClientID %>').hide('<%= tblChkBatReview.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpChkBatReview.ClientID %>').hide('<%= tblChkBatReview.ClientID %>');
                alert(retval.get_message())
            }
            // -- End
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
        <table id="tblChkBatReview" cellpadding="3" cellspacing="2" runat="server" style="table-layout: fixed;
            white-space: nowrap">
            <tr>
                <td width="100px">
                    <asp:Label ID="lblBatchNo" runat="server" Text="Batch No"></asp:Label>
                </td>
                <td>
                    <telerik:RadComboBox ID="rcbBatch" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                        Filter="StartsWith"  MarkFirstMatch="true" Width="180px" EnableVirtualScrolling="true"
                        EnableLoadOnDemand="true" Height="300px" TabIndex="1" AutoPostBack="false" DropDownWidth="680px" DataValueField="chk_bat_id"
                        DataTextField="chk_bat_id" OnClientItemsRequesting="rcbBatch_OnClientItemsRequesting"
                        OnClientDropDownClosed="rcbBatch_OnClientDropDownClosed" OnClientKeyPressing="radComboBox_OnClientKeyPressing"
                        OnClientSelectedIndexChanged="rcbBatch_OnClientSelectedIndexChanged" OnClientItemsRequested="rcbBatch_OnClientItemsRequested">                        
                        <HeaderTemplate>
                            <table width="100%" style="table-layout: fixed">
                                <tr>
                                    <td style="width: 100px">
                                        <asp:Label ID="lblBatID" runat="server" Text="Batch ID"></asp:Label>
                                    </td>
                                    <td style="width: 200px">
                                        <asp:Label ID="lblName" runat="server" Text="Batch Name"></asp:Label>
                                    </td>
                                    <td style="width: 100px;">
                                        <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                                    </td>
                                    <td style="width: 100px">
                                        <asp:Label ID="lblBatchStatus" runat="server" Text="Batch Status"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblPrcsDate" runat="server" Text="Process Through Date"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                            <table width="100%" style="table-layout: fixed">
                                <tr>
                                    <td style="width: 100px">
                                            #= Text #
                                    </td>
                                    <td style="width: 200px">
                                            #= Attributes.batch_name #
                                    </td>
                                    <td style="width: 100px">
                                            #= Attributes.batch_date #
                                    </td>
                                    <td style="width: 100px">
                                            #= Attributes.batch_status #
                                    </td>
                                    <td>
                                            #= Attributes.process_through_date #
                                    </td>   
                                </tr>
                            </table>
                        </ClientItemTemplate>                        
                        <WebServiceSettings Path="CheckBatchReview.aspx" Method="getCheckBatch">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblBatchName" runat="server" Text="Batch Name"></asp:Label>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbBatName" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="300px" ReadOnly="true">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpBatchDate" runat="server" MinDate="01-01-1900" Width="100px" Enabled="false"
                        MaxDate="01-01-3000">
                        <DateInput ID="diBatchDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" ReadOnly="true"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" Enabled="false">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblThreshold" runat="server" Text="Threshold"></asp:Label>
                </td>
                <td>
                    <telerik:RadNumericTextBox ID="rntbThreshold" TabIndex="4" runat="server" NumberFormat-DecimalDigits="2"
                        Width="180px" EnabledStyle-HorizontalAlign="Right" onkeydown="PreventBackSpaceTemp(this, event);"
                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="10">
                    </telerik:RadNumericTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblFrmChkDate" runat="server" Text="From Check Date"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpFromChkDate" runat="server" MinDate="01-01-1900" Width="100px"
                        MaxDate="01-01-3000">
                        <DateInput ID="diFromChkDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="5"
                            ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblReportOrder" runat="server" Text="Report Order"></asp:Label>
                </td>
                <td>
                    <telerik:RadComboBox ID="rcbRepOrder" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                        Filter="StartsWith" OnClientKeyPressing="radComboBox_OnClientKeyPressing" TabIndex="6"
                        Width="180px">
                        <Items>
                            <telerik:RadComboBoxItem runat="server" Text="Check Number" Value="NUMBER" Selected="true" />
                            <telerik:RadComboBoxItem runat="server" Text="Bank Code" Value="BANK_CODE" />
                            <telerik:RadComboBoxItem runat="server" Text="Bank Name" Value="BANK_NAME" />
                            <telerik:RadComboBoxItem runat="server" Text="Check Amount" Value="AMOUNT" />
                            <telerik:RadComboBoxItem runat="server" Text="Payee SSN" Value="PAYEE_SSN" />
                            <telerik:RadComboBoxItem runat="server" Text="Payee Name" Value="PAYEE_NAME" />
                            <telerik:RadComboBoxItem runat="server" Text="" Value="" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblPrntSeletion" runat="server" Text="Print Selection"></asp:Label>
                </td>
                <td>
                    <telerik:RadComboBox ID="rcbPrintSection" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                        Filter="StartsWith" OnClientKeyPressing="radComboBox_OnClientKeyPressing" TabIndex="7"
                        Width="180px">
                        <Items>
                            <telerik:RadComboBoxItem runat="server" Text="Above or Equal Threshold" Value="A" />
                            <telerik:RadComboBoxItem runat="server" Text="Below Threshold" Value="B" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td style="padding-top: 15px">
                    <telerik:RadButton ID="rbReview" runat="server" Text="Review" TabIndex="8" AutoPostBack="false"
                        OnClientClicked="rbReview_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfChkBatID" runat="server" />
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
