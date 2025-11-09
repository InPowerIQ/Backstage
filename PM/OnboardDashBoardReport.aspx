<%@ Page Language="VB" AutoEventWireup="false" CodeFile="OnboardDashBoardReport.aspx.vb"
    Inherits="PM_OnboardDashBoardReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmOnboardDashBoardReport" runat="server">
    <telerik:RadScriptManager ID="rsmOnboardReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpOnboardReport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbOnboardReport" runat="server">
        <script type="text/javascript" language="javascript">
            var alertFlag = "YES";

            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function pageLoad() {                
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });              
            }


            function rbGenerateReport_OnClientClicked(sender, args) {
                $find("<%= ralpOnboardReport.ClientID %>").show("<%= tblOnboardReport.ClientID %>");
                var paramList = "+P_GRP_ID=" + $find("<%= rcbGroup.ClientID %>").get_value() + "+P_WF_PROCESS_ID=" + $find("<%= rcbProcess.ClientID %>").get_value();
                PageMethods.RunDashboardReport(paramList, RunReportSuccess, RunReportFailure);
                return false;
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find("<%= ralpOnboardReport.ClientID %>").hide("<%= tblOnboardReport.ClientID %>");
            }

            function RunReportFailure(retval) {
                $find("<%= ralpOnboardReport.ClientID %>").hide("<%= tblOnboardReport.ClientID %>");
                alert(retval.get_message());
            }

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                 args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGrpName.ClientID%>").set_value("");
                }
            }

            function rcbGroup_SelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbGrpName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                }
            }
            
            function rcb_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbGroup_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    sender.trackChanges();
                    if (sender.get_items().get_count() == 1) {
                        sender.set_text(sender.get_items().getItem(0).get_text());
                        sender.set_value(sender.get_items().getItem(0).get_value());                       
                    }                   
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

            function rcbProcess_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbProcessDesc.ClientID %>").set_value("");
                }
            }

            function rcbProcess_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbProcess_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    sender.trackChanges();
                    if (sender.get_items().get_count() == 1) {
                        sender.set_text(sender.get_items().getItem(0).get_attributes().getAttribute("process_desc"));
                        sender.set_value(sender.get_items().getItem(0).get_value());
                   }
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
                $find("<%= ralpOnboardReport.ClientID %>").hide("<%= tblOnboardReport.ClientID %>");
            }

            function rcbProcess_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbProcessDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("process_desc"));
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblOnboardReport" runat="server">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblGroup" runat="server" Text="School :"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" Width="200px" DropDownWidth="400px" DataValueField="grp_id" TabIndex="1" EnableLoadOnDemand="true"
                    DataTextField="grp_name" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" MarkFirstMatch="true"  
                    OnClientSelectedIndexChanged="rcbGroup_SelectedIndexChanged" OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientItemsRequested="rcbGroup_OnClientItemsRequested" 
                    EmptyMessage ="All Schools" ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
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
                                                        <td align="left" style="width: 80px;">
                                                            #= Text #
                                                        </td>
                                                        <td align="left" >
                                                            #= Attributes.name #     
                                                        </td>
                                                    </tr>
                                                </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="OnboardDashBoardReport.aspx" Method="GetGroup">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                        ClientEvents-OnKeyPress="RestrictEnterKey" Onkeydown="PreventBackSpaceTemp(this,event;)">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblNextProcess" runat="server" Text="Process :"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbProcess" runat="server" AppendDataBoundItems="true" Width="200px"
                        DropDownWidth="600px" TabIndex="2" AutoPostBack="false" EnableLoadOnDemand="true"  EmptyMessage ="All Process"
                        DataValueField="wf_process_id" DataTextField="process_code" EnableTextSelection="true" OnClientItemsRequesting="rcbProcess_OnClientItemsRequesting"
                        ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbProcess_OnClientDropDownClosed"
                        OnClientItemsRequested="rcbProcess_OnClientItemsRequested" OnClientKeyPressing="rcb_OnClientKeyPressing"
                        HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbProcess_OnClientSelectedIndexChanged">
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 150px;" valign="top">
                                        <asp:Label ID="lblNxtEntity" runat="server" Text="Entity">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 150px;" valign="top">
                                        <asp:Label ID="lblNxtProcesscode" runat="server" Text="Code">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 250px;" valign="top">
                                        <asp:Label ID="lblNxtProcessDesc" runat="server" Text="Description">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                                    <table>
                                        <tr>
                                           <td align="left" valign="top" style="width: 150px;">
                                                #= Attributes.entity_type #
                                            </td>
                                            <td align="left" valign="top" style="width: 150px;">
                                              #= Text #
                                           </td>
                                          <td align="left" valign="top" style="width: 250px;">
                                            #= Attributes.process_desc #
                                          </td>
                                        </tr>
                                 </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="OnboardDashBoardReport.aspx" Method="GetProcess">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
                <td valign="top" style="width: 180px">
                    <telerik:RadTextBox ID="rtbProcessDesc" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                        onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" Width="300px" Enabled="false">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="3" valign="top" align="center" style="padding-top: 15px;">
                    <telerik:RadButton ID="rbGenerateReport" runat="server" AutoPostBack="false" TabIndex="3" Text="Generate"
                        OnClientClicked="rbGenerateReport_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
