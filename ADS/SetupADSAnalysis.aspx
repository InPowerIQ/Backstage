<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupADSAnalysis.aspx.vb"
    Inherits="ADS_SetupADSAnalysis" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagPrefix="UC" TagName="ucGroupForGrid" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formSetupADSAnalysis" runat="server">
    <telerik:RadScriptManager ID="rsmSetupADSAnalysis" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpSetupADSAnalysis" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramSetupADSAnalysis" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblSetupADSAnalysis">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblSetupADSAnalysis" LoadingPanelID="ralpSetupADSAnalysis" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPayBillInfo" runat="server">
        <script language="javascript" type="text/javascript">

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



            function rcbCopyGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["grpUniversity"] = document.getElementById("<%= hfGrpUniversity.ClientID %>").value;

            }

            function rcbCopyGroups_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["grpUniversity"] = document.getElementById("<%= hfGrpUniversity.ClientID %>").value;
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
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

            // Added by Palani  - Begin
            var SelectedIndex;
            var AllowCatSelect = "Y";
            var PrcID;
            var PrcCode;
            var gridCmdName;

            function CategoryAddNewRecordButton_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfCategory.ClientID%>").value == "YES") {
                    alert("Please save or cancel changes");
                    return false;
                }
            }

            function rgADSCategory_OnRowClick(sender, args) {
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }
            }

            function rgADSCategory_OnRowSelecting(sender, args) {
                var rgPrcCategory = $find("<%=rgPrcCategory.ClientID %>");
                if (AllowCatSelect == "Y") {
                    if ((rgPrcCategory.get_editItems().length > 0) || (rgPrcCategory.get_masterTableView().get_insertItem() != null)) {
                        alert("Please save or cancel changes");
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        args.set_cancel(true);
                        AllowCatSelect = "N";
                        sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                        AllowCatSelect = "Y";
                    }
                }
            }

            function rgADSCategory_OnCommand(sender, args) {
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfCategory.ClientID %>").value == "YES") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                }
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgADSCategory")) {
                        args.set_cancel(true);
                    }
                }

                else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                    Page_BlockSubmit = false;
                }
            }

            function rgPrcCategory_OnCommand(sender, args) {
                gridCmdName = args.get_commandName();
                if (args.get_commandName() == "Edit") {
                    PrcID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PRC_ID");
                    PrcCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PROCEDURE_CODES.PRC_CODE");
                    if (document.getElementById("<%= hfCategory.ClientID %>").value == "YES") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                }
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgPrcCategory")) {
                        args.set_cancel(true);
                    }
                }

                else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                    Page_BlockSubmit = false;
                }
            }

            function rgADSAnalysis_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (sender.get_id() == "rgADSCategory") {
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "120px";
                    }
                    if ($find("rgADSCategory").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgADSCategory").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                if (sender.get_id() == "rgPrcCategory") {
                    if (130 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "130px";
                    }
                    if ($find("rgPrcCategory").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgPrcCategory").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }

            function ADSProcCat_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfCategory.ClientID%>").value == "YES") {
                    alert("Please save or cancel changes");
                    return false;
                }
                if ($find("<%=rgADSCategory.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please add a Category Code.");
                    return false;
                }
            }

            function rcbProcCodes_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbProcCodes_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("prcCode"));
                    }
                }
            }

            function rcbProcCodes_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != null) {
                    var ProcDesc = sender.get_selectedItem().get_attributes().getAttribute("description");
                    document.getElementById(sender.get_id().replace("rcbProcCodes", "lblProcDescription")).innerHTML = ProcDesc;
                }
            }

            function rcbProcCodes_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById(sender.get_id().replace("rcbProcCodes", "lblProcDescription")).innerHTML = "";
                }
            }

            function rcbProcCodes_OnClientLoad(sender, args) {
                if (gridCmdName == "Edit") {
                    sender.set_text(PrcCode);
                    sender.set_value(PrcID);
                }
            }

            // Added by Palani - End


            // Added by Prem  -  Begin

            function rgGoal_OnGridCreated(sender, args) {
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

                var decideHt = browserWinHeight - 350;
                var scrollarea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHt > dataHeight) {
                    scrollarea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollarea.style.height = decideHt + "px";
                }
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    scrollarea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }


            function rgsimilar_OnGridCreated(sender, args) {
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

                var decideHt = browserWinHeight - 350;
                var scrollarea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHt > dataHeight) {
                    scrollarea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollarea.style.height = decideHt + "px";
                }
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    scrollarea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            function rcbCopyGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    //  $find("<%= rtbName1.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    var lblGrpid = $telerik.findElement(args.get_item().get_element(), "lblGrpid").innerHTML
                    $find(sender.get_id().replace("rcbCopyGroup", "rtbName1")).set_value(lblGrpid.replace("<em>", "").replace("</em>", ""));
                }
            }

            function rcbCopyGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find(sender.get_id().replace("rcbCopyGroup", "rtbName1")).set_value("");

                }
            }

            function rbCopyGoal_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfGroupID.ClientID %>").value == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
                else if (document.getElementById("<%= rcbCopyGroup.ClientID %>").value == "") {
                    alert("Please select Target Group");
                    args.set_cancel(true);
                }

                else if ($find("rgGoal").get_masterTableView().get_selectedItems().length == 0) {
                    alert("There is no record to copy");
                    args.set_cancel(true);
                }
            }

            function rbCopySimilar_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfGroupID.ClientID %>").value == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
                else if (document.getElementById("<%= rcbCopyGroup.ClientID %>").value == "") {
                    alert("Please select Target Group");
                    args.set_cancel(true);
                }

                else if ($find("rgSimilar").get_masterTableView().get_selectedItems().length == 0) {
                    alert("There is no record to copy");
                    args.set_cancel(true);
                }
            }

            // Added by Prem  -  End

            //     Added By Ramsekar - Begin
            function rgGroupInfo_OnGridCreated(sender, args) {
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

                var decideHt = browserWinHeight - 100;
                var scrollarea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHt > dataHeight) {
                    scrollarea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollarea.style.height = decideHt + "px";
                }
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    scrollarea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            function AddGroupInfo_OnClientClick(sender) {
                if (document.getElementById("<%= hfGroupID.ClientID %>").value == "") {
                    alert("Please select Group");
                    return false;
                }
            }

            function rcbGroup_SelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfGroupID.ClientID %>").value = sender.get_selectedItem().get_value();
                    var combo = $find("<%=rcbCopyGroup.ClientID %>");
                    combo.trackChanges();
                    combo.clearSelection();
                    combo.get_items().clear();
                    combo.commitChanges();
                    $find("<%= rtbName1.ClientID %>").set_value("");

                }
            }

            function rcbGroup_OnClientTextChange(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGroupID.ClientID %>").value = "";
                    var combo = $find("<%=rcbCopyGroup.ClientID %>");
                    combo.trackChanges();
                    combo.clearSelection();
                    combo.get_items().clear();
                    combo.commitChanges();
                    $find("<%= rtbName1.ClientID %>").set_value("");

                }
            }

            function rgGoal_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfGroupID.ClientID%>").value == "") {
                    alert("Please Select Group");
                    return false;
                }
            }

            function rgsimilar_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfGroupID.ClientId %>").value == "") {
                    alert("Please Select Group");
                    return false;
                }
            }

            //     Added By Ramsekar - End

            //     Added By Saranya - Begin
            function rgADSComments_OnGridCreated(sender, args) {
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

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decideHt = browserWinHeight - 100;
                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 5 + "px";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                }
            }

            function rgADSComments_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert") {
                    var reDescription = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "reDescription")).get_text();
                    if (reDescription == "") {
                        alert("Please enter Description.");
                        args.set_cancel(true);
                        return false;
                    }
                }
                if (args.get_commandName() == "Update") {
                    var reDescription = $find(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "reDescription")).get_text();
                    if (reDescription == "") {
                        alert("Please enter Description.");
                        args.set_cancel(true);
                        return false;
                    }
                }
            }
            //     Added By Saranya - End
       
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblSetupADSAnalysis" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsADSAnalysis" runat="server" ResolvedRenderMode="Classic"
                        Width="100%" SelectedIndex="0" MultiPageID="rmpADSAnalysis">
                        <Tabs>
                            <telerik:RadTab Text="Goals and Similar" Value="GoalsandSimilars" PageViewID="rpvGoalsandSimilars"
                                Selected="true">
                            </telerik:RadTab>
                            <telerik:RadTab Text="ADS Comments" Value="ADSComments" PageViewID="rpvADSComments">
                            </telerik:RadTab>
                            <telerik:RadTab Text="ADS Category" Value="ADSCategory" PageViewID="rpvADSCategory">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadMultiPage ID="rmpADSAnalysis" runat="server" SelectedIndex="0" RenderSelectedPageOnly="true">
                        <telerik:RadPageView ID="rpvGoalsandSimilars" runat="server">
                            <table id="tblADSGoalsandSimiliar" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblGrp" runat="server" Text="Group Num: "></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 200px">
                                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblname" runat="server" Text="Name: "></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgGroupInfo" runat="server" DataSourceID="edsADSGroupInfo" GridLines="None"
                                                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticDeletes="True"
                                                        AllowAutomaticInserts="True" AllowAutomaticUpdates="true" Width="100%">
                                                        <ValidationSettings ValidationGroup="valGroupInfo" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="rgGroupInfo_OnGridCreated" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                                                        </ClientSettings>
                                                        <MasterTableView DataSourceID="edsADSGroupInfo" CommandItemDisplay="Top" EditMode="InPlace"
                                                            AutoGenerateColumns="False" DataKeyNames="ADS_GRP_ID">
                                                            <CommandItemSettings AddNewRecordText="Add Group Info" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCmdGroupInfo" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                ToolTip="Add Group Info" CommandName="InitInsert" OnClientClick="return AddGroupInfo_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Group Info" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return AddGroupInfo_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="Edit" InsertText="Save">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="CLASS_CODE" FilterControlAltText="Filter CLASS_CODE column"
                                                                    HeaderText="Class Code" SortExpression="CLASS_CODE" UniqueName="CLASS_CODE">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbClassCode" runat="server" Text='<%# Bind("CLASS_CODE") %>'
                                                                            MaxLength="10" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1"
                                                                            Style="text-transform: uppercase">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblrfvClassCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvClassCode" runat="server" ControlToValidate="rtbClassCode"
                                                                            Display="Dynamic" ErrorMessage="Please enter Class Code" ForeColor="Red" ValidationGroup="valGroupInfo"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblClassCode" runat="server" Text='<%# Eval("CLASS_CODE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="140px"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="RECIPIENT_NAME" FilterControlAltText="Filter RECIPIENT_NAME column"
                                                                    HeaderText="Recipient Name" SortExpression="RECIPIENT_NAME" UniqueName="RECIPIENT_NAME">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRecipientName" runat="server" Text='<%# Bind("RECIPIENT_NAME") %>'
                                                                            MaxLength="60" Width="150px" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblrfvRecipientName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                        <asp:RequiredFieldValidator ID="rfvRecipientName" runat="server" ControlToValidate="rtbRecipientName"
                                                                            Display="Dynamic" ErrorMessage="Please enter Recipient Name" ForeColor="Red"
                                                                            ValidationGroup="valGroupInfo"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRecipientName" runat="server" Text='<%# Eval("RECIPIENT_NAME") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="170px"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="RECIPIENT_EMAIL" FilterControlAltText="Filter RECIPIENT_EMAIL column"
                                                                    HeaderText="Recipient Email" SortExpression="RECIPIENT_EMAIL" UniqueName="RECIPIENT_EMAIL">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbRecipientEmail" runat="server" Text='<%# Bind("RECIPIENT_EMAIL") %>'
                                                                            MaxLength="255" Width="180px" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRecipientEmail" runat="server" Text='<%# Eval("RECIPIENT_EMAIL") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="200px"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                                                    HeaderText="Memo" SortExpression="MEMO" UniqueName="MEMO">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbMemo" runat="server" Text='<%# Bind("MEMO") %>' MaxLength="4000"
                                                                            Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblMemo" runat="server" Text='<%# Eval("MEMO") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="310px"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="310px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                    UniqueName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Group Info - {0}?"
                                                                    ConfirmTextFields="CLASS_CODE">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsADSGroupInfo" runat="server" DefaultContainerName="ADSAnalysisEntities"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="ADS_ANALYSIS_GROUP_INFO">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="hfGroupID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                                        </InsertParameters>
                                                        <UpdateParameters>
                                                            <asp:ControlParameter ControlID="hfGroupID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                                        </UpdateParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                        <table id="tblGoal" runat="server" style="width: 100%; table-layout: fixed">
                                            <tr valign="top">
                                                <td colspan="2" style="width: 50%; table-layout: fixed;">
                                                    <telerik:RadGrid ID="rgGoal" runat="server" DataSourceID="edsADSGoalSimilar" GroupingSettings-CaseSensitive="false"
                                                        AllowAutomaticInserts="True" AllowAutomaticDeletes="True" AllowAutomaticUpdates="True"
                                                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" IsExporting="False" Width="100%">
                                                        <GroupingSettings CaseSensitive="False" />
                                                        <ValidationSettings ValidationGroup="vgADSGoal" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="rgGoal_OnGridCreated" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="false" DataKeyNames="ADS_GOAL_ID" CommandItemDisplay="Top"
                                                            DataSourceID="edsADSGoalSimilar" EditMode="InPlace" AllowMultiColumnSorting="true"
                                                            AllowSorting="true">
                                                            <CommandItemSettings AddNewRecordText="Add Goal" RefreshText="" />
                                                            <CommandItemTemplate>
                                                                <table id="tblGoal" runat="server" width="100%">
                                                                    <tr>
                                                                        <td style="width: 20px;">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                CommandName="InitInsert" ToolTip="Add Goal" OnClientClick="return rgGoal_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lnkAddGoal" runat="server" Text="Add Goal" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return rgGoal_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 70px">
                                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 63px">
                                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="Show Filter"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" style="white-space: nowrap; width: 20px;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditcategoryCode">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="ADS_CATEGORIES.CATEGORY_CODE" FilterControlAltText="Filter ADS_CATEGORIES.CATEGORY_CODE column"
                                                                    HeaderText="Category" SortExpression="ADS_CATEGORIES.CATEGORY_CODE" UniqueName="ADS_CATEGORIES.CATEGORY_CODE"
                                                                    DataType="System.String" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <asp:Label ID="lblEidtCategoryCode" runat="server" Text='<%# Eval("ADS_CATEGORIES.DESCRIPTION") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </EditItemTemplate>
                                                                    <InsertItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbCategory" runat="server" SelectedValue='<%# Bind("ADS_CAT_ID") %>'
                                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                            Height="200px" DataTextField="Description" Width="190px" DropDownWidth="200px"
                                                                            DataValueField="ADS_CAT_ID" EmptyMessage="Select" DataSourceID="sdsGoalCategories"
                                                                            TabIndex="1">
                                                                            <HeaderTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td style="width: 100px;" align="left">
                                                                                            <asp:Label ID="lblHdrCategroyCode" runat="server" Text="Category"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </HeaderTemplate>
                                                                            <ItemTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td style="width: 200px">
                                                                                            <asp:Label ID="lblitDescription" runat="server" SkinID="NoBold" Text='<%# Eval("Description") %>'></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </ItemTemplate>
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblMandcategory" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvcategory" runat="server" ControlToValidate="rcbCategory"
                                                                            Display="Dynamic" ErrorMessage=" <br/>Please select category" ForeColor="Red"
                                                                            ValidationGroup="vgADSGoal"></asp:RequiredFieldValidator>
                                                                    </InsertItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblCategoryCode" runat="server" Text='<%# Eval("ADS_CATEGORIES.DESCRIPTION") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="UNITS" FilterControlAltText="Filter UNITS column"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Goal" SortExpression="UNITS"
                                                                    UniqueName="UNITS" CurrentFilterFunction="EqualTo">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbGoal" runat="server" Text='<%# Bind("UNITS") %>'
                                                                            Width="100px" MaxLength="12" TabIndex="2" MinValue="1">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblErrUnits" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvUnits" runat="server" ControlToValidate="rntbGoal"
                                                                            Display="Dynamic" ErrorMessage=" <br/>Please enter Goal" ForeColor="Red" ValidationGroup="vgADSGoal"></asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblUnits" runat="server" Text='<%# Eval("UNITS")%>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure want to delete Goal for - {0}?"
                                                                    ConfirmTextFields="ADS_CATEGORIES.CATEGORY_CODE" FilterControlAltText="Filter delete  Column"
                                                                    UniqueName="DeleteCategoryCode">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:SqlDataSource ID="sdsGoalCategories" runat="server" ProviderName="System.Data.OracleClient"
                                                        SelectCommand=" SELECT 
                                                                  ac.ads_cat_id
	                                                              , ac.category_code
	                                                              , ac.description
                                                            FROM
	                                                              ads_categories ac
                                                            WHERE not Exists (Select 1 From ads_goal_similar ags where ags.ads_cat_id = ac.ads_cat_id AND ags.grp_id = :P_GRP_ID AND ags.record_type = 'GOAL')
                                                            order by 3">
                                                        <SelectParameters>
                                                            <asp:ControlParameter ControlID="hfGroupID" DbType="Int32" Name="P_GRP_ID" PropertyName="Value" />
                                                        </SelectParameters>
                                                    </asp:SqlDataSource>
                                                    <asp:EntityDataSource ID="edsADSGoalSimilar" runat="server" DefaultContainerName="ADSAnalysisEntities"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="ADS_GOAL_SIMILAR" Include="ADS_CATEGORIES" OrderBy="it.ADS_CATEGORIES.DESCRIPTION">
                                                        <InsertParameters>
                                                            <asp:ControlParameter ControlID="hfGroupID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                                            <asp:Parameter Name="RECORD_TYPE" DbType="String" DefaultValue="GOAL" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                                <td>
                                                    <table id="tblsimilar" runat="server" style="width: 100%; table-layout: fixed">
                                                        <tr valign="top">
                                                            <td colspan="2" style="width: 50%; table-layout: fixed;">
                                                                <telerik:RadGrid ID="rgSimilar" runat="server" DataSourceID="edsADSSimilar" GroupingSettings-CaseSensitive="false"
                                                                    AllowAutomaticInserts="True" AllowAutomaticDeletes="True" AllowAutomaticUpdates="True"
                                                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" IsExporting="False" Width="100%">
                                                                    <GroupingSettings CaseSensitive="False" />
                                                                    <ValidationSettings ValidationGroup="vgADSSimilar" />
                                                                    <ClientSettings>
                                                                        <Selecting AllowRowSelect="true" />
                                                                        <ClientEvents OnGridCreated="rgsimilar_OnGridCreated" />
                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                    </ClientSettings>
                                                                    <MasterTableView AutoGenerateColumns="false" DataKeyNames="ADS_GOAL_ID" CommandItemDisplay="Top"
                                                                        DataSourceID="edsADSSimilar" EditMode="InPlace" AllowMultiColumnSorting="true"
                                                                        AllowSorting="true">
                                                                        <CommandItemSettings AddNewRecordText="Add Similar" RefreshText="" />
                                                                        <CommandItemTemplate>
                                                                            <table id="tblsimilar" runat="server" width="100%">
                                                                                <tr>
                                                                                    <td style="width: 20px;">
                                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                            CommandName="InitInsert" ToolTip="Add similar" OnClientClick="return rgsimilar_OnClientClick(this);" />
                                                                                    </td>
                                                                                    <td style="white-space: nowrap;">
                                                                                        <asp:LinkButton ID="lnkAddsimilar" runat="server" Text="Add Similar" ForeColor="White"
                                                                                            CommandName="InitInsert" OnClientClick="return rgsimilar_OnClientClick(this);"></asp:LinkButton>
                                                                                    </td>
                                                                                    <td align="right" style="white-space: nowrap; width: 70px">
                                                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                                        </asp:LinkButton>
                                                                                    </td>
                                                                                    <td align="right" style="white-space: nowrap; width: 63px">
                                                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="Show Filter"></asp:LinkButton>
                                                                                    </td>
                                                                                    <td align="right" style="white-space: nowrap; width: 20px;">
                                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </CommandItemTemplate>
                                                                        <Columns>
                                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditcategoryCode">
                                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                            </telerik:GridEditCommandColumn>
                                                                            <telerik:GridTemplateColumn DataField="ADS_CATEGORIES.CATEGORY_CODE" FilterControlAltText="Filter ADS_CATEGORIES.CATEGORY_CODE column"
                                                                                HeaderText="Category" SortExpression="ADS_CATEGORIES.CATEGORY_CODE" UniqueName="ADS_CATEGORIES.CATEGORY_CODE"
                                                                                DataType="System.String" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                                                CurrentFilterFunction="StartsWith">
                                                                                <EditItemTemplate>
                                                                                    <asp:Label ID="lblEidtCategoryCode" runat="server" Text='<%# Eval("ADS_CATEGORIES.DESCRIPTION") %>'
                                                                                        SkinID="NoBold"></asp:Label>
                                                                                </EditItemTemplate>
                                                                                <InsertItemTemplate>
                                                                                    <telerik:RadComboBox ID="rcbCategory" runat="server" SelectedValue='<%# Bind("ADS_CAT_ID") %>'
                                                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                                        Height="200px" DataTextField="Description" Width="190px" DropDownWidth="200px"
                                                                                        DataValueField="ADS_CAT_ID" EmptyMessage="Select" DataSourceID="sdsSimilarCategories"
                                                                                        TabIndex="1">
                                                                                        <HeaderTemplate>
                                                                                            <table>
                                                                                                <tr>
                                                                                                    <td style="width: 100px;" align="left">
                                                                                                        <asp:Label ID="lblHdrCategroyCode" runat="server" Text="Category"></asp:Label>
                                                                                                    </td>
                                                                                                </tr>
                                                                                            </table>
                                                                                        </HeaderTemplate>
                                                                                        <ItemTemplate>
                                                                                            <table>
                                                                                                <tr>
                                                                                                    <td style="width: 200px">
                                                                                                        <asp:Label ID="lblitDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                                                    </td>
                                                                                                </tr>
                                                                                            </table>
                                                                                        </ItemTemplate>
                                                                                    </telerik:RadComboBox>
                                                                                    <asp:Label ID="lblMandcategory" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                    <asp:RequiredFieldValidator ID="rfvcategory" runat="server" ControlToValidate="rcbCategory"
                                                                                        Display="Dynamic" ErrorMessage=" <br/>Please select category" ForeColor="Red"
                                                                                        ValidationGroup="vgADSSimilar"></asp:RequiredFieldValidator>
                                                                                </InsertItemTemplate>
                                                                                <ItemTemplate>
                                                                                    <asp:Label ID="lblCategoryCode" runat="server" Text='<%# Eval("ADS_CATEGORIES.DESCRIPTION") %>'
                                                                                        SkinID="NoBold"></asp:Label>
                                                                                </ItemTemplate>
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridTemplateColumn DataField="UNITS" FilterControlAltText="Filter UNITS column"
                                                                                FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Units" SortExpression="UNITS"
                                                                                UniqueName="UNITS" CurrentFilterFunction="EqualTo">
                                                                                <EditItemTemplate>
                                                                                    <telerik:RadNumericTextBox ID="rntbUnits" runat="server" Text='<%# Bind("UNITS") %>'
                                                                                        Width="100px" MaxLength="12" TabIndex="2" MinValue="1">
                                                                                    </telerik:RadNumericTextBox>
                                                                                    <asp:Label ID="lblErrUnits" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                    <asp:RequiredFieldValidator ID="rfvUnits" runat="server" ControlToValidate="rntbUnits"
                                                                                        Display="Dynamic" ErrorMessage=" <br/>Please enter Goal" ForeColor="Red" ValidationGroup="vgADSSimilar"></asp:RequiredFieldValidator>
                                                                                </EditItemTemplate>
                                                                                <ItemTemplate>
                                                                                    <asp:Label ID="lblGoal" runat="server" Text='<%# Eval("UNITS")%>' SkinID="NoBold"></asp:Label>
                                                                                </ItemTemplate>
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="100px" />
                                                                            </telerik:GridTemplateColumn>
                                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure want to delete Similar Units for - {0}?"
                                                                                ConfirmTextFields="ADS_CATEGORIES.CATEGORY_CODE" FilterControlAltText="Filter delete  Column"
                                                                                UniqueName="DeleteCategoryCode">
                                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                            </telerik:GridButtonColumn>
                                                                        </Columns>
                                                                    </MasterTableView>
                                                                </telerik:RadGrid>
                                                                <asp:SqlDataSource ID="sdsSimilarCategories" runat="server" ProviderName="System.Data.OracleClient"
                                                                    SelectCommand=" SELECT 
                                                                                     ac.ads_cat_id
	                                                                                 , ac.category_code
	                                                                                 , ac.description
                                                            FROM
	                                                              ads_categories ac
                                                            WHERE not Exists (Select 1 From ads_goal_similar ags where ags.ads_cat_id = ac.ads_cat_id AND ags.grp_id = :P_GRP_ID AND ags.record_type = 'SIMILAR')
                                                            order by 3">
                                                                    <SelectParameters>
                                                                        <asp:ControlParameter ControlID="hfGroupID" DbType="Int32" Name="P_GRP_ID" PropertyName="Value" />
                                                                    </SelectParameters>
                                                                </asp:SqlDataSource>
                                                                <asp:EntityDataSource ID="edsADSSimilar" runat="server" DefaultContainerName="ADSAnalysisEntities"
                                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                                    EntitySetName="ADS_GOAL_SIMILAR" Include="ADS_CATEGORIES" OrderBy="it.ADS_CATEGORIES.DESCRIPTION">
                                                                    <InsertParameters>
                                                                        <asp:ControlParameter ControlID="hfGroupID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                                                        <asp:Parameter Name="RECORD_TYPE" DbType="String" DefaultValue="SIMILAR" />
                                                                    </InsertParameters>
                                                                </asp:EntityDataSource>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                        <table id="tblGroup" runat="server" width="100%">
                                            <tr>
                                                <td valign="top" style="width: 7%;">
                                                    <asp:Label ID="lblGrp1" runat="server" Text="Target Group: "></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadComboBox ID="rcbCopyGroup" runat="server" Filter="StartsWith" Height="200px"
                                                        DataTextField="Grp_Num" Width="150px" DropDownWidth="450px" DataValueField="GRP_ID"
                                                        EmptyMessage="Select" DataSourceID="sdsGroup" OnClientDropDownClosed="rcbCopyGroup_OnClientDropDownClosed"
                                                        OnClientSelectedIndexChanged="rcbCopyGroup_OnClientSelectedIndexChanged" EnableLoadOnDemand="true">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 120px;">
                                                                        <asp:Label ID="lblGrpNum" runat="server" Text="GrpNum"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 300px;">
                                                                        <asp:Label ID="lblname" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 120px;">
                                                                        <asp:Label ID="lblGrpNum" runat="server" Text='<%# Eval("grp_num") %>' SkinID="NoBold">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 300px">
                                                                        <asp:Label ID="lblGrpid" runat="server" Text='<%# Eval("name") %>' SkinID="NoBold">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td valign="top" align="left">
                                                    <asp:Label ID="lblName1" runat="server" Text="Name:"></asp:Label>
                                                    <telerik:RadTextBox ID="rtbName1" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" Width="300px">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td align="left" style="width: 10%;">
                                                    <telerik:RadButton ID="rbCopyGoal" runat="server" Text="Copy Goal" Width="100px" OnClientClicking="rbCopyGoal_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                                <td align="left" style="width: 40%;">
                                                    <telerik:RadButton ID="rbCopySimilar" runat="server" Text="Copy Similar" Width="100px"
                                                        OnClientClicking="rbCopySimilar_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                            <asp:SqlDataSource ID="sdsGroup" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
                                                  g.grp_id
                                                  , g.grp_num
                                                  , g.name
                                              FROM
                                                 groups g
                                              WHERE
                                                (
                                                    g.school_flag='Y'
                                                     OR
                                                    g.K_12_flag='Y'
                                                )
                                                AND g.grp_id &lt;&gt; :P_GRP_ID">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="hfGroupID" DbType="Int32" Name="P_GRP_ID" PropertyName="Value" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvADSComments" runat="server">
                            <table id="tblADSComments" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgADSComments" runat="server" AllowFilteringByColumn="false"
                                            AllowSorting="True" DataSourceID="edsADSComments" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgADSComments_OnGridCreated" OnCommand="rgADSComments_OnCommand" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgComments" />
                                            <MasterTableView AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="ADS_COMMENT_ID"
                                                DataSourceID="edsADSComments" EditMode="InPlace">
                                                <CommandItemSettings AddNewRecordText="" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add ADS Comments" CommandName="InitInsert" />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkAddADSComments" runat="server" Text="Add ADS Comments" CommandName="InitInsert"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                    CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                    CommandName="ShowFilter">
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
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditComments"
                                                        InsertText="Save">
                                                        <HeaderStyle Width="60px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="AREA" FilterControlAltText="Filter AREA column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Area"
                                                        SortExpression="AREA" UniqueName="AREA" FilterControlWidth="80%">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbArea" runat="server" SelectedValue='<%# Bind("AREA") %>'
                                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                OnClientKeyPressing="OnClientKeyPressing" TabIndex="1" Width="90%">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Text="OverAll" Value="OVERALL" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Treatment" Value="TREATMENT" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Sport" Value="SPORT" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Athletic Trainer" Value="ATHLETIC TRAINER" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Injury" Value="INJURY" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Kiosk" Value="KIOSK" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvArea" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvArea" runat="server" ErrorMessage="Please select Area"
                                                                ValidationGroup="vgComments" ControlToValidate="rcbArea" Display="Dynamic" ForeColor="Red"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblArea" runat="server" Text='<%# Eval("AREA") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="13%" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="13%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="RECORD_TYPE" FilterControlAltText="Filter RECORD_TYPE column"
                                                        HeaderText="Type" SortExpression="RECORD_TYPE" UniqueName="RECORD_TYPE" FilterControlWidth="80%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbRecordType" runat="server" SelectedValue='<%# Bind("RECORD_TYPE") %>'
                                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                OnClientKeyPressing="OnClientKeyPressing" TabIndex="2" Width="90%">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Text="Concerns" Value="CONCERNS" />
                                                                    <telerik:RadComboBoxItem runat="server" Text="Solutions" Value="SOLUTIONS" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblrfvRecordType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvRecordType" runat="server" ErrorMessage="Please select Record Type"
                                                                ValidationGroup="vgComments" ControlToValidate="rcbRecordType" Display="Dynamic"
                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblRecordType" runat="server" Text='<%# Eval("RECORD_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadEditor ID="reDescription" runat="server" Width="90%" NewLineMode="Br"
                                                                MaxTextLength="4000" SkinID="NoBold" EnableResize="false" StripFormattingOnPaste="All"
                                                                Content='<%# Bind("DESCRIPTION") %>' Height="150px" Style="font-family: Segoe UI;
                                                                font-size: 12pt;" EditModes="Design">
                                                                <Tools>
                                                                    <telerik:EditorToolGroup>
                                                                        <telerik:EditorTool Name="Undo" />
                                                                        <telerik:EditorTool Name="Redo" />
                                                                        <telerik:EditorTool Name="Cut" />
                                                                        <telerik:EditorTool Name="Copy" />
                                                                        <telerik:EditorTool Name="Paste" />
                                                                        <telerik:EditorSeparator Visible="true" />
                                                                        <telerik:EditorTool Name="Bold" />
                                                                        <telerik:EditorTool Name="Italic" />
                                                                        <telerik:EditorTool Name="Underline" />
                                                                        <telerik:EditorTool Name="ForeColor" />
                                                                        <telerik:EditorSeparator Visible="true" />
                                                                        <telerik:EditorTool Name="InsertUnorderedList" />
                                                                        <telerik:EditorTool Name="InsertOrderedList" />
                                                                        <telerik:EditorTool Name="JustifyCenter" />
                                                                        <telerik:EditorTool Name="JustifyLeft" />
                                                                        <telerik:EditorTool Name="JustifyFull" />
                                                                        <telerik:EditorTool Name="JustifyRight" />
                                                                    </telerik:EditorToolGroup>
                                                                </Tools>
                                                            </telerik:RadEditor>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="65%" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="65%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteComments" ConfirmTextFormatString="Are you sure you want to delete the Area : {0} ?"
                                                        ConfirmTextFields="AREA">
                                                        <HeaderStyle Width="50px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="50px" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsADSComments" runat="server" ConnectionString="name=ADSAnalysisEntities"
                                            DefaultContainerName="ADSAnalysisEntities" EnableDelete="True" EnableFlattening="False"
                                            EnableInsert="True" EnableUpdate="True" EntitySetName="ADS_COMMENTS" OrderBy="it.AREA">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvADSCategory" runat="server">
                            <table id="tblADSCategory" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgADSCategory" runat="server" Width="700px" DataSourceID="edsCategories"
                                            AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                            AllowFilteringByColumn="false">
                                            <ValidationSettings ValidationGroup="vgADSCategory" />
                                            <ClientSettings EnablePostBackOnRowClick="true">
                                                <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="false" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnRowSelecting="rgADSCategory_OnRowSelecting" OnRowClick="rgADSCategory_OnRowClick"
                                                    OnCommand="rgADSCategory_OnCommand" OnGridCreated="rgADSAnalysis_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="ADS_CAT_ID" DataSourceID="edsCategories"
                                                CommandItemDisplay="Top" AllowSorting="true" AllowMultiColumnSorting="true" EditMode="InPlace">
                                                <CommandItemSettings AddNewRecordText="Add Category" RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table id="tblCategoryCmItmTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add Category" CommandName="InitInsert" OnClientClick="return CategoryAddNewRecordButton_OnClientClick(this);" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="InitInsertButton" OnClientClick="return CategoryAddNewRecordButton_OnClientClick(this);"
                                                                    CommandName="InitInsert" runat="server" Text="Add Category" SkinID="NoBold"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkCatClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkCatShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="EditCatCode">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridBoundColumn DataField="ADS_CAT_ID" Visible="false" DataType="System.Int32"
                                                        FilterControlAltText="Filter ADS_CAT_ID column" HeaderText="ADS_CAT_ID" ReadOnly="True"
                                                        SortExpression="ADS_CAT_ID" UniqueName="ADS_CAT_ID">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="CATEGORY_CODE" FilterControlAltText="Filter CATEGORY_CODE column"
                                                        HeaderText="Category" SortExpression="CATEGORY_CODE" UniqueName="CATEGORY_CODE"
                                                        FilterControlWidth="85%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbCatCode" runat="server" MaxLength="10" Text='<%# Bind("CATEGORY_CODE") %>'
                                                                Width="85%" TabIndex="1" Style="text-transform: uppercase;" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblErrCatCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvCatCode" runat="server" ControlToValidate="rtbCatCode"
                                                                Display="Dynamic" ErrorMessage=" <br/>Please enter Category" ValidationGroup="vgADSCategory"
                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCatCode" runat="server" SkinID="NoBold" Text='<%# Eval("CATEGORY_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                        FilterControlWidth="85%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbCatDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                MaxLength="60" Width="85%" TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblErrCatDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvCatDesc" runat="server" ControlToValidate="rtbCatDesc"
                                                                Display="Dynamic" ErrorMessage=" <br/>Please enter Description" ValidationGroup="vgADSCategory"
                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCatDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                        UniqueName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Category - {0}?"
                                                        ConfirmTextFields="CATEGORY_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsCategories" runat="server" ConnectionString="name=ADSAnalysisEntities"
                                            DefaultContainerName="ADSAnalysisEntities" EnableDelete="True" EnableFlattening="False"
                                            EnableInsert="True" EnableUpdate="True" EntitySetName="ADS_CATEGORIES" OrderBy="it.CATEGORY_CODE">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgPrcCategory" runat="server" DataSourceID="edsProCategory"
                                            Width="700px" AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                            AllowFilteringByColumn="false">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnCommand="rgPrcCategory_OnCommand" OnGridCreated="rgADSAnalysis_OnGridCreated" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgPrcCategory" />
                                            <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="False" DataKeyNames="ADS_PROC_CAT_ID"
                                                DataSourceID="edsProCategory" ClientDataKeyNames="PRC_ID,PROCEDURE_CODES.PRC_CODE"
                                                EditMode="InPlace">
                                                <CommandItemSettings AddNewRecordText="Add Proc Category" RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table id="tblEPosCmItmTmp" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add Procedure" CommandName="InitInsert" OnClientClick="return ADSProcCat_OnClientClick(this);" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="InitInsertButton" CommandName="InitInsert" runat="server" Text="Add Procedure"
                                                                    SkinID="NoBold" OnClientClick="return ADSProcCat_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkProcCatClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkProcCatShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridBoundColumn DataField="ADS_PROC_CAT_ID" DataType="System.Int32" FilterControlAltText="Filter ADS_PROC_CAT_ID column"
                                                        HeaderText="ADS_PROC_CAT_ID" ReadOnly="True" SortExpression="ADS_PROC_CAT_ID"
                                                        UniqueName="ADS_PROC_CAT_ID" Visible="false">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn HeaderText="Procedure Code" DataField="PROCEDURE_CODES.PRC_CODE"
                                                        DataType="System.String" FilterControlAltText="Filter PROCEDURE_CODES.PRC_CODE column"
                                                        SortExpression="PROCEDURE_CODES.PRC_CODE" UniqueName="PROCEDURE_CODES.PRC_CODE"
                                                        FilterControlWidth="85%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbProcCodes" runat="server" OnClientItemsRequesting="rcbProcCodes_OnClientItemsRequesting"
                                                                EnableLoadOnDemand="true" TabIndex="2" AllowCustomText="true" ChangeTextOnKeyBoardNavigation="true"
                                                                DropDownWidth="580px" Width="90%" Height="200px" Filter="StartsWith" MarkFirstMatch="true"
                                                                OnClientKeyPressing="rcbProcCodes_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbProcCodes_OnClientSelectedIndexChanged"
                                                                OnClientDropDownClosed="rcbProcCodes_OnClientDropDownClosed" OnClientLoad="rcbProcCodes_OnClientLoad">
                                                                <WebServiceSettings Method="getProcedureCodes" Path="SetupADSAnalysis.aspx">
                                                                </WebServiceSettings>
                                                                <HeaderTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td align="center" style="width: 130px; min-width: 130px; max-width: 130px;">
                                                                                <asp:Label ID="lblProcedureCode" runat="server" Text="Procedure Code"></asp:Label>
                                                                            </td>
                                                                            <td align="center" style="width: 400px; min-width: 400px; max-width: 400px;">
                                                                                <asp:Label ID="lblProcDesc" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ClientItemTemplate>
                                                                        <table width="100%">
                                                                            <tr>
                                                                                <td align="left" style="width: 130px; vertical-align:top; min-width: 130px; max-width: 130px;">
                                                                                    #= Text #
                                                                                </td>
                                                                                <td align="left" style="width: 400px; min-width: 400px; vertical-align:top; max-width: 400px;">
                                                                                    #= Attributes.description #     
                                                                                </td>                                                            
                                                                            </tr>
                                                                        </table>
                                                                </ClientItemTemplate>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblErrPrcCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvPrcCode" runat="server" ControlToValidate="rcbProcCodes"
                                                                Display="Dynamic" ErrorMessage=" <br/>Please select Procedure Code" ValidationGroup="vgPrcCategory"
                                                                ForeColor="Red"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPrcCode" runat="server" SkinID="NoBold" Text='<%# Eval("PROCEDURE_CODES.PRC_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Font-Bold="false"
                                                            Width="150px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn HeaderText="Description" DataType="System.String" FilterControlAltText="Filter PROCEDURE_CODES.DESCRIPTION column"
                                                        SortExpression="JOB_TRAINING_CATEGORIES.DESCRIPTION" UniqueName="PROCEDURE_CODES.DESCRIPTION"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblProcDescription" runat="server" Text='<%# Eval("PROCEDURE_CODES.DESCRIPTION") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:Label ID="lblProcDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblProcDescrip" runat="server" Text='<%# Eval("PROCEDURE_CODES.DESCRIPTION") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Font-Bold="false"
                                                            Width="300px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter Delete column"
                                                        UniqueName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Procedure - {0}?"
                                                        ConfirmTextFields="ADS_CATEGORIES.CATEGORY_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                                <EditFormSettings>
                                                    <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                    </EditColumn>
                                                </EditFormSettings>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsProCategory" runat="server" ConnectionString="name=ADSAnalysisEntities"
                                            DefaultContainerName="ADSAnalysisEntities" EnableDelete="True" EnableFlattening="False"
                                            EnableInsert="True" EnableUpdate="True" EntitySetName="ADS_PROC_CATEGORIES" Include="ADS_CATEGORIES,PROCEDURE_CODES">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="rgADSCategory" Name="ADS_CAT_ID" DbType="Int32"
                                                    PropertyName="SelectedValue" />
                                                <asp:Parameter Name="PRC_ID" DbType="Int32" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:Parameter Name="PRC_ID" DbType="Int32" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
                <td>
                    <asp:HiddenField ID="hfGroupID" runat="server" />
                    <asp:HiddenField ID="hfCategory" runat="server" />
                    <asp:HiddenField ID="hfGrpNum" runat="server" />
                    <asp:HiddenField ID="hfGrpUniversity" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
