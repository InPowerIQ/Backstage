<%@ Page Language="VB" AutoEventWireup="false" CodeFile="HRReminderEmails.aspx.vb"
    Inherits="Payroll_HRReminderEmails" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmRemEmail" runat="server">
    <telerik:RadScriptManager ID="rsmRemEmail" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpHRRemEmail" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramRemEmail" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="btnHidden">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblRemEmail" LoadingPanelID="ralpHRRemEmail" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rtvRemEmail">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblRemEmail" LoadingPanelID="ralpHRRemEmail" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbRemEmail" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            //  Redirect To WelcomeScreen
            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function imgSearchbtnFind_OnClientClick(sender) {
                ucSearchGroup("", "Y");
                return false;
            }

            function ucSearchGroupResult(grpNum, grpID, ACAReport, GroupName, context) {
                $find("<%= rcbSelGroup.ClientID%>").set_value(grpID);
                $find("<%= rcbSelGroup.ClientID%>").set_text(grpNum);
                $find("<%= rtbGrpName.ClientID%>").set_value(GroupName);
                document.getElementById("<%= hfSelGrpID.ClientID%>").value = grpID;
                document.getElementById("<%=btnHidden.ClientID %>").click();
            }

            function rcbSelGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["grpUniversity"] = "N";
                args.get_context()["Corporate"] = "N";
            }

            function rcbComboBox_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbSelGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbGrpName.ClientID%>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfSelGrpID.ClientID%>").value = sender.get_selectedItem().get_value();
                }
            }

            function rcbSelGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rcbSelGroup.ClientID%>").clearItems();
                    $find("<%= rcbSelGroup.ClientID%>").clearSelection();
                    $find("<%= rcbSelGroup.ClientID%>").set_value("");
                    $find("<%= rcbSelGroup.ClientID%>").set_text("");
                    $find("<%= rtbGrpName.ClientID%>").set_value("");
                    document.getElementById("<%= hfSelGrpID.ClientID%>").value = "";
                }
                else {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("grpnum"));
                    $find("<%= rtbGrpName.ClientID%>").set_value(sender.get_highlightedItem().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfSelGrpID.ClientID%>").value = sender.get_highlightedItem().get_value();
                    document.getElementById("<%=btnHidden.ClientID %>").click();
                }
            }

            function rcbcombobox_OnClientItemsRequested(sender, args) {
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
                                sender.hideDropDown();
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

            function rgRemEmails_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
                if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.90;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 0 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rwEmail_OnClientClose(sender,args) {
                $find("<%=rgRemEmails.ClientID %>").clearSelectedItems();
            }

            function rgRemEmails_OnCommand(sender, args) {
                if (args.get_commandName() == "Edit") {
                    args.set_cancel(true);
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    document.getElementById("<%=imgbtnFind.ClientID %>").style.display = "none";
                    document.getElementById("<%=hfHRRemEmailID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("hr_rem_email_id");
                    $find("<%=rtbName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pty_name"));
                    $find("<%=rtbEmail.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("email"));
                    $find("<%=rwEmail.ClientID %>").set_title("Edit Reminder Email: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pty_name"));
                    $find("<%=rwEmail.ClientID %>").show();
                }
                if (args.get_commandName() == "Delete") {
                    args.set_cancel(true);
                    if (confirm("Are you sure you want to delete the Reminder Email - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pty_name") + "?")) {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%=hfHRRemEmailID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("hr_rem_email_id");
                        $find("<%= ralpHRRemEmail.ClientID %>").show("<%= rgRemEmails.ClientID %>");
                        PageMethods.Manage_HR_Remind_Email(document.getElementById("<%=hfHRRemEmailID.ClientID %>").value, "DELETE", "", "", "", Manage_HR_Remind_Email_success, GetEmployeeListFailure);
                    }
                }

            }

            function GetEmployeeListFailure(result) {
                alert(result.get_message());
                return false;
            }

            function rtvRemEmail_OnClientContextMenuItemClicked(sender, args) {
                if (args.get_menuItem().get_text() == "Add Reminder Email") {
                    args.get_node().select();
                    document.getElementById("<%=hfNodeId.ClientID %>").value = args.get_node().get_value();
                    document.getElementById("<%=hfHRRemEmailID.ClientID %>").value = "";
                    document.getElementById("<%=hfPtyID.ClientID %>").value = "";
                    document.getElementById("<%=imgbtnFind.ClientID %>").style.display = "";
                    $find("<%=rtbName.ClientID %>").set_value("");
                    $find("<%=rtbEmail.ClientID %>").set_value("");
                    $find("<%=rwEmail.ClientID %>").set_title("Add Reminder Email");
                    $find("<%=rwEmail.ClientID %>").show();
                    document.getElementById("<%=imgbtnFind.ClientID %>").focus();
                }
                return false;
            }

            function rbFind_OnClientClicked(sender, args) {
                BindEmpGrid();
                return false;
            }

            function rbSave_OnClientClicking(sender, args) {
                if ($find("<%=rtbName.ClientID %>").get_value() == "") {
                    alert("Please select Employee");
                    args.set_cancel(true);
                }
                else if ($find("<%=rtbEmail.ClientID %>").get_value() == "") {
                    alert("Please enter Email");
                    args.set_cancel(true);
                }
                else {
                    var pty_id = document.getElementById("<%=hfPtyID.ClientID %>").value;
                    var email = $find("<%=rtbEmail.ClientID %>").get_value();
                    var rep_loc_id = document.getElementById("<%=hfNodeId.ClientID %>").value;
                    $find("<%= ralpHRRemEmail.ClientID %>").show("<%= rgRemEmails.ClientID %>");
                    if (document.getElementById("<%=hfHRRemEmailID.ClientID %>").value == "") {
                        PageMethods.Manage_HR_Remind_Email("", "INSERT", email, rep_loc_id, pty_id, Manage_HR_Remind_Email_success, GetEmployeeListFailure);
                    }
                    else {
                        PageMethods.Manage_HR_Remind_Email(document.getElementById("<%=hfHRRemEmailID.ClientID %>").value, "UPDATE", email, "", "", Manage_HR_Remind_Email_success, GetEmployeeListFailure);
                    }
                }
            }

            function Manage_HR_Remind_Email_success(result) {
                $find("<%= ralpHRRemEmail.ClientID %>").hide("<%= rgRemEmails.ClientID %>");
                if (result.split("|")[0] == "ERROR") {
                    if (result.split("|")[1] == "PORT_SESSION_ID_MISSING") {
                        alert("Port Session ID Missing. Please contact Administrator");
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                        return false;
                    }
                }
                $find("<%=rwEmail.ClientID %>").close();
                $find("<%=rgRemEmails.ClientID %>").clearSelectedItems();
                document.getElementById("<%=btnhiddEmail.ClientID %>").click();
            }

            function rbCancel_OnClientClicking(sender, args) {
                $find("<%=rgRemEmails.ClientID %>").clearSelectedItems();
                $find("<%=rwEmail.ClientID %>").close();
            }

            function ibExcelExport_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelGrpID.ClientID%>").value == "") {
                    alert("Please select Group");
                    return false;
                }
                else {
                    $find("<%= ralpHRRemEmail.ClientID %>").show("<%=tblRemEmail.ClientID %>");
                        paramlist = "+P_GRP_ID=" + document.getElementById("<%= hfSelGrpID.ClientID%>").value;
                        PageMethods.RunHRReminderEmailsReport(paramlist, RunReportSuccess, RunReportFailure);
                        return false;
                }
                  
            }

            function RunReportSuccess(retVal) {
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal.split("|")[0]);
                    return false;
                }
                $find('<%= ralpHRRemEmail.ClientID %>').hide('<%= tblRemEmail.ClientID %>');
            }

            function RunReportFailure(retVal) {
                $find('<%= ralpHRRemEmail.ClientID %>').hide('<%= tblRemEmail.ClientID %>');
                alert(retVal.get_message());
            }

            function rbrwFind_OnClientClicking(sender, args) {
                $find("<%=rtbrwPtyNum.ClientID %>").set_value("");
                $find("<%= rtbrwPtyNum.ClientID %>")._element.tabIndex = 1;
                $find("<%= rtbFirstName.ClientID %>").set_value("");
                $find("<%= rtbFirstName.ClientID %>")._element.tabIndex = 2;
                $find("<%= rtbLastName.ClientID %>").set_value("");
                $find("<%= rtbLastName.ClientID %>")._element.tabIndex = 3;
                $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup")._element.tabIndex = 4;
                $find("<%= rdpDOB.ClientID %>").set_selectedDate(null);
                document.getElementById("rwParties_C_rdpDOB_dateInput").tabIndex = 5;
                $find("<%=rbPartyFind.ClientID %>")._element.tabIndex = 6;
                $find("<%=rbClear.ClientID %>")._element.tabIndex = 7;
                $find("<%= rwParties.ClientID %>").show();
                PartyEmptyGrid();
                return false;
            }
            function imgbtnFind_OnClientClick(sender) {
                rbrwFind_OnClientClicking($find("<%=rbrwFind.ClientID %>"), '');
                return false;
            }

            function PartyEmptyGrid() {
                var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                rgParties.clearSelectedItems();
                rgParties.set_virtualItemCount(0);
                rgParties.set_dataSource(new Array());
                rgParties.dataBind();
                $find("<%= rwParties.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 70 + "px");
                $find("<%= rtbrwPtyNum.ClientID %>").focus();
            }

            function rbPartyFind_OnClientClicking(sender, args) {
                var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                var DOB = $find("<%= rdpDOB.ClientID %>").get_selectedDate();
                var grpId = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                var PtyNum = $find("<%=rtbrwPtyNum.ClientID %>").get_value();
                if (lastname == "" && name == "" && DOB == null && grpId == "" && PtyNum == "") {
                    alert("Please enter Search Condition");
                }
                else {
                    BindPartyGrid();
                }
                args.set_cancel(true);
            }

            function BindPartyGrid() {
                $find("<%= ralpHRRemEmail.ClientID %>").show("<%= rgParties.ClientID %>");
                var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                var DOB = $find("<%= rdpDOB.ClientID %>").get_selectedDate();
                var grpId = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                var PtyNum = $find("<%=rtbrwPtyNum.ClientID %>").get_value();
                var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                var filterCond = "";
                if (lastname != "") {
                    filterCond = filterCond + " AND LastName like '" + lastname + "%'";
                }
                if (name != "") {
                    filterCond = filterCond + " AND FirstName like '" + name + "%'";
                }
                if (DOB != null) {
                    filterCond = filterCond + " AND DOB like '" + DOB.format("dd-MMM-yy") + "%'";
                }
                if (PtyNum != "") {
                    filterCond = filterCond + "AND PtyNum like '" + PtyNum + "%'";
                }
                pageIndex = rgParties.get_currentPageIndex();
                PageMethods.GetPtyList(rgParties.get_currentPageIndex(), rgParties.get_sortExpressions().toString(), filterCond, grpId, GetPtyListSuccess, GetPtyListFailure);
                return false;
            }

            function GetPtyListSuccess(ptyList) {
                var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                if (ptyList.length > 0) {
                    if (ptyList[0].ErrMsg == "SUCCESS") {
                        rgParties.clearSelectedItems();
                        rgParties.set_virtualItemCount(ptyList[0].RowCount);
                        rgParties.set_dataSource(ptyList);
                        rgParties.dataBind();
                    }
                    else {
                        alert(ptyList[0].ErrMsg);
                    }
                }
                else {
                    PartyEmptyGrid();
                }
                $find("<%= rwParties.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 70 + "px");
                $find("<%= rwParties.ClientID %>").set_width(document.getElementById("<%= rgParties.ClientID %>").clientWidth + 50 + "px");
                $find("<%= ralpHRRemEmail.ClientID %>").hide("<%= rgParties.ClientID %>");
                return false;
            }

            function GetPtyListFailure(result) {
                alert(result.get_message());
            }

            function rgParties_OnCommand(sender, args) {
                args.set_cancel(true);
                var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                var DOB = $find("<%= rdpDOB.ClientID %>").get_selectedDate();
                var PtyNum = $find("<%=rtbrwPtyNum.ClientID %>").get_value();
                if (lastname == "" && name == "" && DOB == null && PtyNum == "") {
                    PartyEmptyGrid();
                }
                else {
                    BindPartyGrid();
                }
            }

            function PtytbKeyPress(sender, event) {
                if (event.keyCode == 13 || event.keyCode == 10) {
                }
            }

            function rbClear_OnClientClicked(sender, args) {
                $find("<%= rtbLastName.ClientID %>").set_value("");
                $find("<%= rtbFirstName.ClientID %>").set_value("");
                $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                $find("<%= rgParties.ClientID %>").get_masterTableView().clearSelectedItems();
                $find("<%= rdpDOB.ClientID %>").set_selectedDate(null);
                $find("<%=rtbrwPtyNum.ClientID %>").set_value("");
                PartyEmptyGrid();
            }

            function rgParties_OnRowSelected(sender, args) {
                document.getElementById("<%=hfPtyID.ClientID %>").value = args.get_item().get_dataItem()["PtyID"];
                $find("<%=rtbName.ClientID %>").set_value(args.get_item().get_dataItem()["LastName"] + "," + args.get_item().get_dataItem()["FirstName"]);
                PageMethods.GetPtyName(document.getElementById("<%=hfPtyID.ClientID %>").value, GetPtyNameSuccess, GetEmployeeListFailure);
                return false;
            }

            function GetPtyNameSuccess(result) {
                if (result.split("|")[0] == "ERROR") {
                    alert(result.split("|")[1]);
                    return false;
                }
                else if (result.split("|")[0] == "SUCCESS") {
                    $find("<%=rtbEmail.ClientID %>").set_value(result.split("|")[1]);
                }
                $find("<%=rwParties.ClientID %>").close();
            }

            function rwParties_OnClientClose(sender, args) {
                $find("<%= rgParties.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgParties.ClientID %>").get_masterTableView().dataBind();
            }
        </script>
    </telerik:RadScriptBlock>
    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
    <asp:HiddenField ID="hfSelGrpID" runat="server" />
    <asp:HiddenField ID="hfParam" runat="server" />
    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
    </telerik:RadButton>
    <table id="tblRemEmail" runat="server" style="table-layout: fixed" width="100%">
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                            <table id="Table1" runat="server" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <asp:ImageButton ID="imgSearchbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Group" TabIndex="1" Style="cursor: pointer" Width="20px" Height="20px"
                                            OnClientClick="return imgSearchbtnFind_OnClientClick(this)" />
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadComboBox ID="rcbSelGroup" runat="server" AppendDataBoundItems="true"
                                            EmptyMessage="" TabIndex="2" Width="150px" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbSelGroup_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" OnClientItemsRequesting="rcbSelGroup_OnClientItemsRequesting"
                                            OnClientItemsRequested="rcbcombobox_OnClientItemsRequested" EnableTextSelection="true"
                                            OnClientDropDownClosed="rcbSelGroup_OnClientDropDownClosed" AutoPostBack="false"
                                            EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                            Filter="StartsWith">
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
                                                                           <table >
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
                                            <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="300px" ReadOnly="true"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td valign="top">
                                        <asp:ImageButton ID="ibExcelExport" runat="server" ToolTip="Export To Excel" ImageUrl="~/Picture/ExportToExcel.gif"
                                            OnClientClick="return ibExcelExport_OnClientClick()" />
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
         <tr>
            <td>
                <table>
                    <tr>
                    <td width="100px">                    
                    </td>
                        <td valign ="top" colspan ="2">
                            <asp:Label ID ="lblHintMsg" runat ="server" Text ="Right click on Reporting Location to add email id." ForeColor ="Red"></asp:Label>
                        </td>
                    </tr>
                </table>
            </td>       
        </tr>
        <tr>
            <td>
                <table>
                    <tr>
                        <td align="left" valign="top" width="200px">
                            <telerik:RadTreeView ID="rtvRemEmail" runat="server" Width="190px" Height="400px"
                                OnClientContextMenuItemClicked="rtvRemEmail_OnClientContextMenuItemClicked" SingleExpandPath="true"
                                ShowLineImages="true">
                                <ContextMenus>
                                    <telerik:RadTreeViewContextMenu ID="rtMenu" runat="server">
                                        <Items>
                                            <telerik:RadMenuItem Text="Add Reminder Email">
                                            </telerik:RadMenuItem>
                                        </Items>
                                    </telerik:RadTreeViewContextMenu>
                                </ContextMenus>
                            </telerik:RadTreeView>
                        </td>
                        <td valign="top" width="700px">
                            <asp:Label ID="lblEmailContext" runat="server"></asp:Label>
                            <telerik:RadGrid ID="rgRemEmails" runat="server" AutoGenerateColumns="false" Width="100%"
                                GridLines="None">
                                <ValidationSettings ValidationGroup="vgRemEmail" />
                                <ClientSettings>
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnCommand="rgRemEmails_OnCommand" OnGridCreated="rgRemEmails_OnGridCreated" />
                                </ClientSettings>
                                <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    EditMode="InPlace" CommandItemDisplay="None" ClientDataKeyNames="hr_rem_email_id, pty_name, email">
                                    <NoRecordsTemplate>
                                        <div align="center">
                                            No records to display
                                        </div>
                                    </NoRecordsTemplate>
                                    <CommandItemTemplate>
                                        <table>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblRemTitle" runat="server"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                            InsertText="Save">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                        </telerik:GridEditCommandColumn>
                                        <telerik:GridTemplateColumn HeaderText="Name" HeaderStyle-Width="200px">
                                            <ItemTemplate>
                                                <asp:Label ID="lblName" runat="server" Text='<%# Eval("pty_name") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <ItemStyle VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn HeaderText="Email" UniqueName="email" HeaderStyle-Width="300px">
                                            <EditItemTemplate>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblEmail" runat="server" Text='<%# Eval("email") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <ItemStyle VerticalAlign="Top" Wrap="true" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn HeaderText="active_flag" UniqueName="active_flag" Display="false">
                                            <EditItemTemplate>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblActiveFlag" runat="server" Text='<%# Eval("active_flag") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <ItemStyle VerticalAlign="Top" Wrap="true" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn HeaderText="check_group" UniqueName="check_group" Display="false">
                                            <EditItemTemplate>
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:Label ID="lblChkGroup" runat="server" Text='<%# Eval("check_group") %>' SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>
                                            <ItemStyle VerticalAlign="Top" Wrap="true" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DelHrRemEmail">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsRemEmail" runat="server" ProviderName="System.Data.OracleClient">
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Button ID="btnHidden" runat="server" Style="display: none;" />
                <asp:Button ID="btnhiddEmail" runat="server" Style="display: none" />
                <asp:HiddenField ID="hfNodeId" runat="server" />
                <asp:HiddenField ID="hfPtyID" runat="server" />
                <asp:HiddenField ID="hfHRRemEmailID" runat="server" Value="" />
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadButton ID="rbrwFind" runat="server" OnClientClicking="rbrwFind_OnClientClicking"
                    Text="Click" Style="display: none">
                </telerik:RadButton>
            </td>
        </tr>
    </table>
    <telerik:RadWindow runat="server" ID="rwEmail" Title="" VisibleStatusbar="false"
        Width="500px" Height="220px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
        KeepInScreenBounds="true" OnClientClose="rwEmail_OnClientClose">
        <ContentTemplate>
            <table id="EditEmail" runat="server">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td valign="top" width="200px">
                                    <telerik:RadTextBox ID="rtbName" runat="server" Width="200px" ReadOnly="true" TabIndex="10">
                                    </telerik:RadTextBox>
                                </td>
                                <td valign="top">
                                    <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                        TabIndex="11" ToolTip="Search Employee" Style="cursor: pointer" Width="20px"
                                        Height="20px" OnClientClick="return imgbtnFind_OnClientClick(this)" />
                                    <asp:Label ID="lblNameErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td width="30px">
                                </td>
                                <td>
                                    <asp:Label ID="lblEmailMsg" runat="server" Text="Seperate Multiple Emails with comma (,)"
                                        ForeColor="Blue"></asp:Label>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblEmail" runat="server" Text="Email"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbEmail" runat="server" MaxLength="4000" Width="400px" TextMode="MultiLine"
                                        TabIndex="12" Height="60px">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblEmailErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td colspan="4" align="center">
                                    <telerik:RadButton ID="rbSave" runat="server" Text="Save" OnClientClicking="rbSave_OnClientClicking"
                                        TabIndex="13" AutoPostBack="false" Width="80px" Style="text-align: center;">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" Width="80px" OnClientClicking="rbCancel_OnClientClicking"
                                        AutoPostBack="false" TabIndex="14" Style="text-align: center;">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    <telerik:RadWindow ID="rwParties" runat="server" Title="Persons" VisibleStatusbar="false"
        Width="760px" Height="290px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
        KeepInScreenBounds="true" OnClientClose="rwParties_OnClientClose">
        <ContentTemplate>
            <table id="tblPartySearch" runat="server">
                <tr>
                    <td>
                        <asp:Label ID="lblrwPtyNum" runat="server" Text="Party Num :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbrwPtyNum" runat="server" Width="145px" MaxLength="20"
                            onkeydown="return PtytbKeyPress(this, event);" TabIndex="1">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblFirstName" runat="server" Text="First Name : "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="150px" MaxLength="40"
                            onkeydown="return PtytbKeyPress(this, event);" TabIndex="2">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblLastName" runat="server" Text="Name : "></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbLastName" runat="server" Width="145px" MaxLength="40"
                            onkeydown="return PtytbKeyPress(this, event);" TabIndex="3">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num : "></asp:Label>
                    </td>
                    <td>
                        <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblDOB" runat="server" Text="DOB :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="100px" Culture="en-US" MaxDate="01-01-3000"
                            MinDate="01-01-1800">
                            <DateInput ID="diDob" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                onkeydown="return PtytbKeyPress(this, event);">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                </tr>
                <tr>
                </tr>
                <tr>
                    <td colspan="4" align="center">
                        <telerik:RadButton ID="rbPartyFind" runat="server" Text="Find" AutoPostBack="false"
                            OnClientClicking="rbPartyFind_OnClientClicking">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbClear" runat="server" Text="Clear" AutoPostBack="false"
                            OnClientClicked="rbClear_OnClientClicked">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td colspan="4">
                        <telerik:RadGrid ID="rgParties" runat="server" AllowSorting="true" AllowPaging="true"
                            Width="720px" Font-Size="8pt" EnableViewState="false" PagerStyle-AlwaysVisible="true"
                            PagerStyle-PageButtonCount="10" PageSize="50" PagerStyle-Mode="NumericPages">
                            <ClientSettings ClientEvents-OnCommand="rgParties_OnCommand" Selecting-AllowRowSelect="true"
                                ClientEvents-OnRowSelected="rgParties_OnRowSelected" Scrolling-AllowScroll="true"
                                Scrolling-UseStaticHeaders="true">
                            </ClientSettings>
                            <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                ClientDataKeyNames="pty_id" AllowMultiColumnSorting="true" CommandItemDisplay="None">
                                <NoRecordsTemplate>
                                    <center>
                                        No Party records to display.</center>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn HeaderText="Party Num" DataField="PtyNum" SortExpression="PtyNum"
                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                        HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="FirstName"
                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                        HeaderStyle-Width="150px" ItemStyle-Width="150px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="MI" DataField="MI" SortExpression="MI" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="40px"
                                        ItemStyle-Width="40px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Name" DataField="LastName" SortExpression="LastName"
                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                        HeaderStyle-Width="150px" ItemStyle-Width="150px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="SSN" DataField="SSN" SortExpression="SSN" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                        ItemStyle-Width="80px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Suffix" DataField="Suffix" SortExpression="Suffix"
                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                        HeaderStyle-Width="60px" ItemStyle-Width="60px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="DOB" DataField="DOB" SortExpression="DOB" HeaderStyle-Font-Bold="true"
                                        ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                        ItemStyle-Width="80px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn UniqueName="PtyID" Visible="false" DataField="PtyID">
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    </form>
</body>
</html>
