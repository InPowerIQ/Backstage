<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MBIDLetterGeneration.aspx.vb"
    Inherits="Flex_MBI_ID_LetterGeneration" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmMBILetterGeneration" runat="server">
        <telerik:RadScriptManager ID="rsmMBILetterGeneration" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpMBILetterGeneration" runat="server">
        </telerik:RadAjaxLoadingPanel>
         <telerik:RadAjaxManager ID="ramMBIDLetterGen" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rcbGroup">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblMBILetterGeneration" LoadingPanelID="ralpMBILetterGeneration" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
         </telerik:RadAjaxManager>
        <div>
            <telerik:RadScriptBlock ID="rsbMBILetterGeneration" runat="server">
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

                    var alertFlag = "YES";

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                        var grpname = "";
                        if (sender.get_selectedItem() != null) {
                            grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                        }
                        rtbGroupName.set_value(grpname);
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                    }

                    function rcbGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGroupName.ClientID %>").set_value("");
                            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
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

                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbGroup_OnClientItemsRequested(sender, args) {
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

                    function rcbGroup_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("grpnum"));
                                sender.commitChanges();
                            }
                        }
                    }

                    //Added by R.Surendar on (11-14-2016) To generate the Report.

                    function rbPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgLetterGenration")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%=ralpMBILetterGeneration.ClientID%>").show("<%=tblMBILetterGeneration.ClientID%>");
                            var ParamList = "+P_GRP_ID=" + $find("<%= rcbGroup.ClientID %>").get_value() + "+P_PTY_ID=" + $find("<%= rcbEmployee.ClientID %>").get_value() + "+P_AS_OF_DATE=" + $find("<%= rdpPartAsof.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            //Report Conversion
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunMbiEmpIdLetterReport(ParamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("mbi_emp_id_letter", "PDF", ParamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("mbi_emp_id_letter", "PDF", ParamList, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunMbiEmpIdLetterReport(ParamList, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }
                    function RunReportSuccess(returnMsg) {
                        if (returnMsg.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(returnMsg.split("|")[1]);
                        }
                        $find("<%= ralpMBILetterGeneration.ClientID %>").hide("<%= tblMBILetterGeneration.ClientID %>");
                    }

                    function RunReportFailure(returnMsg) {
                        $find("<%= ralpMBILetterGeneration.ClientID %>").hide("<%= tblMBILetterGeneration.ClientID %>");
                        alert(returnMsg.get_message());
                    }
                    function getRadWindow() {
                        var oWindow = null;
                        if (Window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblMBILetterGeneration" runat="server" style="table-layout: fixed">
                <tr valign="top">
                    <td height="30px" width="100px" align="left" valign="top">
                        <asp:Label ID="lblGrp" runat="server" Text="Group"></asp:Label>
                    </td>
                    <td valign="top" style="width: 20%">
                        <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                            TabIndex="1" Width="150px" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                            OnClientKeyPressing="rcbGroup_OnClientKeyPressing" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                            OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                            AutoPostBack="true" EnableLoadOnDemand="true" HighlightTemplatedItems="true" OnSelectedIndexChanged="rcbGroup_OnSelectedIndexChanged"
                            MarkFirstMatch="true" Filter="StartsWith">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 80px;">
                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 80px;">
                                        #= Text #
                                    </td>
                                    <td align="left" >
                                        #= Attributes.name #     
                                    </td>
                                </tr>
                        </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="MBIDLetterGeneration.aspx" Method="GetGroups">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                        <asp:Label ID="rfvlblGroup" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvGroup" runat="server" ControlToValidate="rcbGroup"
                            ValidationGroup="vgLetterGenration" ErrorMessage="<br>Please select a MBI Group"
                            Display="Dynamic" ForeColor="Red"></asp:RequiredFieldValidator>
                    </td>
                    <td height="30px" width="20px" valign="top" align="left" style="padding-left: 20px;">
                        <asp:Label ID="lblGroupName" runat="server" Text=" Name"></asp:Label>
                    </td>
                    <td valign="top" align="left">
                        <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="320px" onkeydown="PreventBackSpaceTemp(this, event);"
                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr valign="top" style="padding-top: 10px">
                    <td height="30px" width="100px" align="left" valign="top">
                        <asp:Label ID="lblEmployee" runat="server" Text="Employee"></asp:Label>
                    </td>
                    <td valign="top" style="width: 20%">
                        <telerik:RadComboBox ID="rcbEmployee" runat="server" Width="200px" DataValueField="pty_id" DataTextField="emp_name" AppendDataBoundItems="true">
                        <Items>
                            <telerik:RadComboBoxItem Text="Select" Value="" Selected="true" />
                        </Items>
                        </telerik:RadComboBox>                                                       
                    </td>
                    <td style="white-space: nowrap; vertical-align: top;padding-left: 20px;">
                        <asp:Label ID="lblParticipants" runat="server" Text="Participants As of"></asp:Label>
                    </td>
                    <td style="vertical-align: top;">
                        <telerik:RadDatePicker ID="rdpPartAsof" runat="server" MinDate="1900-01-01" MaxDate="3000-01-01"
                            Width="100px">
                            <DateInput ID="diParticipants" TabIndex="2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                DateFormat="MM-dd-yyyy">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblrfvPartAsof" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvPartAsof" runat="server" ControlToValidate="rdpPartAsof"
                            ValidationGroup="vgLetterGenration" InitialValue="" ErrorMessage="Please Enter the Date for Active <br/> Participants as of this date"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </td>
                </tr>
                <tr valign="top">
                    <td colspan="2">
                    </td>
                    <td>
                        <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ToolTip=" Enter value for Print"
                            TabIndex="3" ValidationGroup="vgLetterGenration" OnClientClicking="rbPrint_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                    <td></td>
                    <td></td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfGrpID" runat="server" />
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
