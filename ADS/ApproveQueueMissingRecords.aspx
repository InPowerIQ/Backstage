<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ApproveQueueMissingRecords.aspx.vb"
    Inherits="ADS_ApproveQueueMissingRecords" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmApproveQueue" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpApproveQueue" runat="server">
        </telerik:RadAjaxLoadingPanel>
       <telerik:RadScriptBlock ID="rsApproveQueue" runat="server">
            <script type="text/javascript" language="javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 38) || (args.get_keyCode() == 40)) {
                        args.set_cancel(true);
                    }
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
                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;  
                        if (evt) {
                            var keyCode = evt.charCode || evt.keyCode;
                            if (keyCode === 8 || keyCode === 13) {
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
                        sender.trackChanges();
                        if (sender.get_items().get_count() == 1) {
                            sender.set_text(sender.get_items().getItem(0).get_attributes().getAttribute("name"));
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
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    return false;
                                }
                                sender.get_items().clear();
                                sender.hideDropDown();
                            }
                        }

                    }
                    else {
                        sender.set_text("");
                        sender.set_value("");
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID%>").set_value("");
                        document.getElementById("<%= hfGroupID.ClientID %>").value = "";
                    }
                    else {
                        $find("<%= rtbGrpName.ClientID%>").set_value(sender.get_highlightedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupID.ClientID %>").value = sender.get_value();
                    }
                }       

                function rcbGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function imgbtnFind_OnClientClick(sender, args) {
                    ucSearchGroup(" g.school_flag='Y' ", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                    $find("<%= rcbGroup.ClientID%>").clearSelection();
                    $find("<%= rcbGroup.ClientID%>").clearItems();
                    $find("<%= rcbGroup.ClientID%>").set_text(GrpNum);
                    $find("<%= rcbGroup.ClientID%>").set_value(GrpID);
                    $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                }


                function rbShowMissingRecords_OnClientClicking(sender, args) {
                    $find("<%=ralpApproveQueue.ClientID %>").show("<%=tblApproveQueue.ClientID %>");
                    PageMethods.GetDate(function DateSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            var paramlist = "+P_GRP_ID=" + document.getElementById("<%= hfGroupId.ClientID %>").value + "+P_APPR_START_DATE=" + result.split("|")[1];
                            PageMethods.Runapprovequeue(paramlist, RunReportSuccess, RunReportFailure);
                            return false;
                        }
                        else {
                            alert(result.split("|")[1]);
                            $find("<%=ralpApproveQueue.ClientID %>").hide("<%=tblApproveQueue.ClientID %>");
                            return false;
                        }
                    }, DateFailure)
                    return false;
                }
                function DateFailure(result) {
                    alert(result.get_messages());
                }

                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[1]);
                    }
                    $find("<%=ralpApproveQueue.ClientID %>").hide("<%=tblApproveQueue.ClientID %>");
                    return false;
                }

                function RunReportFailure(retVal) {
                    $find("<%=ralpApproveQueue.ClientID %>").hide("<%=tblApproveQueue.ClientID %>");
                    alert(retVal.get_message());
                    return false;
                }

                function rbFixMissingRecords_OnClientClicking(sender, args) {
                    $find("<%=ralpApproveQueue.ClientID %>").show("<%=tblApproveQueue.ClientID %>");
                    PageMethods.ApproveQueue(document.getElementById("<%= hfGroupId.ClientID %>").value, ApproveQueueSuccess, ApproveQueueFailure);
                    return false;
                }
                function ApproveQueueSuccess(result) {
                    $find("<%=ralpApproveQueue.ClientID %>").hide("<%=tblApproveQueue.ClientID %>");
                    if (result == "SUCCESS") {
                        alert("Approved Successfully");
                    }
                    else {
                        alert(result);
                    }
                    return false;
                }
                function ApproveQueueFailure(result) {
                    $find("<%=ralpApproveQueue.ClientID %>").hide("<%=tblApproveQueue.ClientID %>");
                    alert(result);
                    return false;
                }
             
            </script>
        </telerik:RadScriptBlock>
        <table id="tblApproveQueue" runat="server">
            <tr>
                <td style="width: 40px; height: 50px">
                    <asp:ImageButton ID="imgbtnFind" runat="server" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                        ToolTip="Search Groups" OnClientClick="return imgbtnFind_OnClientClick(this);" />
                </td>
                <td style="width: 50px">
                    <asp:Label ID="lblGrpNum" runat="server" Text="School :" Width="50px"></asp:Label>
                </td>
                <td style="width: 220px">
                    <telerik:RadComboBox ID="rcbGroup" runat="server" DropDownWidth="400px" AppendDataBoundItems="true"
                        MarkFirstMatch="true" AutoPostBack="false" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" Filter ="StartsWith"
                        Width="200px" DataValueField="grp_id" TabIndex="1" DataTextField="grp_num" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                        OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" EmptyMessage="All Schools"
                        OnClientKeyPressing="rcbGroup_OnClientKeyPressing" onkeydown="PreventBackSpaceTemp(this, event);">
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
                        <WebServiceSettings Path="ApproveQueueMissingRecords.aspx" Method="GetGroup">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                        EmptyMessage="All Schools" ClientEvents-OnKeyPress="RestrictEnterKey" Onkeydown="PreventBackSpaceTemp(this,event;)">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                </td>
                <td colspan="5" style="padding-left: 130px">
                    <telerik:RadButton ID="rbShowMissingRecords" runat="server" Text="Show Missing Records"
                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                        OnClientClicking="rbShowMissingRecords_OnClientClicking" AutoPostBack="false"
                        TabIndex="2" Width="150px">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFixMissingRecords" runat="server" Text="Fix Missing Records"
                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                        OnClientClicking="rbFixMissingRecords_OnClientClicking" AutoPostBack="false" TabIndex="3" Width="150px">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGroupId" runat="server" />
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
