<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PartyMaster.aspx.vb" Inherits="Admin_PartyMaster" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientNotes.ascx" TagName="ucClientNotes" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPartyMaster" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpSelPty" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmPartyMaster" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPartyMaster" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampPartyMaster" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tb1Partymaster">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tb1Partymaster" LoadingPanelID="ralpPartyMaster" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnPtyMstNotes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tb1Partymaster" LoadingPanelID="ralpPartyMaster" />
                        <telerik:AjaxUpdatedControl ControlID="divPtyMstNote" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPartySearch" runat="server">
            <script type="text/javascript">
                var pageIndex = "";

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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function imgAddRecordPty_OnClientClick(sender) {
                    if (document.getElementById("<%= hfMstPtyID.ClientId %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                }

                function imgAddRecordPtyDep_OnClientClick(sender) {
                    if (document.getElementById("<%= hfMstPtyID.ClientId %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                }

                function imgAddRecordGrp_OnClientClick(sender) {
                    if (document.getElementById("<%= hfMstPtyID.ClientId %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                }

                function rbFind_OnClientClicked(sender) {
                    $find("<%= rtbLastName.ClientID %>").set_value("");
                    $find("<%= rtbFirstName.ClientID %>").set_value("");
                    $find("<%= rtbSSN.ClientID %>").set_value("");
                    $find("<%= rdpDOB.ClientID %>").set_selectedDate(null);
                    $find("<%= rtbStudentID.ClientID %>").set_value("");
                    $find("<%=rtbrwPtyNum.ClientID %>").set_value("");
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                    $find("<%= rwParties.ClientID %>").show();
                    PartyEmptyGrid();
                    return false;
                }

                function PartyEmptyGrid() {
                    var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                    rgParties.clearSelectedItems();
                    rgParties.set_virtualItemCount(0);
                    rgParties.set_dataSource(new Array());
                    rgParties.dataBind();
                    $find("<%= rwParties.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 70 + "px");
                    $find("<%= rtbSSN.ClientID %>").focus();
                }

                function rbPartyFind_OnClientClicking(sender, args) {
                    var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                    var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                    var SSN = $find("<%= rtbSSN.ClientID %>").get_value();
                    var DOB = $find("<%= rdpDOB.ClientID %>").get_selectedDate();
                    var StuID = $find("<%= rtbStudentID.ClientID %>").get_value();
                    var grpId = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    var PtyNum = $find("<%=rtbrwPtyNum.ClientID %>").get_value();
                    if (lastname == "" && name == "" && SSN == "" && StuID == "" && DOB == null && grpId == "" && PtyNum == "") {
                        alert("Please enter Search Condition");
                    }
                    else {
                        BindPartyGrid();
                    }
                    args.set_cancel(true);
                }

                function BindPartyGrid() {                     
                    $find("<%= ralpSelPty.ClientID %>").show("<%= rgParties.ClientID %>");
                    var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                    var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                    var SSN = $find("<%= rtbSSN.ClientID %>").get_value();
                    var DOB = $find("<%= rdpDOB.ClientID %>").get_selectedDate();
                    var StuID = $find("<%= rtbStudentID.ClientID %>").get_value();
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
                    if (SSN != "") {                      
                        var rtbSSNValue = SSN.trim();
                        if (rtbSSNValue.charAt(0) == "%" || rtbSSNValue.charAt(rtbSSNValue.length - 1) == "%") {
                            filterCond = filterCond + " AND ( SSN like '" + rtbSSNValue + "' OR MemberID like '" + rtbSSNValue + "')";
                        } else {
                            filterCond = filterCond + " AND ( SSN like '%" + rtbSSNValue + "%' OR MemberID like '%" + rtbSSNValue + "%')";
                        }
                    }
                    if (DOB != null) {
                        filterCond = filterCond + " AND DOB like '" + DOB.format("dd-MMM-yy") + "%'";
                    }
                    if (StuID != "") {
                        filterCond = filterCond + " AND student_id like '" + StuID + "%'";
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
                    $find("<%= ralpSelPty.ClientID %>").hide("<%= rgParties.ClientID %>");
                    return false;
                }

                function GetPtyListFailure(result) {
                    alert(result.get_message());
                }

                function rgParties_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                    var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                    var SSN = $find("<%= rtbSSN.ClientID %>").get_value();
                    var DOB = $find("<%= rdpDOB.ClientID %>").get_selectedDate();
                    var StuID = $find("<%= rtbStudentID.ClientID %>").get_value();
                    var PtyNum = $find("<%=rtbrwPtyNum.ClientID %>").get_value();
                    if (lastname == "" && name == "" && SSN == "" && StuID == "" && DOB == null && PtyNum == "") {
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
                    $find("<%= rtbSSN.ClientID %>").set_value("");
                    $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                    $find("<%= rgParties.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rdpDOB.ClientID %>").set_selectedDate(null);
                    $find("<%= rtbStudentID.ClientID %>").set_value("");
                    $find("<%=rtbrwPtyNum.ClientID %>").set_value("");
                    PartyEmptyGrid();
                }

                function rgParties_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfMstPtyID.ClientID %>").value = args.get_item().get_dataItem()["PtyID"]
                    $find("<%= btnSelPtyMst.ClientID %>").click();
                    $find("<%= rwParties.ClientID %>").close();
                }


                function rwParties_OnClientClose(sender, args) {
                    $find("<%= rgParties.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgParties.ClientID %>").get_masterTableView().dataBind();
                }

                function GridCreated(sender, args) {

                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }
                    var otherCtrlHt = 135;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (sender.get_id() == "rgPtyTyp") {

                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }

                        window.onresize = function () {
                            GridCreated($find("<%= rgPtyTyp.ClientID%>"), ' ');
                        }
                    }

                    if (sender.get_id() == "rgPtyMasDependents") {
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                        window.onresize = function () {
                            GridCreated($find("<%= rgPtyMasDependents.ClientID%>"), ' ');
                        }
                    }

                    if (sender.get_id() == "rgGroupIns") {
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                        window.onresize = function () {
                            GridCreated($find("<%= rgGroupIns.ClientID%>"), ' ');
                        }
                    }
                }


                function rgPtyTyp_OnCommand(sender, args) {
                    if (document.getElementById("<%= hfMstPtyID.ClientID %>").value == 0) {
                        alert("Please select a Party or save if this is a new Party");
                        args.set_cancel(true);
                    }
                    else if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("valPtyUsg")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                }

                function rgGroupIns_OnCommand(sender, args) {
                    if (document.getElementById("<%= hfMstPtyID.ClientID %>").value == 0) {
                        alert("Please select a Party or save if this is a new Party");
                        args.set_cancel(true);
                    }
                    else if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgPtyGroups")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                }


                function rgPtyMasDependents_OnCommand(sender, args) {
                    if (document.getElementById("<%= hfMstPtyID.ClientID %>").value == 0) {
                        alert("Please select a Party or save if this is a new Party");
                        args.set_cancel(true);
                    }                   
                }

                function rtsPartyMaster_OnClientTabSelected(sender, args) {
                    if (sender.findTabByValue("PtyTypes").get_selected()) {
                        GridCreated($find("<%= rgPtyTyp.ClientID %>"), '');
                    }
                    if (sender.findTabByValue("PtyAddress").get_selected()) {

                    }
                    if (sender.findTabByValue("PtyContactInfo").get_selected()) {

                    }

                    if (sender.findTabByValue("PtyDependents").get_selected()) {
                        GridCreated($find("<%= rgPtyMasDependents.ClientID %>"), '');
                    }

                    if (sender.findTabByValue("PtyContactOf").get_selected()) {

                    }

                    if (sender.findTabByValue("PtyGroups").get_selected()) {
                        GridCreated($find("<%= rgGroupIns.ClientID %>"), '');
                    }

                    if (sender.findTabByValue("PtyPlans").get_selected()) {

                    }

                }

                function ImgNotesButton_OnClientClick(sender) {
                    if (document.getElementById("<%= hfMstPtyID.ClientID %>").value != "") {
                        BindEmptyNotesGrid();
                        document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfPtyID").value = document.getElementById("<%= hfMstPtyID.ClientID %>").value;
                        document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfContextId").value = "PTY_ID";
                        document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfExecFlag").value = "N";
                        $find("<%= ucClientNotes.ClientID %>" + "_rwNotes").show();
                        GetBindNotes();
                    } else {
                        alert("Please select a Party or save if this is a new Party.");
                    }
                    return false;
                }

                function rcbGroupSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfPtyGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbPartySearch_OnClientLoad(sender, args) {
                    sender.requestItems();
                }

                function rcbPartySearch_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        sender.set_value(sender.get_selectedItem().get_attributes().getAttribute("fid_ssn"));
                        sender.set_text(sender.get_selectedItem().get_attributes().getAttribute("fid_ssn"));
                        document.getElementById("<%= hfMstRelID.ClientID %>").value = sender.get_selectedItem().get_value();
                        document.getElementById(sender.get_id().replace("rcbPartySearch", "lblPtyInsertMemberID")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("member_id");
                        document.getElementById(sender.get_id().replace("rcbPartySearch", "lblPtyInsertSSNName")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("name");
                        document.getElementById(sender.get_id().replace("rcbPartySearch", "lblPtyInsertFirstName")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("first_name");
                        document.getElementById(sender.get_id().replace("rcbPartySearch", "lblPtyInsertGender")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("gender");
                        document.getElementById(sender.get_id().replace("rcbPartySearch", "lblPtyInsertBirDte")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("birth_date");
                        document.getElementById(sender.get_id().replace("rcbPartySearch", "lblPtyInsertMaritalSttaus")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("marital_status");
                    }
                }

                function rcbPartySearch_OnClientDropDownOpened(sender, args) {
                    sender.requestItems(sender.get_text());
                }

                function rcbPartySearch_OnClientItemsRequesting(sender, args) {                  
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbPartySearch_OnClientItemsRequested(sender, args) {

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
                                var err_msg = sender.get_items().getItem(0).get_attributes().getAttribute("err_msg");
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(err_msg);
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbPartySearch_OnClientSelectedIndexChanging(sender, args) {
                    if (args.get_item() != null) {
                        args.get_item().set_text(args.get_item().get_attributes().getAttribute("fid_ssn"));
                    }
                }

                function cvGroupForGrid_ClientValidationFunction(sender, args) {
                    var rcbGroups = $find(sender.id.replace("cvGroupforGrid", "ucGroupForGrid_rcbGroup"));
                    if (rcbGroups.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rbPtyDelete_OnClientClicking(sender, args) {
                    if (!confirm("Are you sure you want to delete this Party?")) {
                        args.set_cancel(true);
                    }
                }

                function rcbCombo_OnClientKeyPressing(Sender, args) {
                    if (Sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            Sender.set_value(Sender.get_highlightedItem().get_value());
                        }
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
            </script>
        </telerik:RadScriptBlock>
        <div style="border-bottom-style: none">
            <table id="tb1Partymaster" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <table runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadButton ID="btnSelPtyMst" AutoPostBack="true" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                    <telerik:RadDataForm ID="rdfParties" runat="server" Datasourcecount="0" DataSourceID="edsparties"
                                        resolvedrendermode="Classic" DataKeyNames="PTY_ID" Width="100%">
                                        <ValidationSettings ValidationGroup="valParty" CommandsToValidate="PeformInsert,Update" />
                                        <ItemTemplate>
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <table runat="server">
                                                <tr>
                                                    <td valign="top" style="width: 20px;">
                                                        <asp:ImageButton ID="imgInsSearchEmp" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                            ToolTip="Search Employee" OnClientClick="return rbFind_OnClientClicked(this);" />&nbsp;&nbsp;&nbsp;
                                                    </td>
                                                    <td align="left" valign="top">
                                                        <asp:Label ID="lblPtyNum" runat="server" Text="Pty Num"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbPtyNum" runat="server" MaxLength="12" Width="110px" Text='<%# Bind("PTY_NUM") %>'
                                                            TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblPNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvPyNum" runat="server" ControlToValidate="rtbPtyNum"
                                                            ErrorMessage="Please enter Pty Num" ForeColor="Red" ValidationGroup="valParty"
                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbType" runat="server" Width="110px" SelectedValue='<%# Bind("PTY_TYPE") %>'
                                                            TabIndex="2" OnClientKeyPressing="rcbCombo_OnClientKeyPressing" Filter="StartsWith"
                                                            MarkFirstMatch="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="PERSON" Value="PER" />
                                                                <telerik:RadComboBoxItem Text="PARTY" Value="PTY" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSSN" runat="server" Text="TIN/SSN"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbSSn" runat="server" MaxLength="12" Width="110px" Text='<%# Bind("FID_SSN") %>'
                                                            TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblPySSN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvSSN" runat="server" ControlToValidate="rtbSSn"
                                                            ErrorMessage="Please enter TIN/SSN" ForeColor="Red" ValidationGroup="valParty"
                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbMemberID" runat="server" MaxLength="12" Width="110px" Text='<%# Eval("MEMBER_ID") %>'
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>                                                   
                                                </tr>
                                                <tr>
                                                    <td valign="top" height="30px">
                                                        <asp:ImageButton ID="NotesButton" runat="server" ImageUrl="~/Picture/Notes.png" ToolTip="Notes"
                                                            Width="18px" Height="18px" OnClientClick="return ImgNotesButton_OnClientClick(this);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbNme" runat="server" MaxLength="40" Width="110px" Style="text-transform: uppercase"
                                                            Text='<%# Bind("NAME") %>' TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblNme" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvNme" runat="server" ControlToValidate="rtbNme"
                                                            ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="valParty" Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblFirNme" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbFirName" runat="server" MaxLength="40" Width="110px" Style="text-transform: uppercase"
                                                            Text='<%# Bind("FIRST_NAME") %>' TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMidIni" runat="server" Text="MI"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbMidIni" runat="server" MaxLength="10" Width="30px" Style="text-transform: uppercase"
                                                            Text='<%# Bind("MIDDLE_INITIAL") %>' TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMariStat" runat="server" Text="Marital Status"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbMaritalStatus" runat="server" Width="110px" AutoPostBack="false"
                                                            SelectedValue='<%# Bind("MARITAL_STATUS") %>' TabIndex="7" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="SINGLE" Value="SINGLE" />
                                                                <telerik:RadComboBoxItem Text="MARRIED" Value="MARRIED" />
                                                                <telerik:RadComboBoxItem Text="WIDOWED" Value="WIDOWED" />
                                                                <telerik:RadComboBoxItem Text="DIVORCED" Value="DIVORCED" />
                                                                <telerik:RadComboBoxItem Text="SEPARATED" Value="SEPARATED" />
                                                                <telerik:RadComboBoxItem Text="UNKNOWN" Value="UNKNOWN" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td height="30px"></td>
                                                    <td valign="top" height="30px">
                                                        <asp:Label ID="lblGender" runat="server" Text="Gender"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbGender" runat="server" Width="110px" SelectedValue='<%# Bind("GENDER") %>'
                                                            TabIndex="8" OnClientKeyPressing="rcbCombo_OnClientKeyPressing" Filter="StartsWith"
                                                            MarkFirstMatch="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="MALE" Value="M" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="FEMALE" Value="F" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDOB" runat="server" Text="DOB "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="115px" AutoPostBack="false"
                                                            DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy"
                                                            MaxDate="01/01/3000" DbSelectedDate='<%# Bind("BIRTH_DATE") %>' DateInput-TabIndex="9">
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSchoolDate" runat="server" Text="School Date "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpSchoolDate" runat="server" Width="110px" AutoPostBack="false"
                                                            DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy"
                                                            DbSelectedDate='<%# Bind("SCHOOL_ENROLLMENT_DATE") %>' DateInput-TabIndex="10">
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblNpiNum" runat="server" Text="NPI Num"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbNpiNum" runat="server" MaxLength="80" Width="110px" Text='<%# Bind("NPI") %>'
                                                            TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td></td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDOD" runat="server" Text="Date of Death"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpDOD" runat="server" Width="110px" AutoPostBack="false"
                                                            DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy"
                                                            DbSelectedDate='<%# Bind("DATE_OF_DEATH") %>' DateInput-TabIndex="12">
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInterfacePtyNum" runat="server" Text="Interface Pty Num"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbIntPtyNum" runat="server" MaxLength="40" Width="110px"
                                                            Text='<%# Bind("INTERFACE_PTY_NUM") %>' TabIndex="13" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDep" runat="server" Text="Dependent ID"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbDep" runat="server" MaxLength="2" Width="30px" Text='<%# Bind("DEP_ID") %>'
                                                            TabIndex="14" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="center" colspan="9" height="30px">
                                                        <telerik:RadButton ID="rbPtySave" runat="server" CommandName="PerformInsert" ToolTip="Save"
                                                            Text="Save" ValidationGroup="valParty" TabIndex="15">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbPtyCancel" runat="server" CommandName="Cancel" ToolTip="Cancel"
                                                            Text="Cancel" TabIndex="16">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <table runat="server">
                                                <tr>
                                                    <td valign="top" style="width: 20px;">
                                                        <asp:ImageButton ID="imgEditSearchEmp" runat="server" Height="18px" Width="18px"
                                                            ImageUrl="~/Picture/FindImage.jpg" ToolTip="Search Employee" OnClientClick="return rbFind_OnClientClicked(this);" />&nbsp;&nbsp;&nbsp;
                                                    </td>
                                                    <td valign="top" style="width: 25px;">
                                                        <asp:ImageButton ID="imgEditAddEmp" runat="server" Height="18px" Width="18px" ToolTip="Add New Employee"
                                                            ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClick="imgInsAddEmp_OnClick" />
                                                    </td>
                                                    <td align="left" valign="top">
                                                        <asp:Label ID="lblPtyNum" runat="server" Text="Pty Num"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbPtyNum" runat="server" MaxLength="12" Width="110px" Text='<%# Bind("PTY_NUM") %>'
                                                            TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblPNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvPyNum" runat="server" ControlToValidate="rtbPtyNum"
                                                            ErrorMessage="Please enter Pty Num" ForeColor="Red" ValidationGroup="valParty"
                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbType" runat="server" Width="110px" SelectedValue='<%# Bind("PTY_TYPE") %>'
                                                            OnClientKeyPressing="rcbCombo_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                            TabIndex="2">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="PERSON" Value="PER" />
                                                                <telerik:RadComboBoxItem Text="PARTY" Value="PTY" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSSN" runat="server" Text="TIN/SSN"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbSSn" runat="server" MaxLength="12" Width="110px" Text='<%# Bind("FID_SSN") %>'
                                                            TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblPySSN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvSSN" runat="server" ControlToValidate="rtbSSn"
                                                            ErrorMessage="Please enter TIN/SSN" ForeColor="Red" ValidationGroup="valParty"
                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbMemberID" runat="server" MaxLength="12" Width="110px" Text='<%# Eval("MEMBER_ID") %>'
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>                                                   
                                                </tr>
                                                <tr>
                                                    <td height="30px"></td>
                                                    <td valign="top" height="30px">
                                                        <asp:ImageButton ID="NotesButton" runat="server" ImageUrl="~/Picture/Notes.png" ToolTip="Notes"
                                                            Width="18px" Height="18px" OnClientClick="return ImgNotesButton_OnClientClick(this);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbNme" runat="server" MaxLength="40" Width="110px" Style="text-transform: uppercase"
                                                            Text='<%# Bind("NAME") %>' TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblNme" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvNme" runat="server" ControlToValidate="rtbNme"
                                                            ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="valParty" Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblFirNme" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbFirName" runat="server" MaxLength="40" Width="110px" Style="text-transform: uppercase"
                                                            Text='<%# Bind("FIRST_NAME") %>' TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMidIni" runat="server" Text="MI"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbMidIni" runat="server" MaxLength="10" Width="30px" Style="text-transform: uppercase"
                                                            Text='<%# Bind("MIDDLE_INITIAL") %>' TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMariStat" runat="server" Text="Marital Status"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbMaritalStatus" runat="server" Width="110px" AutoPostBack="false"
                                                            SelectedValue='<%# Bind("MARITAL_STATUS") %>' TabIndex="7" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="SINGLE" Value="SINGLE" />
                                                                <telerik:RadComboBoxItem Text="MARRIED" Value="MARRIED" />
                                                                <telerik:RadComboBoxItem Text="WIDOWED" Value="WIDOWED" />
                                                                <telerik:RadComboBoxItem Text="DIVORCED" Value="DIVORCED" />
                                                                <telerik:RadComboBoxItem Text="SEPARATED" Value="SEPARATED" />
                                                                <telerik:RadComboBoxItem Text="UNKNOWN" Value="UNKNOWN" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td height="30px"></td>
                                                    <td></td>
                                                    <td valign="top" height="30px">
                                                        <asp:Label ID="lblGender" runat="server" Text="Gender"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbGender" runat="server" Width="100px" SelectedValue='<%# Bind("GENDER") %>'
                                                            OnClientKeyPressing="rcbCombo_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                            TabIndex="8">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="MALE" Value="M" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="FEMALE" Value="F" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDOB" runat="server" Text="DOB "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="115px" AutoPostBack="false"
                                                            MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000" DbSelectedDate='<%# Bind("BIRTH_DATE") %>'
                                                            DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" DateInput-TabIndex="9">
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSchoolDate" runat="server" Text="School Date "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpSchoolDate" runat="server" Width="110px" AutoPostBack="false"
                                                            MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("SCHOOL_ENROLLMENT_DATE") %>'
                                                            DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" DateInput-TabIndex="10">
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblNpiNum" runat="server" Text="NPI Num"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbNpiNum" runat="server" MaxLength="80" Width="110px" Text='<%# Bind("NPI") %>'
                                                            TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td></td>
                                                    <td></td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDOD" runat="server" Text="Date of Death"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpDOD" runat="server" Width="110px" AutoPostBack="false"
                                                            MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy" DbSelectedDate='<%# Bind("DATE_OF_DEATH") %>'
                                                            DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" DateInput-TabIndex="12">
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInterfacePtyNum" runat="server" Text="Interface Pty Num"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbIntPtyNum" runat="server" MaxLength="40" Width="110px"
                                                            Text='<%# Bind("INTERFACE_PTY_NUM") %>' TabIndex="13">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDep" runat="server" Text="Dependent ID"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbDep" runat="server" MaxLength="2" Width="30px" Text='<%# Bind("DEP_ID") %>'
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="14">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="center" colspan="9">
                                                        <telerik:RadButton ID="rbPtySave" runat="server" CommandName="Update" ToolTip="Update"
                                                            Text="Update" ValidationGroup="valParty" TabIndex="15">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbPtyCancel" runat="server" CommandName="Cancel" ToolTip="Cancel"
                                                            Text="Cancel" TabIndex="16">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbPtyDelete" runat="server" CommandName="Delete" ToolTip="Delete"
                                                            Text="Delete" OnClientClicking="rbPtyDelete_OnClientClicking" TabIndex="17">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </EditItemTemplate>
                                        <EmptyDataTemplate>
                                            <table runat="server">
                                                <tr>
                                                    <td valign="top" style="width: 20px;">
                                                        <asp:ImageButton ID="imgEditSearchEmp" runat="server" Height="18px" Width="18px"
                                                            ImageUrl="~/Picture/FindImage.jpg" ToolTip="Search Employee" OnClientClick="return rbFind_OnClientClicked(this);" />&nbsp;&nbsp;&nbsp;
                                                    </td>
                                                    <td valign="top" style="width: 25px;">
                                                        <asp:ImageButton ID="imgEditAddEmp" runat="server" Height="18px" Width="18px" ToolTip="Add New Employee"
                                                            ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClick="imgInsAddEmp_OnClick" />
                                                    </td>
                                                    <td align="left" valign="top">
                                                        <asp:Label ID="lblPtyNum" runat="server" Text="Pty Num"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="120px" align="left">
                                                        <telerik:RadTextBox ID="rtbPtyNum" runat="server" MaxLength="12" Width="110px" TabIndex="1"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblPNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvPyNum" runat="server" ControlToValidate="rtbPtyNum"
                                                            ErrorMessage="Please enter Pty Num" ForeColor="Red" ValidationGroup="valParty"
                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbType" runat="server" Width="110px" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" TabIndex="2">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="PERSON" Value="PER" />
                                                                <telerik:RadComboBoxItem Text="PARTY" Value="PTY" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSSN" runat="server" Text="TIN/SSN"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbSSn" runat="server" MaxLength="12" Width="110px" TabIndex="3"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblPySSN" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvSSN" runat="server" ControlToValidate="rtbSSn"
                                                            ErrorMessage="Please enter TIN/SSN" ForeColor="Red" ValidationGroup="valParty"
                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbMemberID" runat="server" MaxLength="12" Width="110px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </telerik:RadTextBox>
                                                    </td>                                                    
                                                </tr>
                                                <tr>
                                                    <td></td>
                                                    <td valign="top" height="30px">
                                                        <asp:ImageButton ID="NotesButton" runat="server" ImageUrl="~/Picture/Notes.png" ToolTip="Notes"
                                                            Width="18px" Height="18px" OnClientClick="return ImgNotesButton_OnClientClick(this);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbNme" runat="server" MaxLength="40" Width="110px" Style="text-transform: uppercase"
                                                            TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblNme" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvNme" runat="server" ControlToValidate="rtbNme"
                                                            ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="valParty" Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblFirNme" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbFirName" runat="server" MaxLength="40" Width="110px" Style="text-transform: uppercase"
                                                            TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMidIni" runat="server" Text="MI"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbMidIni" runat="server" MaxLength="10" Width="30px" Style="text-transform: uppercase"
                                                            TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMariStat" runat="server" Text="Marital Status"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbMaritalStatus" runat="server" Width="110px" AutoPostBack="false"
                                                            TabIndex="7" OnClientKeyPressing="rcbCombo_OnClientKeyPressing" Filter="StartsWith"
                                                            MarkFirstMatch="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="SINGLE" Value="SINGLE" />
                                                                <telerik:RadComboBoxItem Text="MARRIED" Value="MARRIED" />
                                                                <telerik:RadComboBoxItem Text="WIDOWED" Value="WIDOWED" />
                                                                <telerik:RadComboBoxItem Text="DIVORCED" Value="DIVORCED" />
                                                                <telerik:RadComboBoxItem Text="SEPARATED" Value="SEPARATED" />
                                                                <telerik:RadComboBoxItem Text="UNKNOWN" Value="UNKNOWN" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td height="30px"></td>
                                                    <td></td>
                                                    <td valign="top" height="30px">
                                                        <asp:Label ID="lblGender" runat="server" Text="Gender"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbGender" runat="server" Width="110px" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" TabIndex="8">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="MALE" Value="M" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="FEMALE" Value="F" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDOB" runat="server" Text="DOB "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="115px" AutoPostBack="false"
                                                            MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            DateInput-TabIndex="9">
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSchoolDate" runat="server" Text="School Date "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpSchoolDate" runat="server" Width="110px" AutoPostBack="false"
                                                            MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            DateInput-TabIndex="10">
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblNpiNum" runat="server" Text="NPI Num"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbNpiNum" runat="server" MaxLength="80" Width="110px" TabIndex="11"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td></td>
                                                    <td></td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDOD" runat="server" Text="Date of Death"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpDOD" runat="server" Width="110px" AutoPostBack="false"
                                                            MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            DateInput-TabIndex="12">
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblInterfacePtyNum" runat="server" Text="Interface Pty Num"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbIntPtyNum" runat="server" MaxLength="40" Width="110px"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="13">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDep" runat="server" Text="Dependent ID"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbDep" runat="server" MaxLength="2" Width="30px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="14">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </EmptyDataTemplate>
                                    </telerik:RadDataForm>
                                    <asp:EntityDataSource ID="edsparties" runat="server" DefaultContainerName="Entities"
                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                        EntitySetName="PARTIES">
                                        <InsertParameters>
                                            <asp:ControlParameter ControlID="hfMstPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                                        </InsertParameters>
                                    </asp:EntityDataSource>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <telerik:RadTabStrip ID="rtsPartyMaster" runat="server" MultiPageID="rmpPartyMaster"
                                        SelectedIndex="0" AutoPostBack="false" OnClientTabSelected="rtsPartyMaster_OnClientTabSelected">
                                        <Tabs>
                                            <telerik:RadTab Text="Types" PageViewID="rpvTypes" runat="server" Value="PtyTypes"
                                                Selected="true">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="Address" PageViewID="rpvAddress" runat="server" Value="PtyAddress">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="Contact Info" PageViewID="rpvContactInfo" Value="PtyContactInfo"
                                                runat="server">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="Dependents" PageViewID="rpvDependents" runat="server" Value="PtyDependents">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="Contact Of" PageViewID="rpvContactOf" runat="server" Value="PtyContactOf">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="Groups" PageViewID="rpvGroups" runat="server" Value="PtyGroups">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="Plans" PageViewID="rpvPlans" runat="server" Value="PtyPlans">
                                            </telerik:RadTab>
                                        </Tabs>
                                    </telerik:RadTabStrip>
                                    <telerik:RadMultiPage ID="rmpPartyMaster" runat="server" SelectedIndex="0">
                                        <telerik:RadPageView ID="rpvTypes" runat="server">
                                            <table id="tbPtyTyp" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgPtyTyp" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                            AllowSorting="true" CellSpacing="0" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                                                            Width="65%">
                                                            <ValidationSettings ValidationGroup="valPtyUsg" />
                                                            <ClientSettings>
                                                                <Selecting AllowRowSelect="true" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <ClientEvents OnGridCreated="GridCreated" OnCommand="rgPtyTyp_OnCommand" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="PTY_USG_ID" CommandItemDisplay="Top"
                                                                EditMode="InPlace">
                                                                <CommandItemSettings AddNewRecordText="Add Party Type" />
                                                                <CommandItemTemplate>
                                                                    <table id="tblPtyMstCmItmTmplte" runat="server" width="100%">
                                                                        <tr>
                                                                            <td style="width: 20px">
                                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                    ToolTip="Add Party Type" OnClientClick=" return imgAddRecordPty_OnClientClick(this);"
                                                                                    CommandName="InitInsert" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddRecordPty_OnClientClick(this);"
                                                                                    CommandName="InitInsert" Text="Add Party Type" SkinID="NoBold"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkPtyClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkPtyLnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PtyTypEditColumn">
                                                                        <HeaderStyle Width="50px" Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Center" Width="50px" Wrap="false" VerticalAlign="Top" />
                                                                    </telerik:GridEditCommandColumn>
                                                                    <telerik:GridTemplateColumn DataField="PARTY_TYPES.DESCRIPTION" FilterControlAltText="Filter PARTY_TYPES.DESCRIPTION column"
                                                                        HeaderText="Party Type" SortExpression="PARTY_TYPES.DESCRIPTION" UniqueName="PARTY_TYPES.DESCRIPTION"
                                                                        AutoPostBackOnFilter="true" FilterControlWidth="40%">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadComboBox ID="rcbDescription" runat="server" DataSourceID="edsPartyTypes"
                                                                                OnClientKeyPressing="rcbCombo_OnClientKeyPressing" Filter="StartsWith" DataTextField="DESCRIPTION"
                                                                                DataValueField="PTY_TYP_ID" DropDownWidth="300px" EmptyMessage="Select" HighlightTemplatedItems="true"
                                                                                MarkFirstMatch="true" SelectedValue='<%# Bind("PTY_TYP_ID") %>' Width="200px"
                                                                                TabIndex="21">
                                                                                <HeaderTemplate>
                                                                                    <table width="500px">
                                                                                        <tr>
                                                                                            <td align="left" style="width: 100px;">
                                                                                                <asp:Label ID="lblDesc" runat="server" Text="Description" Width="150px"></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </HeaderTemplate>
                                                                                <ItemTemplate>
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td>
                                                                                                <asp:Label ID="lblItDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'
                                                                                                    Width="150px"></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </ItemTemplate>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblMandPtyCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvPtyCode" runat="server" ControlToValidate="rcbDescription"
                                                                                Display="Dynamic" ErrorMessage="Please select Party Type" ForeColor="Red" ValidationGroup="valPtyUsg">
                                                                            </asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblPtyDesc" runat="server" SkinID="NoBold" Text='<%# Eval("PARTY_TYPES.DESCRIPTION") %>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                                        UniqueName="PtyTypDelColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Party Type - {0}?"
                                                                        ConfirmTextFields="PARTY_TYPES.DESCRIPTION">
                                                                        <HeaderStyle Width="50px" Wrap="true" />
                                                                        <ItemStyle HorizontalAlign="Center" Width="50px" Wrap="true" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                                <EditFormSettings>
                                                                    <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="PtyTypEditColumn">
                                                                    </EditColumn>
                                                                </EditFormSettings>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="center">
                                                        <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red" Text=""></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                            <asp:EntityDataSource ID="edsPartyUsage" runat="server" DefaultContainerName="Entities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="PARTY_USAGES" Include="PARTY_TYPES">
                                                <%--     <WhereParameters>
                                                <asp:ControlParameter ControlID="hfMstPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                                            </WhereParameters>--%>
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfMstPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                                                </InsertParameters>
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsPartyTypes" runat="server" DefaultContainerName="Entities"
                                                EnableFlattening="False" EntitySetName="PARTY_TYPES" OrderBy="it.DESCRIPTION">
                                            </asp:EntityDataSource>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvAddress" runat="server" Width="100%">
                                            <div id="divPtyAddress" runat="server">
                                            </div>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvContactInfo" runat="server" Width="100%">
                                            <div id="divPtyContacts" runat="server">
                                            </div>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvDependents" runat="server" Width="100%">
                                            <table width="100%" style="table-layout: fixed;">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgPtyMasDependents" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                            ResolvedRenderMode="Classic" AllowAutomaticDeletes="True" AllowSorting="true"
                                                            AllowFilteringByColumn="false" DataSourceID="edsPtyMasDependent" AllowAutomaticInserts="false"
                                                            AllowAutomaticUpdates="false" Width="100%">
                                                            <ValidationSettings ValidationGroup="vgPtyMstDep" />
                                                            <ClientSettings>
                                                                <Selecting AllowRowSelect="true" />
                                                                <ClientEvents OnGridCreated="GridCreated" OnCommand="rgPtyMasDependents_OnCommand" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                            </ClientSettings>
                                                            <MasterTableView CommandItemDisplay="Top" DataKeyNames="PTY_REL_ID" EditMode="InPlace"
                                                                AllowMultiColumnSorting="true" DataSourceID="edsPtyMasDependent" ClientDataKeyNames="PTY_REL_ID"
                                                                AutoGenerateColumns="false">                                                               
                                                                <CommandItemTemplate>
                                                                    <table id="tblPtyDepCmItmTmplte" runat="server" width="100%">
                                                                        <tr>
                                                                            <td style="white-space: nowrap; ">                                                                              
                                                                                <asp:Label ID="lblDependent" runat="server" Text="Dependents"></asp:Label>
                                                                            </td>                                                                            
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkPtyDepClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkPtyDepLnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>                                                                   
                                                                    <telerik:GridTemplateColumn HeaderText="Relationship" DataType="System.String" DataField="RELATIONSHIP_TYPES.REL_CODE"
                                                                        FilterControlAltText="Filter RELATIONSHIP_TYPES.REL_CODE column" UniqueName="RELATIONSHIP_TYPES.REL_CODE"
                                                                        AutoPostBackOnFilter="true" SortExpression="RELATIONSHIP_TYPES.REL_CODE">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadComboBox ID="rcbPtyMstRelationship" runat="server" DataSourceID="edsPtyMasRelat"
                                                                                DataValueField="REL_TYP_ID" DataTextField="REL_CODE" AppendDataBoundItems="true"
                                                                                OnClientKeyPressing="rcbCombo_OnClientKeyPressing" EmptyMessage="Select" Filter="StartsWith"
                                                                                Width="75%" SelectedValue='<%# Bind("REL_TYP_ID") %>' MarkFirstMatch="true" TabIndex="41">
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblRelaCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                            <asp:RequiredFieldValidator ID="rfvRelaCde" runat="server" ControlToValidate="rcbPtyMstRelationship"
                                                                                ErrorMessage="Please select Relationship" ForeColor="Red" ValidationGroup="vgPtyMstDep"
                                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblRelaship" runat="server" SkinID="NoBold" Text='<%#Eval("RELATIONSHIP_TYPES.REL_CODE")%>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" VerticalAlign="Top" />
                                                                        <ItemStyle Width="200px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="PARTIES.FID_SSN" SortExpression="PARTIES.FID_SSN"
                                                                        AutoPostBackOnFilter="true" UniqueName="PARTIES.FID_SSN" HeaderText="SSN" FilterControlAltText="Filter PARTIES.FID_SSN column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblPtySSN" runat="server" Text='<%#Eval("PARTIES.FID_SSN")%>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <InsertItemTemplate>
                                                                            <table cellpadding="0" cellspacing="0">
                                                                                <tr>
                                                                                    <td style="border-style: none; padding-left: 0px">
                                                                                        <telerik:RadComboBox ID="rcbPartySearch" runat="server" AppendDataBoundItems="true"
                                                                                            EmptyMessage="" OnClientDropDownOpened="rcbPartySearch_OnClientDropDownOpened"
                                                                                            OnClientLoad="rcbPartySearch_OnClientLoad" Width="70%" DropDownWidth="600px"
                                                                                            OnClientItemsRequested="rcbPartySearch_OnClientItemsRequested" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                                                                            OnClientSelectedIndexChanged="rcbPartySearch_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbPartySearch_OnClientItemsRequesting"
                                                                                            HighlightTemplatedItems="true" EnableAutomaticLoadOnDemand="false" TabIndex="42"
                                                                                            AutoPostBack="false" EnableLoadOnDemand="true" OnClientSelectedIndexChanging="rcbPartySearch_OnClientSelectedIndexChanging"
                                                                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                                            <HeaderTemplate>
                                                                                                <table width="100%" style="table-layout: fixed;">
                                                                                                    <tr>
                                                                                                        <td align="left" style="width: 20%;">
                                                                                                            <asp:Label ID="lblfidssn" runat="server" Text="SSN"></asp:Label>
                                                                                                        </td>
                                                                                                        <td align="left" style="width: 20%;">
                                                                                                            <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                                                                                        </td>
                                                                                                        <td align="left" style="width: 30%;">
                                                                                                            <asp:Label ID="lblFirstName" runat="server" Text="First Name">
                                                                                                            </asp:Label>
                                                                                                        </td>
                                                                                                        <td align="left" style="width: 30%;">
                                                                                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                                                                                            </asp:Label>
                                                                                                        </td>
                                                                                                        <td align="left" style="width: 20%;">
                                                                                                            <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                                                                            </asp:Label>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </HeaderTemplate>
                                                                                            <ClientItemTemplate>
                                                                                      <table  width="100%" style="table-layout: fixed;" >
                                                                                      <tr>
                                                                                      <td align="left" style="width: 20%;">
                                                                                        #= Text #
                                                                                       </td>
                                                                                          <td align="left" style="width: 20%;">
                                                                                              #= Attributes.member_id #
                                                                                          </td>
                                                                                        <td align="left" style="width: 30%;">
                                                                                            #= Attributes.first_name #     
                                                                                        </td>
                                                                                         <td align="left" style="width: 30%;">
                                                                                            #= Attributes.name #     
                                                                                        </td>
                                                                                         <td align="left" style="width: 20%;">
                                                                                            #= Attributes.birth_date #     
                                                                                        </td>
                                                                                      </tr>
                                                                                      </table>
                                                                                            </ClientItemTemplate>
                                                                                            <WebServiceSettings Path="PartyMaster.aspx" Method="GetParties">
                                                                                            </WebServiceSettings>
                                                                                        </telerik:RadComboBox>
                                                                                        <asp:Label ID="lblReqPtyMstSSN" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                        <br />
                                                                                        <asp:RequiredFieldValidator ID="rfvSSN" runat="server" ControlToValidate="rcbPartySearch"
                                                                                            ErrorMessage="Please select SSN" ForeColor="Red" ValidationGroup="vgPtyMstDep"
                                                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </InsertItemTemplate>
                                                                        <HeaderStyle Width="200px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                                        <ItemStyle Width="200px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="PARTIES.MEMBER_ID" SortExpression="PARTIES.MEMBER_ID"
                                                                        AutoPostBackOnFilter="true" UniqueName="PARTIES.MEMBER_ID" HeaderText="Member ID" FilterControlAltText="Filter PARTIES.MEMBER_ID column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblMemberID" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.MEMBER_ID")%>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <InsertItemTemplate>
                                                                            <asp:Label ID="lblPtyInsertMemberID" runat="server" SkinID="NoBold" TabIndex="43"></asp:Label>
                                                                        </InsertItemTemplate>
                                                                        <HeaderStyle Width="200px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                                        <ItemStyle Width="200px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="PARTIES.NAME" SortExpression="PARTIES.NAME"
                                                                        AutoPostBackOnFilter="true" UniqueName="PARTIES.NAME" HeaderText="Name" FilterControlAltText="Filter PARTIES.NAME column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblSSNName" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.NAME")%>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <InsertItemTemplate>
                                                                            <asp:Label ID="lblPtyInsertSSNName" runat="server" SkinID="NoBold" TabIndex="44"></asp:Label>
                                                                        </InsertItemTemplate>
                                                                        <HeaderStyle Width="300px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                                        <ItemStyle Width="300px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="PARTIES.FIRST_NAME" SortExpression="PARTIES.FIRST_NAME"
                                                                        AutoPostBackOnFilter="true" UniqueName="PARTIES.FIRST_NAME" HeaderText="First Name"
                                                                        FilterControlAltText="Filter PARTIES.FIRST_NAME column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblSSNFirstName" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.FIRST_NAME")%>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <InsertItemTemplate>
                                                                            <asp:Label ID="lblPtyInsertFirstName" runat="server" SkinID="NoBold" TabIndex="45"></asp:Label>
                                                                        </InsertItemTemplate>
                                                                        <HeaderStyle Width="300px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                                        <ItemStyle Width="300px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="PARTIES.GENDER" SortExpression="PARTIES.GENDER"
                                                                        AutoPostBackOnFilter="true" UniqueName="PARTIES.GENDER" HeaderText="Gender" FilterControlAltText="Filter PARTIES.GENDER column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblPtyGender" runat="server" SkinID="NoBold" Text='<%# IIf(Eval("PARTIES.GENDER") = "M", "Male", "Female") %>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <InsertItemTemplate>
                                                                            <asp:Label ID="lblPtyInsertGender" runat="server" SkinID="NoBold" TabIndex="46"></asp:Label>
                                                                        </InsertItemTemplate>
                                                                        <HeaderStyle Width="200px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                                        <ItemStyle Width="200px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="PARTIES.BIRTH_DATE" SortExpression="PARTIES.BIRTH_DATE"
                                                                        AutoPostBackOnFilter="true" UniqueName="PARTIES.BIRTH_DATE" HeaderText="DOB"
                                                                        FilterControlAltText="Filter PARTIES.BIRTH_DATE column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblPtyBirDate" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.BIRTH_DATE", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <InsertItemTemplate>
                                                                            <asp:Label ID="lblPtyInsertBirDte" runat="server" SkinID="NoBold" TabIndex="47"></asp:Label>
                                                                        </InsertItemTemplate>
                                                                        <HeaderStyle Width="200px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                                        <ItemStyle Width="200px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="PARTIES.MARITAL_STATUS" SortExpression="PARTIES.MARITAL_STATUS"
                                                                        AutoPostBackOnFilter="true" UniqueName="PARTIES.MARITAL_STATUS" HeaderText="Marital Status"
                                                                        FilterControlAltText="Filter PARTIES.MARITAL_STATUS column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblPtyMatStatus" runat="server" SkinID="NoBold" Text='<%#Eval("PARTIES.MARITAL_STATUS")%>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <InsertItemTemplate>
                                                                            <asp:Label ID="lblPtyInsertMaritalSttaus" runat="server" SkinID="NoBold" TabIndex="48"></asp:Label>
                                                                        </InsertItemTemplate>
                                                                        <HeaderStyle Width="200px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                                        <ItemStyle Width="200px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="CREATED_BY" SortExpression="CREATED_BY" UniqueName="CREATED_BY"
                                                                        HeaderText="Created By" FilterControlAltText="Filter CREATED_BY column" AutoPostBackOnFilter="true">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblCretedBy" runat="server" SkinID="NoBold" Text='<%#Eval("CREATED_BY")%>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <asp:Label ID="lblEdCreatedBY" runat="server" SkinID="NoBold"></asp:Label>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                                        <ItemStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="CREATION_DATE" SortExpression="CREATION_DATE"
                                                                        AutoPostBackOnFilter="true" UniqueName="CREATION_DATE" HeaderText="Creation Date"
                                                                        FilterControlAltText="Filter CREATION_DATE column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblCretedDte" runat="server" SkinID="NoBold" Text='<%#Eval("CREATION_DATE", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <asp:Label ID="lblEdCreatedDte" runat="server" SkinID="NoBold"></asp:Label>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                                        <ItemStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="LAST_UPDATED_BY" SortExpression="LAST_UPDATED_BY"
                                                                        AutoPostBackOnFilter="true" UniqueName="LAST_UPDATED_BY" HeaderText="Last Updated By"
                                                                        FilterControlAltText="Filter LAST_UPDATED_BY column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblLstCretedBy" runat="server" SkinID="NoBold" Text='<%#Eval("LAST_UPDATED_BY")%>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <asp:Label ID="lblEdLstCreatedBy" runat="server" SkinID="NoBold"></asp:Label>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                                        <ItemStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="LAST_UPDATE_DATE" SortExpression="LAST_UPDATE_DATE"
                                                                        AutoPostBackOnFilter="true" UniqueName="LAST_UPDATE_DATE" HeaderText="Last Update Date"
                                                                        FilterControlAltText="Filter LAST_UPDATE_DATE column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblLstCretedDte" runat="server" SkinID="NoBold" Text='<%#Eval("LAST_UPDATE_DATE", "{0:MM-dd-yyyy}")%>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <asp:Label ID="lblEdLstCreatedDte" runat="server" SkinID="NoBold"></asp:Label>
                                                                        </EditItemTemplate>
                                                                        <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                                        <ItemStyle Width="150px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    </telerik:GridTemplateColumn>                                                                   
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:EntityDataSource ID="edsPtyMasRelat" runat="server" AutoGenerateOrderByClause="false"
                                                            DefaultContainerName="Entities" EnableFlattening="False" EntitySetName="RELATIONSHIP_TYPES"
                                                            OrderBy="it.REL_CODE">
                                                        </asp:EntityDataSource>
                                                        <asp:EntityDataSource ID="edsPtyMasDependent" runat="server" DefaultContainerName="Entities"
                                                            EnableDelete="True" EnableFlattening="False" Include="PARTIES,RELATIONSHIP_TYPES"
                                                            EnableInsert="True" OrderBy="it.PARTIES.BIRTH_DATE" EntitySetName="PARTY_RELATIONSHIPS">                                                          
                                                        </asp:EntityDataSource>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblRelated" runat="server" Text="Dependent of"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <table id="tb1Related" runat="server">
                                                            <tr>
                                                                <td>
                                                                    <telerik:RadGrid ID="rgRelatedTo" runat="server" AutoGenerateColumns="False" CellSpacing="0"
                                                                        DataSourceID="sdsRelatedTo" GridLines="None" AllowSorting="True" Width="100%">
                                                                        <MasterTableView DataKeyNames="pty_id" DataSourceID="sdsRelatedTo" CommandItemDisplay="Top"
                                                                            AllowMultiColumnSorting="true">
                                                                            <CommandItemSettings ShowAddNewRecordButton="false" ShowRefreshButton="true" RefreshText="" />
                                                                            <Columns>
                                                                                <telerik:GridBoundColumn DataField="rel_code" FilterControlAltText="Filter REL_CODE column"
                                                                                    HeaderText="Related As" SortExpression="REL_CODE" UniqueName="REL_CODE">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="false" />
                                                                                    <ItemStyle Width="150px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="fid_ssn" FilterControlAltText="Filter FID_SSN column"
                                                                                    HeaderText="SSN" SortExpression="FID_SSN" UniqueName="FID_SSN">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="false" />
                                                                                    <ItemStyle Width="150px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="member_id" FilterControlAltText="Filter MEMBER_ID column"
                                                                                    HeaderText="Member ID" SortExpression="MEMBER_ID" UniqueName="MEMBER_ID">
                                                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="150px" Wrap="false" />
                                                                                    <ItemStyle Width="150px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter NAME column"
                                                                                    HeaderText="Name" SortExpression="NAME" UniqueName="NAME">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="false" />
                                                                                    <ItemStyle Width="150px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="first_name" FilterControlAltText="Filter FIRST_NAME column"
                                                                                    HeaderText="First Name" SortExpression="FIRST_NAME" UniqueName="FIRST_NAME">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="false" />
                                                                                    <ItemStyle Width="150px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="gender" FilterControlAltText="Filter GENDER column"
                                                                                    HeaderText="Gender" SortExpression="GENDER" UniqueName="GENDER">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                                    <ItemStyle Width="100px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="birth_date" FilterControlAltText="Filter BIRTH_DATE column"
                                                                                    HeaderText="DOB" SortExpression="BIRTH_DATE" UniqueName="BIRTH_DATE" DataFormatString="{0:MM-dd-yyyy}">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                                    <ItemStyle Width="100px" Wrap="false" HorizontalAlign="Center" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="marital_status" FilterControlAltText="Filter MARITAL_STATUS column"
                                                                                    HeaderText="Marital Status" SortExpression="MARITAL_STATUS" UniqueName="MARITAL_STATUS">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="false" />
                                                                                    <ItemStyle Width="100px" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="created_by" FilterControlAltText="Filter CREATED_BY column"
                                                                                    HeaderText="Created By" SortExpression="CREATED_BY" UniqueName="CREATED_BY">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                                    <ItemStyle Width="100px" HorizontalAlign="Left" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="creation_date" FilterControlAltText="Filter CREATION_DATE column"
                                                                                    HeaderText="Creation Date" SortExpression="CREATION_DATE" UniqueName="CREATION_DATE"
                                                                                    DataFormatString="{0:MM-dd-yyyy}">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                                                    <ItemStyle Width="150px" HorizontalAlign="Center" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="last_updated_by" FilterControlAltText="Filter LAST_UPDATED_BY column"
                                                                                    HeaderText="Last Updated By" SortExpression="LAST_UPDATED_BY" UniqueName="LAST_UPDATED_BY">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="false" />
                                                                                    <ItemStyle Width="150px" HorizontalAlign="Left" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="last_update_date" FilterControlAltText="Filter LAST_UPDATE_DATE column"
                                                                                    HeaderText="Last Update Date" SortExpression="LAST_UPDATE_DATE" UniqueName="LAST_UPDATE_DATE"
                                                                                    DataFormatString="{0:MM-dd-yyyy}">
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="false" />
                                                                                    <ItemStyle Width="150px" HorizontalAlign="Center" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                            </Columns>
                                                                            <EditFormSettings>
                                                                                <EditColumn UniqueName="RelatedEditColumn" FilterControlAltText="Filter EditCommandColumn1 column">
                                                                                </EditColumn>
                                                                            </EditFormSettings>
                                                                        </MasterTableView>
                                                                    </telerik:RadGrid>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                                <asp:SqlDataSource ID="sdsRelatedTo" runat="server" ProviderName="System.Data.OracleClient"
                                                    SelectCommand="SELECT
	  rt.rel_code
	, p.fid_ssn
    , p.member_id
    , p.name 
	, p.first_name                                                                                      
	, DECODE(p.gender,'M','Male','F','Female') gender   
    , p.birth_date
	, p.marital_status
    , pr.created_by
    , pr.creation_date
    , pr.last_updated_by
    , pr.last_update_date
    , p.pty_id
    , rt.rel_typ_id
FROM
    party_relationships     pr
	JOIN parties            p   ON (pr.principal_pty_id = p.pty_id)	
	JOIN relationship_types rt  ON (pr.rel_typ_id = rt.rel_typ_id)
WHERE
	pr.related_pty_id = :P_PTY_ID
ORDER BY
    p.birth_date">
                                                    <SelectParameters>
                                                        <asp:ControlParameter ControlID="hfMstPtyID" DbType="Int32" PropertyName="Value"
                                                            DefaultValue="0" Name="P_PTY_ID" />
                                                    </SelectParameters>
                                                </asp:SqlDataSource>
                                            </table>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvContactOf" runat="server" Width="100%">
                                            <table id="Table1" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgContactOf" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                            AllowSorting="true" AllowAutomaticUpdates="True" GridLines="None" CellPadding="0"
                                                            Width="70%" AutoGenerateColumns="false" AllowFilteringByColumn="false">
                                                            <GroupingSettings CaseSensitive="false" />
                                                            <MasterTableView DataKeyNames="con_id" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                                <CommandItemSettings ShowRefreshButton="true" ShowAddNewRecordButton="false" />
                                                                <CommandItemTemplate>
                                                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                                                        <tr>
                                                                            <td align="left" style="white-space: nowrap;">
                                                                                <asp:Label ID="lblContactCmdItemTempl" runat="server" Text="Contact Of"></asp:Label>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkContClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkContShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridBoundColumn DataField="CON_TYP_CODE" FilterControlAltText="Filter CON_TYP_CODE column"
                                                                        HeaderText="Contact Type" SortExpression="CON_TYP_CODE" UniqueName="CON_TYP_CODE"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="ENTITY" HeaderText="Entity" AutoPostBackOnFilter="true"
                                                                        UniqueName="ENTITY">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="effective_date" DataType="System.DateTime" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                                        HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                                        AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy}">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="termination_date" DataType="System.DateTime"
                                                                        AutoPostBackOnFilter="true" FilterControlAltText="Filter TERMINATION_DATE column"
                                                                        HeaderText="Term Date" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                                                        DataFormatString="{0:MM-dd-yyyy}">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:SqlDataSource ID="sdsContactOf" runat="server" ProviderName="System.Data.OracleClient"
                                                            SelectCommand="SELECT
                     c.con_id 
                   , pty_pkg.get_contact_caption(c.con_id) entity
                   , c.effective_date
                   , c.termination_date
                   , ct.con_typ_code
    
              FROM
                     contacts c
                     JOIN contact_types ct ON ( c.con_typ_id = ct.con_typ_id ) 
              WHERE
                     c.contact_pty_id = :P_PTY_ID">
                                                            <SelectParameters>
                                                                <asp:ControlParameter ControlID="hfMstPtyID" DbType="Int32" PropertyName="Value"
                                                                    Name="P_PTY_ID" DefaultValue="0" />
                                                            </SelectParameters>
                                                        </asp:SqlDataSource>
                                                    </td>
                                                </tr>
                                            </table>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvGroups" runat="server">
                                            <table id="Table2" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgGroupIns" runat="server" CellSpacing="0" AllowAutomaticDeletes="True"
                                                            AllowSorting="true" AllowFilteringByColumn="false" AllowAutomaticInserts="True"
                                                            AllowAutomaticUpdates="True" Width="70%" DataSourceID="edsGroupInsured">
                                                            <ValidationSettings ValidationGroup="vgPtyGroups" />
                                                            <ClientSettings>
                                                                <Selecting AllowRowSelect="true" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <ClientEvents OnGridCreated="GridCreated" OnCommand="rgGroupIns_OnCommand" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="GRP_INS_ID" CommandItemDisplay="Top"
                                                                DataSourceID="edsGroupInsured" EditMode="InPlace" AllowMultiColumnSorting="true">
                                                                <CommandItemSettings AddNewRecordText="Add Group" />
                                                                <CommandItemTemplate>
                                                                    <table id="tblPortLnkCmItmTmplte" runat="server" width="100%">
                                                                        <tr>
                                                                            <td style="width: 20px">
                                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                    ToolTip="Add Group" OnClientClick=" return imgAddRecordGrp_OnClientClick(this);"
                                                                                    CommandName="InitInsert" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lnkAddGIBtn" runat="server" OnClientClick="return imgAddRecordGrp_OnClientClick(this);"
                                                                                    CommandName="InitInsert" Text="Add Group" SkinID="NoBold"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkGrpClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkGrpLnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PtyGroupEditColumn">
                                                                        <HeaderStyle Width="50px" Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Center" Width="50px" Wrap="false" VerticalAlign="Top" />
                                                                    </telerik:GridEditCommandColumn>
                                                                    <telerik:GridTemplateColumn DataField="GROUPS.GRP_NUM" FilterControlAltText="Filter GROUPS.GRP_NUM column"
                                                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" DataType="System.String"
                                                                        HeaderText="Group Num" SortExpression="GROUPS.GRP_NUM" UniqueName="GROUPS.GRP_NUM">
                                                                        <EditItemTemplate>
                                                                            <asp:Label SkinID="NoBold" ID="lblEditPtyGrpNum" MaxLength="10" runat="server" Width="80%"
                                                                                Text='<%# Eval("GROUPS.GRP_NUM") %>'></asp:Label>
                                                                        </EditItemTemplate>
                                                                        <InsertItemTemplate>
                                                                            <table>
                                                                                <tr align="left">
                                                                                    <td valign="top" align="left" style="border-bottom-style: none">
                                                                                        <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server">
                                                                                        </uc:ucGroupForGrid>
                                                                                    </td>
                                                                                    <td valign="top">
                                                                                        <asp:Label ID="lblrfvGrpNum" runat="server" ForeColor="Red" Text="*" Style="white-space: nowrap;"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td valign="top">
                                                                                        <asp:CustomValidator ID="cvGroupforGrid" runat="server" ErrorMessage="Please select a Group"
                                                                                            Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="" ValidateEmptyText="true"
                                                                                            ForeColor="Red" ClientValidationFunction="cvGroupForGrid_ClientValidationFunction"
                                                                                            ValidationGroup="vgPtyGroups" Display="Dynamic"></asp:CustomValidator>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </InsertItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblGrpNum" runat="server" Text='<%# Eval("GROUPS.GRP_NUM") %>' SkinID="NoBold"
                                                                                Width="10%"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                                        <ItemStyle VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="ANNUAL_SALARY" FilterControlAltText="Filter ANNUAL_SALARY column"
                                                                        HeaderText="Annual Salary" SortExpression="ANNUAL_SALARY" UniqueName="ANNUAL_SALARY"
                                                                        DataType="System.Decimal" AutoPostBackOnFilter="true">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadNumericTextBox ID="rntAnnualSalary" runat="server" MaxLength="9" NumberFormat-DecimalDigits="2"
                                                                                EnabledStyle-HorizontalAlign="Right" Text='<%# Bind("ANNUAL_SALARY") %>' Width="80px"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-AllowRounding="true"
                                                                                ResolvedRenderMode="Classic" TabIndex="52">
                                                                            </telerik:RadNumericTextBox>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblAnnualSalary" runat="server" Text='<%# Eval("ANNUAL_SALARY","{0:n2}") %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="HIRE_DATE" DataType="System.DateTime" FilterControlAltText="Filter HIRE_DATE column"
                                                                        HeaderText="Hire Date" SortExpression="HIRE_DATE" UniqueName="HIRE_DATE" AutoPostBackOnFilter="true">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadDatePicker ID="rdpHireDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                                DbSelectedDate='<%# Bind("HIRE_DATE")%>' Width="100px">
                                                                                <DateInput ID="diHireDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="53">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <asp:Label ID="lblGrpHreDte" runat="server" Text="*" SkinID="clserror">
                                                                            </asp:Label>
                                                                            <asp:RequiredFieldValidator ID="rfvGrpHreDte" runat="server" ControlToValidate="rdpHireDate"
                                                                                Display="Dynamic" ErrorMessage="</br>Please enter Hire Date" ForeColor="Red"
                                                                                ValidationGroup="vgPtyGroups"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblHiredate" runat="server" Text='<%# Eval("HIRE_DATE","{0:MM-dd-yyyy}") %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                                                        FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                                                        SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" AutoPostBackOnFilter="true">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadDatePicker ID="rdpTermdate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                                DbSelectedDate='<%# Bind("TERMINATION_DATE")%>' Width="100px">
                                                                                <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="54">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblTermdate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                                        UniqueName="PtyGroupsDelColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Group - {0}?"
                                                                        ConfirmTextFields="GROUPS.GRP_NUM">
                                                                        <HeaderStyle Width="50px" Wrap="true" />
                                                                        <ItemStyle HorizontalAlign="Center" Width="50px" Wrap="true" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                                <EditFormSettings>
                                                                    <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="PtyGroupEditColumn">
                                                                    </EditColumn>
                                                                </EditFormSettings>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:EntityDataSource ID="edsGroupInsured" runat="server" DefaultContainerName="EmploymentEntities"
                                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                            EntitySetName="GROUP_INSURED" Include="GROUPS">
                                                            <%--    <WhereParameters>
                                                            <asp:ControlParameter ControlID="hfMstPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                                                        </WhereParameters>--%>
                                                            <InsertParameters>
                                                                <asp:ControlParameter ControlID="hfMstPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                                                                <asp:ControlParameter ControlID="hfPtyGrpID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                                                <asp:Parameter Name="COBRA_FLAG" DbType="String" DefaultValue="N" />
                                                                <asp:Parameter Name="COBRA_SUBSIDY_FLAG" DbType="String" DefaultValue="N" />
                                                                <asp:Parameter Name="PORTAL_VIEW_FLAG" DbType="String" DefaultValue="Y" />
                                                            </InsertParameters>
                                                            <UpdateParameters>
                                                                <asp:Parameter Name="COBRA_FLAG" DbType="String" DefaultValue="N" />
                                                                <asp:Parameter Name="COBRA_SUBSIDY_FLAG" DbType="String" DefaultValue="N" />
                                                                <asp:Parameter Name="PORTAL_VIEW_FLAG" DbType="String" DefaultValue="Y" />
                                                            </UpdateParameters>
                                                        </asp:EntityDataSource>
                                                        <%--<asp:EntityDataSource ID="edsGroups" runat="server" ConnectionString="name=EmploymentEntities"
                                                        DefaultContainerName="EmploymentEntities" EnableDelete="True" EnableFlattening="False"
                                                        EnableInsert="True" EnableUpdate="True" EntitySetName="GROUPS">
                                                    </asp:EntityDataSource>--%>
                                                    </td>
                                                </tr>
                                            </table>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvPlans" runat="server" Width="100%">
                                            <table id="tb1PrtyPlans" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgPartyPlans" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                            AllowFilteringByColumn="false" AllowAutomaticUpdates="True" GridLines="None"
                                                            AllowSorting="true" CellPadding="0" Width="80%" AutoGenerateColumns="false">
                                                            <ClientSettings>
                                                                <Selecting AllowRowSelect="true" />
                                                            </ClientSettings>
                                                            <GroupingSettings CaseSensitive="false" />
                                                            <MasterTableView DataKeyNames="pln_prt_id" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                                <CommandItemSettings ShowRefreshButton="true" ShowAddNewRecordButton="false" />
                                                                <CommandItemTemplate>
                                                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                                                        <tr>
                                                                            <td align="left" style="white-space: nowrap;">
                                                                                <asp:Label ID="lblCmdItemTempl" runat="server" Text="Plans"></asp:Label>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                                                        HeaderText="Group Num" SortExpression="GRP_NUM" UniqueName="GRP_NUM" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" Wrap="false" />
                                                                        <ItemStyle Width="80px" Wrap="false" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="PLN_NUM" FilterControlAltText="Filter PLN_NUM column"
                                                                        HeaderText="Plan Num" SortExpression="PLN_NUM" UniqueName="PLN_NUM" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle Width="100px" HorizontalAlign="Left" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                                        HeaderText="Effective Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                                        AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy}">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="80px" />
                                                                        <ItemStyle Width="80px" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                                                        FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                                                        AutoPostBackOnFilter="true" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                                                        DataFormatString="{0:MM-dd-yyyy}">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="90px" />
                                                                        <ItemStyle Width="90px" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                                                                        HeaderText="Created By" SortExpression="CREATED_BY" UniqueName="CREATED_BY" AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle Width="100px" HorizontalAlign="Left" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="CREATION_DATE" FilterControlAltText="Filter CREATION_DATE column"
                                                                        HeaderText="Creation Date" SortExpression="CREATION_DATE" UniqueName="CREATION_DATE"
                                                                        AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy}">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle Width="100px" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="LAST_UPDATED_BY" FilterControlAltText="Filter LAST_UPDATED_BY column"
                                                                        HeaderText="Last Updated By" SortExpression="LAST_UPDATED_BY" UniqueName="LAST_UPDATED_BY"
                                                                        AutoPostBackOnFilter="true">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle Width="100px" HorizontalAlign="Left" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="LAST_UPDATE_DATE" FilterControlAltText="Filter LAST_UPDATE_DATE column"
                                                                        HeaderText="Last Update Date" SortExpression="LAST_UPDATE_DATE" UniqueName="LAST_UPDATE_DATE"
                                                                        AutoPostBackOnFilter="true" DataFormatString="{0:MM-dd-yyyy}">
                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                                        <ItemStyle Width="100px" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:SqlDataSource ID="sdsPartyPlans" runat="server" ProviderName="System.Data.OracleClient"
                                                            SelectCommand="SELECT
	g.grp_num
	,g.grp_id
    ,pp.pln_prt_id
    ,p.pln_num
	,pp.effective_date
	,pp.termination_date
	,pp.created_by
	,pp.creation_date
	,pp.last_updated_by
	,pp.last_update_date
FROM
	plan_participants 	    pp		
	JOIN plans	            p	ON (p.pln_id = pp.pln_id)
	JOIN group_insured      gi	ON (gi.grp_ins_id = pp.grp_ins_id)	
	JOIN groups 	        g	ON (g.grp_id = gi.grp_id)
WHERE
	pp.pty_id =:P_PTY_ID">
                                                            <SelectParameters>
                                                                <asp:ControlParameter ControlID="hfMstPtyID" DbType="Int32" PropertyName="Value"
                                                                    Name="P_PTY_ID" DefaultValue="0" />
                                                            </SelectParameters>
                                                        </asp:SqlDataSource>
                                                    </td>
                                                </tr>
                                            </table>
                                        </telerik:RadPageView>
                                    </telerik:RadMultiPage>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfPtyGrpID" runat="server" />
                        <asp:HiddenField ID="hfMstRelID" runat="server" />
                        <asp:HiddenField ID="hfSelPtyID" runat="server" />
                        <asp:HiddenField ID="hfMstPtyID" runat="server" />
                        <uc:ucSearchGroup ID="ucSearchGroup" runat="server" />
                    </td>
                </tr>
            </table>
            <asp:Button ID="btnPtyMstNotes" runat="server" Style="display: none" />
            <telerik:RadWindow ID="rwParties" runat="server" Title="Persons" VisibleStatusbar="false"
                Width="900px" Height="290px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
                KeepInScreenBounds="true" OnClientClose="rwParties_OnClientClose">
                <ContentTemplate>
                    <table id="tblPartySearch" runat="server">
                        <tr>
                            <td>
                                <asp:Label ID="lblSSN" runat="server" Text="SSN/ Member ID: "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbSSN" runat="server" Width="145px" MaxLength="12" TabIndex="1"
                                    onkeydown="return PtytbKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblFirstName" runat="server" Text="First Name : "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="150px" MaxLength="40"
                                    TabIndex="2" onkeydown="return PtytbKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblLastName" runat="server" Text="Name : "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbLastName" runat="server" Width="145px" MaxLength="40"
                                    TabIndex="3" onkeydown="return PtytbKeyPress(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num : "></asp:Label>
                            </td>
                            <td>
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblDOB" runat="server" Text="DOB :"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="100px" Culture="en-US" MaxDate="01-01-3000"
                                    MinDate="01-01-1800">
                                    <DateInput ID="diDob" runat="server" TabIndex="4" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        onkeydown="return PtytbKeyPress(this, event);">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                <asp:Label ID="lblStuID" runat="server" Text="Student ID :"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbStudentID" runat="server" Width="150px" MaxLength="20"
                                    onkeydown="return PtytbKeyPress(this, event);" TabIndex="6">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblrwPtyNum" runat="server" Text="Party Num :"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbrwPtyNum" runat="server" Width="145px" MaxLength="20"
                                    onkeydown="return PtytbKeyPress(this, event);" TabIndex="7">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4" align="center">
                                <telerik:RadButton ID="rbPartyFind" runat="server" Text="Find" AutoPostBack="false"
                                    OnClientClicking="rbPartyFind_OnClientClicking" TabIndex="8">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbClear" runat="server" Text="Clear" AutoPostBack="false"
                                    TabIndex="8" OnClientClicked="rbClear_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgParties" runat="server" AllowSorting="true" AllowPaging="true"
                                    Width="860px" Font-Size="8pt" EnableViewState="false" TabIndex="6" PagerStyle-AlwaysVisible="true"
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
                                            <telerik:GridBoundColumn HeaderText="Party Num" DataField="PtyNum" SortExpression="PtyNum" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="FirstName"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="150px"
                                                ItemStyle-Width="150px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="MI" DataField="MI" SortExpression="MI" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="40px"
                                                ItemStyle-Width="40px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Name" DataField="LastName" SortExpression="LastName"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="150px"
                                                ItemStyle-Width="150px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="SSN" DataField="SSN" SortExpression="SSN" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                                ItemStyle-Width="90px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Member ID" DataField="MemberID" SortExpression="MemberID" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                                ItemStyle-Width="90px">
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
            <div id="divPtyMstNote" runat="server">
                <uc:ucClientNotes ID="ucClientNotes" runat="server" />
            </div>
        </div>
    </form>
</body>
</html>
