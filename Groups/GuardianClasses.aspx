<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GuardianClasses.aspx.vb"
    Inherits="Groups_GuardianClasses" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagPrefix="UC" TagName="ucGroupForGrid" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmGuardianClasses" runat="server">
    <telerik:RadScriptManager ID="rsmGuardianClasses" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpGuardianClasses" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbGuardianClasses" runat="server">
        <script type="text/javascript" language="javascript">
            var mode;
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
                $find("<%= rgGuardianClasses.ClientID %>").get_masterTableView().hideFilterItem();
                $telerik.findElement($find("<%= rgGuardianClasses.ClientID %>").get_element(), "lnkGuardClassClearFilter").style.display = "none";
                BindEmptyGuardianClass();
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

            function rgGuardianClasses_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
                var decidedHt;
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

                if ($telerik.findElement($find("<%= rgGuardianClasses.ClientID%>").get_element(), "lnkGuardClassShowFilter").innerHTML == "Show Filter") {
                    decidedHt = browserWinHeight * 0.75;
                }
                else {
                    decidedHt = browserWinHeight - 36;
                    decidedHt = decidedHt * 0.69;
                }
                if (decidedHt < 50)
                    decidedHt = 50;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                        $find("<%= rgGuardianClasses.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgGuardianClasses.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgGuardianClasses.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgGuardianClasses.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function BindGuardClass(sender, args) {
                $find("<%= ralpGuardianClasses.ClientID  %>").show("<%= tblGuardianClasses.ClientID %>");
                var rgGuardianClasses = $find("<%= rgGuardianClasses.ClientID %>").get_masterTableView();
                PageMethods.GetGuardianClass(document.getElementById("<%= hfGrpId.ClientID %>").value, rgGuardianClasses.get_sortExpressions().toString(),
                                                rgGuardianClasses.get_filterExpressions().toList(), GetGuardianClassSuccess, GetGuardianClassFailure);
                return false;
            }

            function GetGuardianClassSuccess(result) {
                var rgGuardianClasses = $find("<%= rgGuardianClasses.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgGuardianClasses.set_dataSource(result);
                        rgGuardianClasses.clearSelectedItems();
                        rgGuardianClasses.dataBind();
                        rgGuardianClasses_OnGridCreated($find("<%= rgGuardianClasses.ClientID %>"), '');
                        if (rgGuardianClasses.get_selectedItems().length == 0)
                            rgGuardianClasses.selectItem(rgGuardianClasses.get_dataItems()[0].get_element());
                        document.getElementById("<%= hfClsId.ClientID %>").value = "";
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyGuardianClass();
                    $find("<%= ralpGuardianClasses.ClientID  %>").hide("<%= tblGuardianClasses.ClientID %>");
                    return false;
                }
                $find("<%= ralpGuardianClasses.ClientID  %>").hide("<%= tblGuardianClasses.ClientID %>");
            }

            function GetGuardianClassFailure(result) {
                $find("<%= ralpGuardianClasses.ClientID %>").hide("<%= tblGuardianClasses.ClientID %>");
                alert(result.get_message());
            }

            function BindEmptyGuardianClass(sender, args) {
                var rgGuardianClasses = $find("<%= rgGuardianClasses.ClientID %>").get_masterTableView();
                rgGuardianClasses.set_dataSource(new Array());
                rgGuardianClasses.dataBind();
                rgGuardianClasses_OnGridCreated($find("<%= rgGuardianClasses.ClientID%>"), '');
                $find("<%= ralpGuardianClasses.ClientID%>").hide("<%= tblGuardianClasses.ClientID%>");
            }

            function rgGuardianClasses_OnCommand(sender, args) {
                args.set_cancel(true);
                if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                    alert("Please select Group");
                    return false;
                }
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                    BindGuardClass();
                }
                if (args.get_commandName() == "Edit") {
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    document.getElementById("<%= hfClsId.ClientID %>").value = $find("<%= rgGuardianClasses.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["guar_cls_id"];
                    $find("<%= rtbClassCode.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("class_code"));
                    $find("<%= rtbClassDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description"));
                    $find("<%= rwGuardClass.ClientID %>").set_title("Edit Class Code: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("class_code"));
                    $find("<%= rwGuardClass.ClientID %>").show();
                    $find("<%= rtbClassCode.ClientID %>").focus();
                }
                if (args.get_commandName() == "Delete") {
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    var rtbClassCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("class_code");
                    var guardId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("guar_cls_id");
                    mode = "DELETE";
                    if (confirm("Are you sure you want to delete the Code - " + rtbClassCode + "?")) {
                        PageMethods.GuardianClassSave(mode, "", "", guardId, "", guardClassSaveSuccess, guardClassSaveFailure);
                    }
                }
            }

            function guardClassSaveSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= ralpGuardianClasses.ClientID%>").hide("<%= tblGuardClassGrid.ClientID%>");
                    if (mode != "DELETE")
                        document.getElementById("<%= hfClsId.ClientID %>").value = result.split("|")[1];
                    else
                        document.getElementById("<%= hfClsId.ClientID %>").value = "";
                    $find("<%= rwGuardClass.ClientID %>").close();
                    BindGuardClass();
                }
                else {
                    $find("<%= ralpGuardianClasses.ClientID%>").hide("<%= tblGuardClassGrid.ClientID%>");
                    alert(result.split("|")[1]);
                }
            }

            function guardClassSaveFailure(result) {
                $find("<%= ralpGuardianClasses.ClientID%>").hide("<%= tblGuardClassGrid.ClientID%>");
                $find("<%= rwGuardClass.ClientID %>").close();
                alert(result.get_message());
            }

            function rbGuardCancel_OnClientClicked(sender, args) {
                document.getElementById("<%= hfClsId.ClientID %>").value = "";
                $find("<%= rwGuardClass.ClientID %>").close();
            }

            function imgAddNewClass_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                    alert("Please select Group");
                    return false;
                }
                document.getElementById("<%=hfClsId.ClientID %>").set_value = "";
                $find("<%=rwGuardClass.ClientID %>").show();
                $find("<%=rwGuardClass.ClientID %>").set_title("Add Class");
                $find("<%= rtbClassCode.ClientID %>").focus();
                return false;
            }

            function rwGuardClass_OnClientClose(sender, args) {
                mode = "";
                $find("<%= rtbClassCode.ClientID %>").set_value("");
                $find("<%= rtbClassDesc.ClientID %>").set_value("");
                return false;
            }

            function rbGuardClassSave_OnClientClicking(sender, args) {
                var ClassCode = $find("<%= rtbClassCode.ClientID %>").get_value();
                if (!Page_ClientValidate("vgGuardClass")) {
                    args.set_cancel(true);
                }
                else if (ClassCode.length < 4) {
                    alert("Please enter four characters for Class Code");
                    args.set_cancel(true);
                }
            }

            function rbGuardClassSave_OnClientClicked(sender, args) {
                $find("<%= ralpGuardianClasses.ClientID %>").show("<%= tblGuardClassGrid.ClientID %>");
                var rtbClassCode = $find("<%= rtbClassCode.ClientID %>").get_value();
                var rtbClassDesc = $find("<%= rtbClassDesc.ClientID %>").get_value();
                if (document.getElementById("<%= hfClsId.ClientID %>").value == "")
                    mode = "INSERT";
                else
                    mode = "UPDATE";
                PageMethods.GuardianClassSave(mode, rtbClassCode, rtbClassDesc, document.getElementById("<%= hfClsId.ClientID %>").value, document.getElementById("<%= hfGrpId.ClientID %>").value,
                                                        guardClassSaveSuccess, guardClassSaveFailure);
            }

            function lnkGuardClassShowFilter_OnClientClick(sender, args) {
                if (document.getElementById("hfGrpId").value == "") {
                    alert("Please select Group");
                    return false;
                }
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgGuardianClasses.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgGuardianClasses.ClientID%>").get_element(), "lnkGuardClassClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgGuardianClasses.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgGuardianClasses.ClientID%>").get_element(), "lnkGuardClassClearFilter").style.display = "none";
                    ClearGuardClass();
                }
                return false;
            }

            function lnkGuardClassClearFilter_OnClientClick(sender, args) {
                ClearGuardClass();
                return false;
            }

            function ClearGuardClass() {
                var rgGuardianClasses = $find("<%= rgGuardianClasses.ClientID%>");
                var filterRow = $telerik.$(rgGuardianClasses.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "class_code").value = "";
                $telerik.findElement(filterRow[0], "description").value = "";
                rgGuardianClasses.get_masterTableView().get_filterExpressions().clear();
                BindGuardClass();
            }

            function imgGuardClassRefresh_OnClientClick(sender, args) {
                if (document.getElementById("hfGrpId").value == "") {
                    alert("Please select Group");
                    return false;
                }
                BindGuardClass();
                return false;
            }

            function ucSearchGroupResult(GrpNum, GrpID, grpname, context) {
                document.getElementById("<%= hfGrpId.ClientID %>").value = GrpID;
                $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_value(GrpID);
                $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").set_text(GrpNum);
                $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").commitChanges();
                $find("<%= rtbGrpName.clientID %>").set_value(context);
                BindGuardClass();
            }

            function ibFind_OnClientClick(sender, args) {
                ucSearchGroup("", "N");
                return false;
            }

            function rcbGrp_SelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    document.getElementById("<%= hfGrpId.ClientID %>").value = sender.get_value();
                    $find("<%= rtbGrpName.clientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    BindGuardClass();
                }
            }

            function rcbGrp_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfClsId.ClientID %>").value = "";
                    document.getElementById("<%= hfGrpId.ClientID %>").value = "";
                    $find("<%= rtbGrpName.clientID %>").set_value("");
                    BindEmptyGuardianClass();
                    rgGuardianClasses_OnGridCreated($find("<%= rgGuardianClasses.ClientID %>"), '');
                }
            }

            function rgGuardianClasses_OnRowDataBound(sender, args) {
                if (document.getElementById("<%= hfClsId.ClientID %>").value == args.get_item().get_dataItem().guar_cls_id)
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
            }

            function rtbClassCode_OnKeyPress(sender, args) {                
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
                else if (event.keyCode == 32) {
                    event.returnValue = false;
                    args.set_cancel(true);
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblGuardianClasses" runat="server">
            <tr>
                <td valign="top">
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:ImageButton ID="ibFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Groups" OnClientClick="return ibFind_OnClientClick(this);" />
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"> </asp:Label>
                            </td>
                            <td valign="top">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td width="5px" valign="top">
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblGrpName" runat="server" Text="Name"> </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <telerik:RadGrid ID="rgGuardianClasses" runat="server" AllowFilteringByColumn="true"
                        GridLines="None" AllowSorting="true" Width="600px">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgGuardianClasses_OnGridCreated" OnCommand="rgGuardianClasses_OnCommand"
                                OnRowDataBound="rgGuardianClasses_OnRowDataBound" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                            ClientDataKeyNames="guar_cls_id, class_code, description">
                            <NoRecordsTemplate>
                                No records to display
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblCmdItmGuardClass" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px" valign="top">
                                            <asp:ImageButton ID="imgAddNewClass" runat="server" ToolTip="Add Class" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick="return imgAddNewClass_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap" valign="top">
                                            <asp:LinkButton ID="lnkAddNewClass" runat="server" Text="Add Class" OnClientClick="return imgAddNewClass_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                            <asp:LinkButton ID="lnkGuardClassClearFilter" runat="server" Text="Clear Filter"
                                                CommandName="ClearFilter" OnClientClick="return lnkGuardClassClearFilter_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                            <asp:LinkButton ID="lnkGuardClassShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return lnkGuardClassShowFilter_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                            <asp:ImageButton ID="imgGuardClassRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                OnClientClick="return imgGuardClassRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AddEditCmdClmn">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridBoundColumn DataField="class_code" FilterControlAltText="Filter class_code column"
                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" HeaderText="Code"
                                    SortExpression="class_code" UniqueName="class_code" AutoPostBackOnFilter="true">
                                    <HeaderStyle Width="145px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                        Wrap="False" />
                                    <ItemStyle Width="145px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" HeaderText="Description"
                                    SortExpression="description" UniqueName="description" AutoPostBackOnFilter="true">
                                    <HeaderStyle Width="350px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                        Wrap="False" />
                                    <ItemStyle Width="350px" HorizontalAlign="Left" VerticalAlign="top" Wrap="True" />
                                </telerik:GridBoundColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                    UniqueName="DeleteClass">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:HiddenField ID="hfClsId" runat="server" />
                    <asp:HiddenField ID="hfGrpId" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwGuardClass" runat="server" Modal="true" VisibleStatusbar="false"
            CenterIfModal="true" Behaviors="Resize,move,Close" OnClientClose="rwGuardClass_OnClientClose"
            Width="580px" Height="125px" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblGuardClassGrid" runat="server" width="560px" style="table-layout: fixed">
                    <tr style="height: 40px">
                        <td valign="top" style="width: 30px">
                            <asp:Label ID="lblCode" runat="server" Text="Code:" Width="50px"></asp:Label>
                        </td>
                        <td valign="top" style="width: 100px">
                            <telerik:RadTextBox ID="rtbClassCode" runat="server" Width="100px" Style="text-transform: uppercase"
                                TabIndex="1" ClientEvents-OnKeyPress="rtbClassCode_OnKeyPress" onkeydown="PreventBackSpaceTemp(this, event);"
                                MaxLength="4">
                            </telerik:RadTextBox>
                            <asp:Label ID="lblMandCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </br>
                            <asp:RequiredFieldValidator ID="rfvClassCode" runat="server" Display="Dynamic" ControlToValidate="rtbClassCode"
                                ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgGuardClass"></asp:RequiredFieldValidator>
                        </td>
                        <td valign="top" style="width: 50px">
                            <asp:Label ID="lblDesc" runat="server" Text="Description:" Width="50px"></asp:Label>
                        </td>
                        <td valign="top" style="width: 180px">
                            <telerik:RadTextBox ID="rtbClassDesc" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" Width="250px">
                            </telerik:RadTextBox>
                            <asp:Label ID="lblMandDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </br>
                            <asp:RequiredFieldValidator ID="rfvDesc" runat="server" Display="Dynamic" ControlToValidate="rtbClassDesc"
                                ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgGuardClass"></asp:RequiredFieldValidator>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4" align="center" valign="top">
                            <telerik:RadButton ID="rbGuardClassSave" runat="server" Text="Save" ValidationGroup="vgGuardClass"
                                AutoPostBack="false" TabIndex="3" ToolTip="Save" OnClientClicked="rbGuardClassSave_OnClientClicked"
                                OnClientClicking="rbGuardClassSave_OnClientClicking">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbGuardCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                ToolTip="Cancel" TabIndex="4" OnClientClicked="rbGuardCancel_OnClientClicked">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
