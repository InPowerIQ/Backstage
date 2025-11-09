<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BodyAreaInjuryList.aspx.vb"
    Inherits="ADS_BodyAreaInjuryList" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBodyAreaInjury" runat="server">
    <telerik:RadScriptManager ID="rsmBodyAreaInjury" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramBodyAreaInjury" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblBodyAreaInjury">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblBodyAreaInjury" LoadingPanelID="ralpBodyAreaInjury" />
                    <telerik:AjaxUpdatedControl ControlID="rwInjEncounter" />
                    <telerik:AjaxUpdatedControl ControlID="rwInjSiteEnc" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgInjEncounter">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgInjEncounter" LoadingPanelID="ralpBodyAreaInjury" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgInjSiteEncStatus">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgInjSiteEncStatus" LoadingPanelID="ralpBodyAreaInjury" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadAjaxLoadingPanel ID="ralpBodyAreaInjury" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbSportEvent" runat="server">
        <script type="text/javascript" language="javascript">
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                GridCreated();
            }
            window.onresize = function () {
                GridCreated();
            }

            function GridCreated() {
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                    browserWinWidth = window.innerWidth;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                    browserWinWidth = document.documentElement.clientWidth;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                    browserWinWidth = document.body.clientWidth;
                }
                var otherCtrolHt = 270;
                var SiteHt, injHt;
                var InjSiteGrHt = (browserWinHeight - otherCtrolHt) * 0.24;
                if ($find("<%= rgInjurySite.ClientID %>") != null) {
                    var InjSiteScrollArea = $find("<%= rgInjurySite.ClientID %>").GridDataDiv;
                    var InjSitedataHeight = $find("<%= rgInjurySite.ClientID %>").get_masterTableView().get_element().clientHeight;

                    if (InjSiteGrHt > InjSitedataHeight) {
                        InjSiteScrollArea.style.height = InjSitedataHeight + 17 + "px";
                        SiteHt = InjSitedataHeight + 17;
                        $find("<%= rgInjurySite.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgInjurySite.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        InjSiteScrollArea.style.height = InjSiteGrHt + "px";
                        SiteHt = InjSiteGrHt;
                        $find("<%= rgInjurySite.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    if ($find("<%= rgInjurySite.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                        InjSiteScrollArea.scrollTop = $find("<%= rgInjurySite.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;

                }

                var InjGrHt = (browserWinHeight - otherCtrolHt) * 0.50;
                if ($find("<%= rgInjuries.ClientID %>") != null) {
                    var InjScrollArea = $find("<%= rgInjuries.ClientID %>").GridDataDiv;
                    var InjdataHeight = $find("<%= rgInjuries.ClientID %>").get_masterTableView().get_element().clientHeight;

                    if (InjGrHt > InjdataHeight) {
                        InjScrollArea.style.height = InjdataHeight + 17 + "px";
                        injHt = InjdataHeight + 17;
                        $find("<%= rgInjuries.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgInjuries.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        InjScrollArea.style.height = InjGrHt + "px";
                        injHt = InjGrHt;
                        $find("<%= rgInjuries.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }

                    if ($find("<%= rgInjuries.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                        InjScrollArea.scrollTop = $find("<%= rgInjuries.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;

                }

                var BodyAreaGrHt = (browserWinHeight - otherCtrolHt) * 0.18;
                BPBAHeight = (browserWinHeight - otherCtrolHt) - (SiteHt + injHt);
                if ($find("<%= rgBodyArea.ClientID %>") != null) {
                    var BAScrollArea = $find("<%= rgBodyArea.ClientID %>").GridDataDiv;
                    BAScrollArea.style.height = BPBAHeight + "px";
                    $find("<%= rgBodyArea.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgBodyArea.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";

                    if ($find("<%= rgBodyArea.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                        BAScrollArea.scrollTop = $find("<%= rgBodyArea.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }

                var BodyPartGrHt = (browserWinHeight - otherCtrolHt) * 0.18;
                if ($find("<%= rgBodyPart.ClientID %>") != null) {
                    var BPScrollArea = $find("<%= rgBodyPart.ClientID %>").GridDataDiv;
                    BPScrollArea.style.height = BPBAHeight + "px";
                    $find("<%= rgBodyPart.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";

                    if ($find("<%= rgBodyPart.ClientID %>").get_masterTableView().get_selectedItems().length > 0)
                        BPScrollArea.scrollTop = $find("<%= rgBodyPart.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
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

            function cvEAreaDatalysCode_BodyArea(sender, args) {
                var cbAreaReportingFlag = document.getElementById(sender.id.replace("cvEAreaDatalysCode", "cbAreaReportingFlag"));
                var lblAreaCodeStar = document.getElementById(sender.id.replace("cvEAreaDatalysCode", "lblAreaCodeStar"));
                var rtbEDatalysCode = $find(sender.id.replace("cvEAreaDatalysCode", "rtbEDatalysCode"));
                lblAreaCodeStar.innerHTML = "";
                if (cbAreaReportingFlag.checked != false) {
                    if (rtbEDatalysCode.get_value() == "") {
                        lblAreaCodeStar.innerHTML = "*";
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }
            }

            function cvInjDatCode_rtbEinjDatalysCode(sender, args) {
                var cbInjDatalysFlag = document.getElementById(sender.id.replace("cvInjDatCode", "cbInjDatalysFlag"));
                var lblInjDatCodeStar = document.getElementById(sender.id.replace("cvInjDatCode", "lblInjDatCodeStar"));
                var rtbEinjDatalysCode = $find(sender.id.replace("cvInjDatCode", "rtbEinjDatalysCode"));
                lblInjDatCodeStar.innerHTML = "";
                if (cbInjDatalysFlag.checked != false) {
                    if (rtbEinjDatalysCode.get_value() == "") {
                        lblInjDatCodeStar.innerHTML = "*";
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }
            }

            function rcbAddEncounterStatus_OnClientSelectedIndexChanged(sender, eventArgs) {
                if (sender.get_text() != "") {
                    var senderID = sender.get_element().id;
                    var lblDesc = $telerik.findElement(eventArgs.get_item().get_element(), "lblEncDesc").innerHTML;
                    var lblType = $telerik.findElement(eventArgs.get_item().get_element(), "lblEncType").innerHTML;
                    document.getElementById(senderID.replace("rcbAddEncounterStatus", "lblEEncDesc")).innerHTML = lblDesc.trim();
                    document.getElementById(senderID.replace("rcbAddEncounterStatus", "lblEEncType")).innerHTML = lblType.trim();

                }

            }

            function rcbAddEncounterStatus_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    var senderID = sender.get_element().id;
                    var lblEncDesc = document.getElementById(senderID.replace("rcbAddEncounterStatus", "lblEEncDesc"));
                    lblEncDesc.innerHTML = "";
                    var lblEncType = document.getElementById(senderID.replace("rcbAddEncounterStatus", "lblEEncType"));
                    lblEncType.innerHTML = "";
                }
            }

            function rcbAddInjSiteEncounterStatus_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    var senderID = sender.get_element().id;
                    var lblEncDesc = document.getElementById(senderID.replace("rcbAddEncounterStatus", "lblEEncDesc"));
                    lblEncDesc.innerHTML = "";
                    var lblEncType = document.getElementById(senderID.replace("rcbAddEncounterStatus", "lblEEncType"));
                    lblEncType.innerHTML = "";
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function AddNewButton_OnClientClick(sender) {
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Area") {
                    alert("Please save or cancel Body Area changes");
                    return false;
                }
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Part") {
                    alert("Please save or cancel Body Part changes");
                    return false;
                }
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Injury") {
                    alert("Please save or cancel Injury changes");
                    return false;
                }
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Site") {
                    alert("Please save or cancel Injury Site changes");
                    return false;
                }
            }

            function BodyAreaInjury_Oncommand(sender, args) {
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Area") {
                        alert("Please save or cancel Body Area changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Part") {
                        alert("Please save or cancel Body Part changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Injury") {
                        alert("Please save or cancel Injury changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Site") {
                        alert("Please save or cancel Injury Site changes");
                        args.set_cancel(true);
                    }
                }

                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("ValidateBodyArea")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            function BodyPartInjury_Oncommand(sender, args) {
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Area") {
                        alert("Please save or cancel Body Area changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Part") {
                        alert("Please save or cancel Body Part changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Injury") {
                        alert("Please save or cancel Injury changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Site") {
                        alert("Please save or cancel Injury Site changes");
                        args.set_cancel(true);
                    }
                }

                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("ValidateBodyPart")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }


            function Injury_Oncommand(sender, args) {
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Area") {
                        alert("Please save or cancel Body Area changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Part") {
                        alert("Please save or cancel Body Part changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Injury") {
                        alert("Please save or cancel Injury changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Site") {
                        alert("Please save or cancel Injury Site changes");
                        args.set_cancel(true);
                    }
                }

                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("ValidateInjury")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }


            function InjurySite_Oncommand(sender, args) {
                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Area") {
                        alert("Please save or cancel Body Area changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Part") {
                        alert("Please save or cancel Body Part changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Injury") {
                        alert("Please save or cancel Injury changes");
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Site") {
                        alert("Please save or cancel Injury Site changes");
                        args.set_cancel(true);
                    }
                }

                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("ValidateInjurySite")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            var bodyAreaSelIndex;
            var AllowRowSelect = "Y";
            function rgInj_OnRowClick(sender, args) {
                if (sender.get_masterTableView().get_selectedItems().length > 0)
                    bodyAreaSelIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }

            function rgInj_OnRowSelecting(sender, args) {
                if (AllowRowSelect == "Y") {
                    sender.ClientSettings.EnablePostBackOnRowClick = true;
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Area") {
                        alert("Please save or cancel Body Area changes");
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        AllowRowSelect = "N";
                        sender.get_masterTableView().get_dataItems()[bodyAreaSelIndex].set_selected(true);
                        AllowRowSelect = "Y";
                        args.set_cancel(true);
                    }

                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Part") {
                        alert("Please save or cancel Body Part changes");
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        AllowRowSelect = "N";
                        sender.get_masterTableView().get_dataItems()[bodyAreaSelIndex].set_selected(true);
                        AllowRowSelect = "Y";
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Injury") {
                        alert("Please save or cancel Injury changes");
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        AllowRowSelect = "N";
                        sender.get_masterTableView().get_dataItems()[bodyAreaSelIndex].set_selected(true);
                        AllowRowSelect = "Y";
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Site") {
                        alert("Please save or cancel Injury Site changes");
                        sender.ClientSettings.EnablePostBackOnRowClick = false;
                        AllowRowSelect = "N";
                        sender.get_masterTableView().get_dataItems()[bodyAreaSelIndex].set_selected(true);
                        AllowRowSelect = "Y";
                        args.set_cancel(true);
                    }
                }
            }

            function rgInjEncounter_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var gridHt = 200;
                var rwInjEncounter = $find("<%= rwInjuryEncounter.ClientID %>");
                if (sender.get_masterTableView() != null) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                }

                if (scrollArea != null && dataHeight != null) {
                    if (gridHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }

                    else {
                        scrollArea.style.height = gridHt + "px";
                    }
                }

                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }

                if (rwInjEncounter != null) {
                    rwInjEncounter.set_height(document.getElementById("<%= tblInjEncounter.ClientID %>").clientHeight + 70 + "px");
                }
            }

            function rwInjuryEncounter_OnClientShow(sender, args) {
                rgInjEncounter_OnGridCreated($find("<%= rgInjEncounter.ClientID %>"), '')
            }

            function rgInjSiteEncStatus_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var gridHt = 200;
                var rwmInjSiteEnc = $find("<%= rwmInjSiteEnc.ClientID %>");
                if (sender.get_masterTableView() != null) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                }

                if (scrollArea != null && dataHeight != null) {
                    if (gridHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = gridHt + "px";
                    }
                }

                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }

                if (rwmInjSiteEnc != null) {
                    rwmInjSiteEnc.set_height(document.getElementById("<%= tblInjSiteEncStatus.ClientID %>").clientHeight + 70 + "px");
                }
            }

            function rwInjSiteEnc_OnClientShow(sender, args) {
                rgInjSiteEncStatus_OnGridCreated($find("<%= rgInjSiteEncStatus.ClientID %>"))
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function rwInjEncounter_OnClientBeforeClose(sender, args) {
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please Save or Cancel the changes");
                    args.set_cancel(true);
                    return false;
                }
            }

            function rwInjSiteEnc_OnClientBeforeClose(sender, args) {
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please Save or Cancel the changes");
                    args.set_cancel(true);
                    return false;
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblBodyAreaInjury" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:CheckBox ID="cbShowAll" runat="server" Text="Show All?" AutoPostBack="true"
                        Checked="false" Style="padding-bottom: 5px;" />
                    <asp:HiddenField ID="hfAreaLnk" runat="server" />
                    <asp:HiddenField ID="hfPartLnk" runat="server" />
                    <asp:HiddenField ID="hfInjuriesLnk" runat="server" />
                    <asp:HiddenField ID="hfInjSiteLnk" runat="server" />
                    <asp:HiddenField ID="hfSaveChanges" runat="server" />
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <telerik:RadGrid ID="rgBodyArea" runat="server" AllowFilteringByColumn="False" AllowSorting="True"
                        DataSourceID="edsBodyArea" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True">
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="BodyAreaInjury_Oncommand" OnRowClick="rgInj_OnRowClick"
                                OnRowSelecting="rgInj_OnRowSelecting" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" SaveScrollPosition="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="ValidateBodyArea" />
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="BODY_AREA_ID" DataSourceID="edsBodyArea"
                            AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace" ClientDataKeyNames="BODY_AREA_ID">
                            <CommandItemTemplate>
                                <table id="tblCIT" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Body Area" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Body Area" CommandName="InitInsert"
                                                ToolTip="Add Body Area" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                    InsertText="Save" UpdateText="Update">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="75px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="75px" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                    HeaderText="Disp?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" FilterControlWidth="45%"
                                    AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbBodyAreaDisplayFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbBodyAreaDisplayFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbBodyAreaDispFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbBodyAreaDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbAreaDisplayFlag" runat="server" SkinID="NoBold" TabIndex="1"
                                            Checked='<%# IF(Eval("DISPLAY_FLAG") Is DBNull.Value, "True", IIF(Eval("DISPLAY_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbAreaDisplayFlag" runat="server" Onclick="javascript:return false;"
                                            Style="cursor: default;" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="17%" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="17%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Body Area" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEBodyArea" runat="server" SkinID="NoBold" TabIndex="2"
                                            MaxLength="60" Width="80%" Text='<%# Bind("DESCRIPTION") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblBodyAreaStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvBodyArea" runat="server" ValidationGroup="ValidateBodyArea"
                                            InitialValue="" ControlToValidate="rtbEBodyArea" ForeColor="Red" ErrorMessage="<br>Please enter Body Area"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIBodyArea" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="48%" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="48%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="REPORT_TO_DATALYS_FLAG" FilterControlAltText="Filter REPORT_TO_DATALYS_FLAG column"
                                    HeaderText="Datalys Rpt?" SortExpression="REPORT_TO_DATALYS_FLAG" UniqueName="REPORT_TO_DATALYS_FLAG"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbBodyAreaDatalysFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("REPORT_TO_DATALYS_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbBodyAreaDatalysFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbBodyAreaDatalysFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbBodyAreaDatalysFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("REPORT_TO_DATALYS_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("REPORT_TO_DATALYS_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbAreaReportingFlag" runat="server" SkinID="NoBold" TabIndex="3"
                                            Checked='<%# IF(Eval("REPORT_TO_DATALYS_FLAG") Is DBNull.Value, "False", IIF(Eval("REPORT_TO_DATALYS_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbAreaReportingFlag" Onclick="javascript:return false;" Style="cursor: default;"
                                            runat="server" SkinID="NoBold" Checked='<%# IIF(Eval("REPORT_TO_DATALYS_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="18%" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="18%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DATALYS_CODE" FilterControlAltText="Filter DATALYS_CODE column"
                                    HeaderText="Datalys Code" SortExpression="DATALYS_CODE" UniqueName="DATALYS_CODE"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEDatalysCode" runat="server" TabIndex="4" SkinID="NoBold"
                                            MaxLength="10" Text='<%# Bind("DATALYS_CODE") %>' Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblAreaCodeStar" runat="server" ForeColor="Red"></asp:Label>
                                        <asp:CustomValidator ID="cvEAreaDatalysCode" runat="server" ControlToValidate="rtbEDatalysCode"
                                            Display="Dynamic" ClientValidationFunction="cvEAreaDatalysCode_BodyArea" ErrorMessage="<br>Please enter Datalys Code"
                                            ValidationGroup="ValidateBodyArea" ValidateEmptyText="true" ForeColor="Red"></asp:CustomValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIDatalysCode" runat="server" SkinID="NoBold" Text='<%# Eval("DATALYS_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="20.5%" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="20.5%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteColumn" ConfirmTextFormatString="Are you sure you want to delete this Body Area - {0}?"
                                    ConfirmTextFields="DESCRIPTION">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsBodyArea" runat="server" DefaultContainerName="ADSBodyArea"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="BODY_AREAS" OrderBy="it.DESCRIPTION">
                        <InsertParameters>
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="string" />
                            <asp:Parameter Name="REPORT_TO_DATALYS_FLAG" DbType="string" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="string" />
                            <asp:Parameter Name="REPORT_TO_DATALYS_FLAG" DbType="string" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
                <td valign="top">
                    <telerik:RadGrid ID="rgBodyPart" runat="server" AllowFilteringByColumn="False" AllowSorting="True"
                        DataSourceID="edsBodyPart" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="BodyPartInjury_Oncommand" OnRowClick="rgInj_OnRowClick"
                                OnRowSelecting="rgInj_OnRowSelecting" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" ScrollHeight="100px" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="ValidateBodyPart" />
                        <MasterTableView AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                            AllowMultiColumnSorting="true" AutoGenerateColumns="False" DataKeyNames="BODY_PART_ID"
                            DataSourceID="edsBodyPart" CommandItemDisplay="Top" EditMode="InPlace">
                            <CommandItemTemplate>
                                <table id="tblCIT" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Body Part" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick="return AddNewButton_OnClientClick(this);" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Body Part" CommandName="InitInsert"
                                                ToolTip="Add Body Part" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="70px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="63px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                    InsertText="Save" UpdateText="Update">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                    HeaderText="Disp?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" FilterControlWidth="45%"
                                    AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbBodyPartDisplayFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbBodyPartDisplayFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbBodyPartDisplayFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbBodyPartDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbAreaDisplayFlag" runat="server" SkinID="NoBold" TabIndex="1"
                                            Checked='<%# IF(Eval("DISPLAY_FLAG") Is DBNull.Value, "True", IIF(Eval("DISPLAY_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbAreaDisplayFlag" runat="server" Onclick="javascript:return false;"
                                            Style="cursor: default;" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="18%" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="18%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Body Part" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEBodyArea" runat="server" SkinID="NoBold" TabIndex="2"
                                            MaxLength="60" Width="80%" Text='<%# Bind("DESCRIPTION") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblBodyAreaStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvBodyArea" runat="server" ValidationGroup="ValidateBodyPart"
                                            InitialValue="" ControlToValidate="rtbEBodyArea" ForeColor="Red" ErrorMessage="<br>Please enter Body Part"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIBodyArea" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="48%" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="48%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="REPORT_TO_DATALYS_FLAG" FilterControlAltText="Filter REPORT_TO_DATALYS_FLAG column"
                                    HeaderText="Datalys Rpt?" SortExpression="REPORT_TO_DATALYS_FLAG" UniqueName="REPORT_TO_DATALYS_FLAG"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbBodyPartDatalysFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("REPORT_TO_DATALYS_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbBodyPartDatalysFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbBodyPartDatalysFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbBodyPartDatalysFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("REPORT_TO_DATALYS_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("REPORT_TO_DATALYS_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbAreaReportingFlag" runat="server" SkinID="NoBold" TabIndex="3"
                                            Checked='<%# IF(Eval("REPORT_TO_DATALYS_FLAG") Is DBNull.Value, "False", IIF(Eval("REPORT_TO_DATALYS_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbAreaReportingFlag" Onclick="javascript:return false;" Style="cursor: default;"
                                            runat="server" SkinID="NoBold" Checked='<%# IIF(Eval("REPORT_TO_DATALYS_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="18%" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="18%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DATALYS_CODE" FilterControlAltText="Filter DATALYS_CODE column"
                                    HeaderText="Datalys Code" SortExpression="DATALYS_CODE" UniqueName="DATALYS_CODE"
                                    FilterControlWidth="55%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEDatalysCode" runat="server" TabIndex="4" SkinID="NoBold"
                                            MaxLength="10" Text='<%# Bind("DATALYS_CODE") %>' Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblAreaCodeStar" runat="server" ForeColor="Red"></asp:Label>
                                        <asp:CustomValidator ID="cvEAreaDatalysCode" runat="server" ControlToValidate="rtbEDatalysCode"
                                            Display="Dynamic" ClientValidationFunction="cvEAreaDatalysCode_BodyArea" ErrorMessage="<br>Please enter Datalys Code"
                                            ValidationGroup="ValidateBodyPart" ValidateEmptyText="true" ForeColor="Red"></asp:CustomValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIDatalysCode" runat="server" SkinID="NoBold" Text='<%# Eval("DATALYS_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="20%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteColumn" ConfirmTextFormatString="Are you sure you want to delete this Body Part - {0}?"
                                    ConfirmTextFields="DESCRIPTION">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsBodyPart" runat="server" DefaultContainerName="ADSBodyArea"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="BODY_PARTS" OrderBy="it.DESCRIPTION">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgBodyArea" Name="BODY_AREA_ID" PropertyName="SelectedValue"
                                DbType="Int32" />
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="string" />
                            <asp:Parameter Name="REPORT_TO_DATALYS_FLAG" DbType="string" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="string" />
                            <asp:Parameter Name="REPORT_TO_DATALYS_FLAG" DbType="string" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <asp:Label ID="lblInjErrMge" runat="server" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="2">
                    <telerik:RadGrid ID="rgInjuries" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowFilteringByColumn="False" AllowSorting="True"
                        DataSourceID="edsInjuries" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="Injury_Oncommand" OnRowClick="rgInj_OnRowClick"
                                OnRowSelecting="rgInj_OnRowSelecting" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="0" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="ValidateInjury" />
                        <MasterTableView AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                            AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="Top"
                            DataKeyNames="INJ_ID, DESCRIPTION" DataSourceID="edsInjuries" EditMode="InPlace">
                            <CommandItemTemplate>
                                <table id="tblCIT" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Injury" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Injury" CommandName="InitInsert"
                                                ToolTip="Add Injury" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="70px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="63px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                    InsertText="Save" UpdateText="Update">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="60px" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                    HeaderText="Disp?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" FilterControlWidth="35%"
                                    AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInjuriesFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInjuriesFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInjuriesFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbInjuriesFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInjDisplayFlag" runat="server" SkinID="NoBold" TabIndex="1" Checked='<%# IF(Eval("DISPLAY_FLAG") Is DBNull.Value, "True", IIF(Eval("DISPLAY_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInjDisplayFlag" runat="server" Onclick="javascript:return false;"
                                            Style="cursor: default;" SkinID="NoBold" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="60px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="60px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BILLABLE_FLAG" FilterControlAltText="Filter BILLABLE_FLAG column"
                                    HeaderText="Billable?" SortExpression="BILLABLE_FLAG" UniqueName="BILLABLE_FLAG"
                                    FilterControlWidth="50%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInjuriesBillFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("BILLABLE_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInjuriesBillFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInjuriesBillFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbInjuriesBillFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("BILLABLE_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("BILLABLE_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInjBillableFlag" runat="server" SkinID="NoBold" TabIndex="2"
                                            Checked='<%# IF(Eval("BILLABLE_FLAG") Is DBNull.Value, "True", IIF(Eval("BILLABLE_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInjBillableFlag" Onclick="javascript:return false;" Style="cursor: default;"
                                            runat="server" SkinID="NoBold" Checked='<%# IIF(Eval("BILLABLE_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="58px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="58px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Injury" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION" FilterControlWidth="65%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjury" runat="server" SkinID="NoBold" MaxLength="60"
                                            TabIndex="3" Width="80%" Text='<%# Bind("DESCRIPTION") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblInjuryStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvInjury" runat="server" ValidationGroup="ValidateInjury"
                                            InitialValue="" ControlToValidate="rtbEInjury" ForeColor="Red" ErrorMessage="<br>Please enter Injury"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjury" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ICD_CODE" FilterControlAltText="Filter ICD_CODE column"
                                    HeaderText="ICD Code" SortExpression="ICD_CODE" UniqueName="ICD_CODE" FilterControlWidth="65%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjICDCode" runat="server" TabIndex="4" SkinID="NoBold"
                                            Style="text-transform: uppercase;" Width="80%" MaxLength="30" Text='<%# Bind("ICD_CODE") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjICDCode" runat="server" SkinID="NoBold" Text='<%# Eval("ICD_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BASE_ICD10_CODE" FilterControlAltText="Filter BASE_ICD10_CODE column"
                                    HeaderText="ICD10 Base" SortExpression="BASE_ICD10_CODE" UniqueName="BASE_ICD10_CODE"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbInjBase10Code" runat="server" MaxLength="30" Width="80%"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            SkinID="NoBold" TabIndex="5" Text='<%# Bind("BASE_ICD10_CODE") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblInjBase10Code" runat="server" SkinID="NoBold" Text='<%# Eval("BASE_ICD10_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LATERALITY_RIGHT" FilterControlAltText="Filter LATERALITY_RIGHT column"
                                    HeaderText="Right" SortExpression="LATERALITY_RIGHT" UniqueName="LATERALITY_RIGHT"
                                    FilterControlWidth="35%" AutoPostBackOnFilter="true">                                    
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjLatRight" runat="server" SkinID="NoBold" Width="30px"
                                            Style="text-transform: uppercase;" MaxLength="1" TabIndex="6" Text='<%# Bind("LATERALITY_RIGHT") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjLatRight" runat="server" SkinID="NoBold" Text='<%# Eval("LATERALITY_RIGHT") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="50px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LATERALITY_LEFT" FilterControlAltText="Filter LATERALITY_LEFT column"
                                    HeaderText="Left" SortExpression="LATERALITY_LEFT" UniqueName="LATERALITY_LEFT"
                                    FilterControlWidth="35%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjLatLeft" runat="server" SkinID="NoBold" Width="30px"
                                            Style="text-transform: uppercase;" MaxLength="1" TabIndex="7" Text='<%# Bind("LATERALITY_LEFT") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjLatLeft" runat="server" SkinID="NoBold" Text='<%# Eval("LATERALITY_LEFT") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="50px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BILATERAL" FilterControlAltText="Filter BILATERAL column"
                                    HeaderText="Bilateral" SortExpression="BILATERAL" UniqueName="BILATERAL" FilterControlWidth="50%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjBilateral" runat="server" TabIndex="8" SkinID="NoBold"
                                            Style="text-transform: uppercase;" Width="30px" MaxLength="1" Text='<%# Bind("BILATERAL") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjBilateral" runat="server" SkinID="NoBold" Text='<%# Eval("BILATERAL") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="60px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="60px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LATERALITY_UNSPECIFIED" FilterControlAltText="Filter LATERALITY_UNSPECIFIED column"
                                    HeaderText="Unspecified" SortExpression="LATERALITY_UNSPECIFIED" UniqueName="LATERALITY_UNSPECIFIED"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjLatUnspec" runat="server" TabIndex="9" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="30px" MaxLength="1" Text='<%# Bind("LATERALITY_UNSPECIFIED") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjLatUnspec" runat="server" SkinID="NoBold" Text='<%# Eval("LATERALITY_UNSPECIFIED") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ENC_INITIAL_DEF" FilterControlAltText="Filter ENC_INITIAL_DEF column"
                                    HeaderText="Initial" SortExpression="ENC_INITIAL_DEF" UniqueName="ENC_INITIAL_DEF"
                                    FilterControlWidth="35%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjEncInitial" runat="server" TabIndex="10" Width="30px"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            MaxLength="1" SkinID="NoBold" Text='<%# Bind("ENC_INITIAL_DEF") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjEncInitial" runat="server" SkinID="NoBold" Text='<%# Eval("ENC_INITIAL_DEF") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="50px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ENC_SUBSEQUENT_DEF" FilterControlAltText="Filter ENC_SUBSEQUENT_DEF column"
                                    HeaderText="Subsequent" SortExpression="ENC_SUBSEQUENT_DEF" UniqueName="ENC_SUBSEQUENT_DEF"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjEncSubDef" runat="server" TabIndex="11" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="30px" MaxLength="1" Text='<%# Bind("ENC_SUBSEQUENT_DEF") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjEncSubDef" runat="server" SkinID="NoBold" Text='<%# Eval("ENC_SUBSEQUENT_DEF") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="78px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="78px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ICD10_CHAR_REQ" FilterControlAltText="Filter ICD10_CHAR_REQ column"
                                    HeaderText="Req.Char" SortExpression="ICD10_CHAR_REQ" UniqueName="ICD10_CHAR_REQ"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbEInjICD10ReqChar" runat="server" TabIndex="12"
                                            NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" SkinID="NoBold"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="30px" MaxLength="2" Text='<%# Bind("ICD10_CHAR_REQ") %>'>
                                        </telerik:RadNumericTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjICD10ReqChar" runat="server" SkinID="NoBold" Text='<%# Eval("ICD10_CHAR_REQ") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="" UniqueName="Addnl_Encounter" AllowFiltering="false">
                                    <EditItemTemplate>
                                        <asp:LinkButton ID="lnkEncounter" runat="server" Visible="false">
                                        </asp:LinkButton>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkEncounter" runat="server" Text="7th Char" CommandName="ViewEncounter"
                                            OnClick="lnkEncounter_OnClick">
                                        </asp:LinkButton>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="65px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="65px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EXCLUDE_EVAL_FLAG" FilterControlAltText="Filter EXCLUDE_EVAL_FLAG column"
                                    HeaderText="Excl Eval?" SortExpression="EXCLUDE_EVAL_FLAG" UniqueName="EXCLUDE_EVAL_FLAG"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInjuriesExclFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EXCLUDE_EVAL_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInjuriesExclFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInjuriesExclFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbInjuriesExclFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("EXCLUDE_EVAL_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("EXCLUDE_EVAL_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInjExEvalFlag" runat="server" SkinID="NoBold" TabIndex="13" Checked='<%# IF(Eval("EXCLUDE_EVAL_FLAG") Is DBNull.Value, "False", IIF(Eval("EXCLUDE_EVAL_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInjExEvalFlag" runat="server" Onclick="javascript:return false;"
                                            SkinID="NoBold" Style="cursor: default;" Checked='<%# IIF(Eval("EXCLUDE_EVAL_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="REPORT_TO_DATALYS_FLAG" FilterControlAltText="Filter REPORT_TO_DATALYS_FLAG column"
                                    HeaderText="Datalys Rpt?" SortExpression="REPORT_TO_DATALYS_FLAG" UniqueName="REPORT_TO_DATALYS_FLAG"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInjuriesDatalysFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("REPORT_TO_DATALYS_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInjuriesDatalysFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInjuriesDatalysFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbInjuriesDatalysFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("REPORT_TO_DATALYS_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("REPORT_TO_DATALYS_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInjDatalysFlag" runat="server" SkinID="NoBold" TabIndex="14"
                                            Checked='<%# IF(Eval("REPORT_TO_DATALYS_FLAG") Is DBNull.Value, "False", IIF(Eval("REPORT_TO_DATALYS_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInjDatalysFlag" Onclick="javascript:return false;" Style="cursor: default;"
                                            runat="server" SkinID="NoBold" Checked='<%# IIF(Eval("REPORT_TO_DATALYS_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="80px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DATALYS_CODE" FilterControlAltText="Filter DATALYS_CODE column"
                                    HeaderText="Datalys Code" SortExpression="DATALYS_CODE" UniqueName="DATALYS_CODE"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEinjDatalysCode" runat="server" TabIndex="15" Style="text-transform: uppercase;"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" SkinID="NoBold" Width="80%" MaxLength="10"
                                            Text='<%# Bind("DATALYS_CODE") %>'>
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblInjDatCodeStar" runat="server" ForeColor="Red"></asp:Label>
                                        <asp:CustomValidator ID="cvInjDatCode" runat="server" ControlToValidate="rtbEinjDatalysCode"
                                            Display="Dynamic" ClientValidationFunction="cvInjDatCode_rtbEinjDatalysCode"
                                            ErrorMessage="<br>Please enter <br>Datalys Code" ValidationGroup="ValidateInjury"
                                            ValidateEmptyText="true" ForeColor="Red"></asp:CustomValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjDatalysCode" runat="server" SkinID="NoBold" Text='<%# Eval("DATALYS_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DATALYS_COMPLETION_CODE" FilterControlAltText="Filter DATALYS_COMPLETION_CODE column"
                                    HeaderText="GROUP Code" SortExpression="DATALYS_COMPLETION_CODE" UniqueName="DATALYS_COMPLETION_CODE"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjCompleteCode" runat="server" Style="text-transform: uppercase;"
                                            TabIndex="16" ClientEvents-OnKeyPress="RestrictEnterKey" SkinID="NoBold" Width="80%"
                                            MaxLength="10" Text='<%# Bind("DATALYS_COMPLETION_CODE") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjCompleteCode" runat="server" SkinID="NoBold" Text='<%# Eval("DATALYS_COMPLETION_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DATALYS_BODY_STRUCTURE_CODE" FilterControlAltText="Filter DATALYS_BODY_STRUCTURE_CODE column"
                                    HeaderText="BODY STRUCTURE Code" SortExpression="DATALYS_BODY_STRUCTURE_CODE"
                                    UniqueName="DATALYS_BODY_STRUCTURE_CODE" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjBodyStructure" runat="server" TabIndex="17" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="65%" MaxLength="10" Text='<%# Bind("DATALYS_BODY_STRUCTURE_CODE") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjBodyStructure" runat="server" SkinID="NoBold" Text='<%# Eval("DATALYS_BODY_STRUCTURE_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="160px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GATHER_CONCUSSION_INFO_FLAG" FilterControlAltText="Filter GATHER_CONCUSSION_INFO_FLAG column"
                                    HeaderText="Conc. Info?" SortExpression="GATHER_CONCUSSION_INFO_FLAG" UniqueName="GATHER_CONCUSSION_INFO_FLAG"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInjuriesConcFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("GATHER_CONCUSSION_INFO_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInjuriesConcFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInjuriesConcFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbInjuriesConcFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("GATHER_CONCUSSION_INFO_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("GATHER_CONCUSSION_INFO_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInjGathConcFlag" runat="server" SkinID="NoBold" TabIndex="18"
                                            Checked='<%# IF(Eval("GATHER_CONCUSSION_INFO_FLAG") Is DBNull.Value, "False", IIF(Eval("GATHER_CONCUSSION_INFO_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInjGathConcFlag" runat="server" Onclick="javascript:return false;"
                                            SkinID="NoBold" Style="cursor: default;" Checked='<%# IIF(Eval("GATHER_CONCUSSION_INFO_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteColumn" ConfirmTextFormatString="Are you sure you want to delete this Injury - {0}?"
                                    ConfirmTextFields="DESCRIPTION">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="35px" VerticalAlign="Top" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsInjuries" runat="server" DefaultContainerName="ADSBodyArea"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="INJURIES" OrderBy="it.DESCRIPTION">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgBodyPart" Name="BODY_PART_ID" PropertyName="SelectedValue"
                                DbType="Int32" />
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                            <asp:Parameter Name="REPORT_TO_DATALYS_FLAG" DbType="String" />
                            <asp:Parameter Name="EXCLUDE_EVAL_FLAG" DbType="String" />
                            <asp:Parameter Name="BILLABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="GATHER_CONCUSSION_INFO_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                            <asp:Parameter Name="REPORT_TO_DATALYS_FLAG" DbType="String" />
                            <asp:Parameter Name="EXCLUDE_EVAL_FLAG" DbType="String" />
                            <asp:Parameter Name="BILLABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="GATHER_CONCUSSION_INFO_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:HiddenField ID="hfBodyAreaID" runat="server" />
                    <asp:HiddenField ID="hfBodyPartID" runat="server" />
                </td>
            </tr>
            <tr>
                <td colspan="2">
                    <telerik:RadGrid ID="rgInjurySite" runat="server" AllowFilteringByColumn="False"
                        AllowSorting="True" DataSourceID="edsInjurySite" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="InjurySite_Oncommand" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="true" FrozenColumnsCount="0" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="ValidateInjurySite" />
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="INJ_SITE_ID,DESCRIPTION"
                            AllowMultiColumnSorting="true" DataSourceID="edsInjurySite" EditMode="InPlace">
                            <CommandItemTemplate>
                                <table id="tblCIT" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Injury Site"
                                                ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Injury Site" ToolTip="Add Injury Site"
                                                CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="70px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="63px" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                    InsertText="Save" UpdateText="Update">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="60px" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                    HeaderText="Disp?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" FilterControlWidth="35%"
                                    AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInjurySiteDispFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInjurySiteDispFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInjurySiteDispFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbInjurySiteDispFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInjDisplayFlag" runat="server" SkinID="NoBold" TabIndex="1" Checked='<%# IF(Eval("DISPLAY_FLAG") Is DBNull.Value, "True", IIF(Eval("DISPLAY_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInjDisplayFlag" runat="server" Onclick="javascript:return false;"
                                            Style="cursor: default;" SkinID="NoBold" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="60px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="60px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BILLABLE_FLAG" FilterControlAltText="Filter BILLABLE_FLAG column"
                                    HeaderText="Billable?" SortExpression="BILLABLE_FLAG" UniqueName="BILLABLE_FLAG"
                                    FilterControlWidth="50%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInjurySiteBillFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("BILLABLE_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInjurySiteBillFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInjurySiteBillFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbInjurySiteBillFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("BILLABLE_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("BILLABLE_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInjBillableFlag" runat="server" SkinID="NoBold" TabIndex="2"
                                            Checked='<%# IF(Eval("BILLABLE_FLAG") Is DBNull.Value, "True", IIF(Eval("BILLABLE_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInjBillableFlag" Onclick="javascript:return false;" Style="cursor: default;"
                                            runat="server" SkinID="NoBold" Checked='<%# IIF(Eval("BILLABLE_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="58px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="58px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Injury Site" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjury" runat="server" SkinID="NoBold" Width="80%" MaxLength="60"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" Text='<%# Bind("DESCRIPTION") %>'
                                            Style="text-transform: uppercase;">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblInjuryStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvInjury" runat="server" ValidationGroup="ValidateInjurySite"
                                            InitialValue="" ControlToValidate="rtbEInjury" ForeColor="Red" ErrorMessage="<br>Please enter Injury Site"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjury" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ICD_CODE" FilterControlAltText="Filter ICD_CODE column"
                                    HeaderText="ICD Code" SortExpression="ICD_CODE" UniqueName="ICD_CODE" FilterControlWidth="65%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjICDCode" runat="server" TabIndex="4" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="80%" MaxLength="30" Text='<%# Bind("ICD_CODE") %>'>
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblInjuryICDCodeStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvInjSiteICDCode" runat="server" ValidationGroup="ValidateInjurySite"
                                            InitialValue="" ControlToValidate="rtbEInjICDCode" ForeColor="Red" ErrorMessage="<br>Please enter ICD Code"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjICDCode" runat="server" SkinID="NoBold" Text='<%# Eval("ICD_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BASE_ICD10_CODE" FilterControlAltText="Filter BASE_ICD10_CODE column"
                                    HeaderText="ICD10 Base" SortExpression="BASE_ICD10_CODE" UniqueName="BASE_ICD10_CODE"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbInjBase10Code" runat="server" TabIndex="5" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="80%" MaxLength="30" Text='<%# Bind("BASE_ICD10_CODE") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblInjBase10Code" runat="server" SkinID="NoBold" Text='<%# Eval("BASE_ICD10_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LATERALITY_RIGHT" FilterControlAltText="Filter LATERALITY_RIGHT column"
                                    HeaderText="Right" SortExpression="LATERALITY_RIGHT" UniqueName="LATERALITY_RIGHT"
                                    FilterControlWidth="35%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjLatRight" runat="server" TabIndex="6" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="30px" MaxLength="1" Text='<%# Bind("LATERALITY_RIGHT") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjLatRight" runat="server" SkinID="NoBold" Text='<%# Eval("LATERALITY_RIGHT") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="50px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LATERALITY_LEFT" FilterControlAltText="Filter LATERALITY_LEFT column"
                                    HeaderText="Left" SortExpression="LATERALITY_LEFT" UniqueName="LATERALITY_LEFT"
                                    FilterControlWidth="35%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjLatLeft" runat="server" TabIndex="7" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="30px" MaxLength="1" Text='<%# Bind("LATERALITY_LEFT") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjLatLeft" runat="server" SkinID="NoBold" Text='<%# Eval("LATERALITY_LEFT") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="50px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BILATERAL" FilterControlAltText="Filter BILATERAL column"
                                    HeaderText="Bilateral" SortExpression="BILATERAL" UniqueName="BILATERAL" FilterControlWidth="50%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjBilateral" runat="server" TabIndex="8" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="30px" MaxLength="1" Text='<%# Bind("BILATERAL") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjBilateral" runat="server" SkinID="NoBold" Text='<%# Eval("BILATERAL") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="60px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="60px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LATERALITY_UNSPECIFIED" FilterControlAltText="Filter LATERALITY_UNSPECIFIED column"
                                    HeaderText="Unspecified" SortExpression="LATERALITY_UNSPECIFIED" UniqueName="LATERALITY_UNSPECIFIED"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjLatUnspec" runat="server" TabIndex="9" SkinID="NoBold"
                                            Style="text-transform: uppercase;" MaxLength="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="30px" Text='<%# Bind("LATERALITY_UNSPECIFIED") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjLatUnspec" runat="server" SkinID="NoBold" Text='<%# Eval("LATERALITY_UNSPECIFIED") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ENC_INITIAL_DEF" FilterControlAltText="Filter ENC_INITIAL_DEF column"
                                    HeaderText="Initial" SortExpression="ENC_INITIAL_DEF" UniqueName="ENC_INITIAL_DEF"
                                    FilterControlWidth="35%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjEncInitial" runat="server" TabIndex="10" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="30px" MaxLength="1" Text='<%# Bind("ENC_INITIAL_DEF") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjEncInitial" runat="server" SkinID="NoBold" Text='<%# Eval("ENC_INITIAL_DEF") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="50px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ENC_SUBSEQUENT_DEF" FilterControlAltText="Filter ENC_SUBSEQUENT_DEF column"
                                    HeaderText="Subsequent" SortExpression="ENC_SUBSEQUENT_DEF" UniqueName="ENC_SUBSEQUENT_DEF"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjEncSubDef" runat="server" TabIndex="11" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="30px" MaxLength="1" Text='<%# Bind("ENC_SUBSEQUENT_DEF") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEInjEncSubDef" runat="server" SkinID="NoBold" Text='<%# Eval("ENC_SUBSEQUENT_DEF") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="78px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="78px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ICD10_CHAR_REQ" FilterControlAltText="Filter ICD10_CHAR_REQ column"
                                    HeaderText="Req.Char" SortExpression="ICD10_CHAR_REQ" UniqueName="ICD10_CHAR_REQ"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbEInjICD10ReqChar" runat="server" TabIndex="12"
                                            NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" SkinID="NoBold"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="30px" MaxLength="2" Text='<%# Bind("ICD10_CHAR_REQ") %>'>
                                        </telerik:RadNumericTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjICD10ReqChar" runat="server" SkinID="NoBold" Text='<%# Eval("ICD10_CHAR_REQ") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="" UniqueName="Addnl_Encounter" AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkEncounter" runat="server" Text="7th Char" CommandName="ViewEncounter"
                                            OnClick="lnkInjSiteEncounter_OnClick">
                                        </asp:LinkButton>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:LinkButton ID="lnkEncounter" runat="server" Visible="false">
                                        </asp:LinkButton>
                                    </EditItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="65px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="65px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EXCLUDE_EVAL_FLAG" FilterControlAltText="Filter EXCLUDE_EVAL_FLAG column"
                                    HeaderText="Excl Eval?" SortExpression="EXCLUDE_EVAL_FLAG" UniqueName="EXCLUDE_EVAL_FLAG"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInjurySiteExclFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EXCLUDE_EVAL_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInjurySiteExclFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInjurySiteExclFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbInjurySiteExclFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("EXCLUDE_EVAL_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("EXCLUDE_EVAL_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInjExEvalFlag" runat="server" SkinID="NoBold" TabIndex="13" Checked='<%# IF(Eval("EXCLUDE_EVAL_FLAG") Is DBNull.Value, "False", IIF(Eval("EXCLUDE_EVAL_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInjExEvalFlag" runat="server" Onclick="javascript:return false;"
                                            SkinID="NoBold" Style="cursor: default;" Checked='<%# IIF(Eval("EXCLUDE_EVAL_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="REPORT_TO_DATALYS_FLAG" FilterControlAltText="Filter REPORT_TO_DATALYS_FLAG column"
                                    HeaderText="Datalys Rpt?" SortExpression="REPORT_TO_DATALYS_FLAG" UniqueName="REPORT_TO_DATALYS_FLAG"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInjurySiteDatalysFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("REPORT_TO_DATALYS_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInjurySiteDatalysFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInjurySiteDatalysFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbInjurySiteDatalysFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("REPORT_TO_DATALYS_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("REPORT_TO_DATALYS_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInjDatalysFlag" runat="server" TabIndex="14" SkinID="NoBold"
                                            Checked='<%# IF(Eval("REPORT_TO_DATALYS_FLAG") Is DBNull.Value, "False", IIF(Eval("REPORT_TO_DATALYS_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInjDatalysFlag" Onclick="javascript:return false;" Style="cursor: default;"
                                            runat="server" SkinID="NoBold" Checked='<%# IIF(Eval("REPORT_TO_DATALYS_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DATALYS_CODE" FilterControlAltText="Filter DATALYS_CODE column"
                                    HeaderText="Datalys Code" SortExpression="DATALYS_CODE" UniqueName="DATALYS_CODE"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEinjDatalysCode" runat="server" TabIndex="15" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="80%" MaxLength="10" Text='<%# Bind("DATALYS_CODE") %>'>
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblInjDatCodeStar" runat="server" ForeColor="Red"></asp:Label>
                                        <asp:CustomValidator ID="cvInjDatCode" runat="server" ControlToValidate="rtbEinjDatalysCode"
                                            Display="Dynamic" ClientValidationFunction="cvInjDatCode_rtbEinjDatalysCode"
                                            ErrorMessage="<br>Please enter <br>Datalys Code" ValidationGroup="ValidateInjury"
                                            ValidateEmptyText="true" ForeColor="Red"></asp:CustomValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjDatalysCode" runat="server" SkinID="NoBold" Text='<%# Eval("DATALYS_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DATALYS_COMPLETION_CODE" FilterControlAltText="Filter DATALYS_COMPLETION_CODE column"
                                    HeaderText="GROUP Code" SortExpression="DATALYS_COMPLETION_CODE" UniqueName="DATALYS_COMPLETION_CODE"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjCompleteCode" runat="server" TabIndex="16" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="80%" MaxLength="10" Text='<%# Bind("DATALYS_COMPLETION_CODE") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjCompleteCode" runat="server" SkinID="NoBold" Text='<%# Eval("DATALYS_COMPLETION_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DATALYS_BODY_STRUCTURE_CODE" FilterControlAltText="Filter DATALYS_BODY_STRUCTURE_CODE column"
                                    HeaderText="BODY STRUCTURE Code" SortExpression="DATALYS_BODY_STRUCTURE_CODE"
                                    UniqueName="DATALYS_BODY_STRUCTURE_CODE" FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEInjBodyStructure" runat="server" TabIndex="17" SkinID="NoBold"
                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Width="80%" MaxLength="10" Text='<%# Bind("DATALYS_BODY_STRUCTURE_CODE") %>'>
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIInjBodyStructure" runat="server" SkinID="NoBold" Text='<%# Eval("DATALYS_BODY_STRUCTURE_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="160px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GATHER_CONCUSSION_INFO_FLAG" FilterControlAltText="Filter GATHER_CONCUSSION_INFO_FLAG column"
                                    HeaderText="Conc. Info?" SortExpression="GATHER_CONCUSSION_INFO_FLAG" UniqueName="GATHER_CONCUSSION_INFO_FLAG"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbInjurySiteConcFlag" Width="100%" MarkFirstMatch="true"
                                            runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("GATHER_CONCUSSION_INFO_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbInjurySiteConcFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbInjurySiteConcFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbInjurySiteConcFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("GATHER_CONCUSSION_INFO_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("GATHER_CONCUSSION_INFO_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbInjGathConcFlag" runat="server" SkinID="NoBold" TabIndex="18"
                                            Checked='<%# IF(Eval("GATHER_CONCUSSION_INFO_FLAG") Is DBNull.Value, "False", IIF(Eval("GATHER_CONCUSSION_INFO_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbInjGathConcFlag" runat="server" Onclick="javascript:return false;"
                                            SkinID="NoBold" Style="cursor: default;" Checked='<%# IIF(Eval("GATHER_CONCUSSION_INFO_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="80px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteColumn" ConfirmTextFormatString="Are you sure you want to delete this Injury Site - {0}?"
                                    ConfirmTextFields="DESCRIPTION">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="35px" VerticalAlign="Top" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsInjurySite" runat="server" DefaultContainerName="ADSBodyArea"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="INJURY_SITES" OrderBy="it.DESCRIPTION">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgInjuries" Name="INJ_ID" PropertyName="SelectedValue"
                                DbType="Int32" />
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                            <asp:Parameter Name="REPORT_TO_DATALYS_FLAG" DbType="String" />
                            <asp:Parameter Name="EXCLUDE_EVAL_FLAG" DbType="String" />
                            <asp:Parameter Name="BILLABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="GATHER_CONCUSSION_INFO_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                            <asp:Parameter Name="REPORT_TO_DATALYS_FLAG" DbType="String" />
                            <asp:Parameter Name="EXCLUDE_EVAL_FLAG" DbType="String" />
                            <asp:Parameter Name="BILLABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="GATHER_CONCUSSION_INFO_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                </td>
            </tr>
        </table>
        <telerik:RadWindowManager ID="rwInjuryEncounter" runat="server">
            <Windows>
                <telerik:RadWindow EnableShadow="true" Behaviors="Close, Move" ID="rwInjEncounter"
                    AutoSize="true" Title="ICD-10 7th Character" Opacity="100" VisibleStatusbar="false"
                    OnClientShow="rwInjuryEncounter_OnClientShow" DestroyOnClose="true" runat="server"
                    OnClientBeforeClose="rwInjEncounter_OnClientBeforeClose">
                    <ContentTemplate>
                        <table id="tblInjEncounter" runat="server">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgInjEncounter" runat="server" AllowFilteringByColumn="True"
                                        AllowSorting="True" DataSourceID="edsInjEncStatus" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                        AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                                        <ValidationSettings ValidationGroup="ValidateInjEncounter" />
                                        <ClientSettings>
                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                                            <Selecting AllowRowSelect="true" />
                                            <ClientEvents OnGridCreated="rgInjEncounter_OnGridCreated" />
                                        </ClientSettings>
                                        <MasterTableView AllowFilteringByColumn="False" AllowSorting="false" AutoGenerateColumns="False"
                                            DataKeyNames="INJ_ENC_STA_ID" DataSourceID="edsInjEncStatus" CommandItemDisplay="Top"
                                            EditMode="Inplace">
                                            <CommandItemSettings AddNewRecordText="Add ICD-10 7th Character" ShowRefreshButton="false" />
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                    InsertText="Save">
                                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Top" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="ENC_STA_CODE" FilterControlAltText="Filter ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE column"
                                                    HeaderText="Code" AutoPostBackOnFilter="true" SortExpression="ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE"
                                                    FilterControlWidth="63%" UniqueName="ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE" CurrentFilterFunction="StartsWith">
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbAddEncounterStatus" runat="server" DataTextField="ENC_STA_CODE"
                                                            EnableLoadOnDemand="true" Filter="StartsWith" DataValueField="ADD_ENC_STA_ID"
                                                            OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                            ChangeTextOnKeyBoardNavigation="true" TabIndex="1" AppendDataBoundItems="true"
                                                            OnClientDropDownClosed="rcbAddEncounterStatus_OnClientDropDownClosed" Height="180px"
                                                            DropDownWidth="550px" SelectedValue='<%# Bind("ADD_ENC_STA_ID") %>' EmptyMessage="Select"
                                                            Width="70px" DataSourceID="edsAddEncounterStatus" OnClientSelectedIndexChanged="rcbAddEncounterStatus_OnClientSelectedIndexChanged">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 50px; font: bold;">
                                                                            <b>Code </b>
                                                                        </td>
                                                                        <td style="width: 500px; font: bold;">
                                                                            <b>Description </b>
                                                                        </td>
                                                                        <td align="left" style="font: bold;">
                                                                            <b>Type </b>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 50px">
                                                                            <%# DataBinder.Eval(Container.DataItem, "ENC_STA_CODE")%>
                                                                        </td>
                                                                        <td style="width: 500px">
                                                                            <asp:Label ID="lblEncDesc" runat="server" SkinID="NoBold" Text='<%# DataBinder.Eval(Container.DataItem, "ENC_STA_DESC")%>'></asp:Label>
                                                                        </td>
                                                                        <td align="left">
                                                                            <asp:Label ID="lblEncType" runat="server" SkinID="NoBold" Text='<%# DataBinder.Eval(Container.DataItem, "ENC_STA_TYPE")%>'></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblEnounterCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvEncounterCode" runat="server" ControlToValidate="rcbAddEncounterStatus"
                                                            Display="Dynamic" ErrorMessage="<br/>Please select Code" ValidationGroup="ValidateInjEncounter"
                                                            InitialValue="" ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblEncCode" runat="server" Text='<%#Eval("ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE")%>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" Wrap="True" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC" FilterControlAltText="Filter ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC column"
                                                    HeaderText="Description" AutoPostBackOnFilter="true" SortExpression="ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC"
                                                    FilterControlWidth="63%" UniqueName="ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC" CurrentFilterFunction="StartsWith">
                                                    <InsertItemTemplate>
                                                        <asp:Label ID="lblEEncDesc" runat="server" SkinID="NoBold"></asp:Label></InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEEncDesc" runat="server" Text='<%# Eval("ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC")%>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblEncDesc" runat="server" Text='<%# Eval("ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC")%>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="300px" Wrap="True" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE" FilterControlAltText="Filter ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE column"
                                                    HeaderText="Type" AutoPostBackOnFilter="true" SortExpression="ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE"
                                                    FilterControlWidth="63%" UniqueName="ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE" CurrentFilterFunction="StartsWith">
                                                    <InsertItemTemplate>
                                                        <asp:Label ID="lblEEncType" runat="server" SkinID="NoBold"></asp:Label></InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEEncType" runat="server" Text='<%# Eval("ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE")%>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblEncType" runat="server" Text='<%# Eval("ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE")%>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" Wrap="True" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                    UniqueName="DeleteColumn" ConfirmTextFormatString="Are you sure you want to delete this Code - {0}?"
                                                    ConfirmTextFields="ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE">
                                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="45px" VerticalAlign="Top" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:EntityDataSource ID="edsInjEncStatus" runat="server" DefaultContainerName="ADSBodyArea"
                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                        OrderBy="it.ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE, it.ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC"
                                        EntitySetName="INJ_ENC_STATUSES" Include="ADDL_ENCOUNTER_STATUSES" Where="it.INJ_ID=@INJ_ID">
                                        <InsertParameters>
                                            <asp:ControlParameter ControlID="hfInjId" Name="INJ_ID" DbType="Int32" />
                                        </InsertParameters>
                                        <WhereParameters>
                                            <asp:ControlParameter ControlID="hfInjId" Name="INJ_ID" DbType="Int32" />
                                        </WhereParameters>
                                    </asp:EntityDataSource>
                                </td>
                            </tr>
                        </table>
                        <asp:HiddenField ID="hfInjId" runat="server" />
                    </ContentTemplate>
                </telerik:RadWindow>
            </Windows>
        </telerik:RadWindowManager>
        <telerik:RadWindowManager ID="rwmInjSiteEnc" runat="server">
            <Windows>
                <telerik:RadWindow EnableShadow="true" Behaviors="Close, Move" ID="rwInjSiteEnc"
                    AutoSize="true" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
                    runat="server" OnClientShow="rwInjSiteEnc_OnClientShow" OnClientBeforeClose="rwInjSiteEnc_OnClientBeforeClose">
                    <ContentTemplate>
                        <table id="tblInjSiteEncStatus" runat="server">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgInjSiteEncStatus" runat="server" AllowFilteringByColumn="True"
                                        AllowSorting="True" DataSourceID="edsInjSiteEncStatus" GroupPanelPosition="Top"
                                        ResolvedRenderMode="Classic" AllowAutomaticDeletes="true" AllowAutomaticInserts="true"
                                        AllowAutomaticUpdates="true">
                                        <ValidationSettings ValidationGroup="ValidateInjSiteEncounter" />
                                        <ClientSettings>
                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                                            <Selecting AllowRowSelect="true" />
                                            <ClientEvents OnGridCreated="rgInjSiteEncStatus_OnGridCreated" />
                                        </ClientSettings>
                                        <MasterTableView AllowFilteringByColumn="False" AllowSorting="false" AutoGenerateColumns="False"
                                            DataKeyNames=" INJ_SITE_ENC_STA_ID" DataSourceID="edsInjSiteEncStatus" CommandItemDisplay="Top"
                                            EditMode="Inplace">
                                            <CommandItemSettings AddNewRecordText="Add ICD-10 7th Character" ShowRefreshButton="false" />
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                    InsertText="Save">
                                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Top" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="ADD_ENC_STA_ID" FilterControlAltText="Filter ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE column"
                                                    HeaderText="Code" AutoPostBackOnFilter="true" SortExpression="ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE"
                                                    FilterControlWidth="63%" UniqueName="ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE" CurrentFilterFunction="StartsWith">
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbAddEncounterStatus" runat="server" DataTextField="ENC_STA_CODE"
                                                            EnableLoadOnDemand="true" Filter="StartsWith" DataValueField="ADD_ENC_STA_ID"
                                                            OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                            ChangeTextOnKeyBoardNavigation="true" TabIndex="1" AppendDataBoundItems="true"
                                                            OnClientDropDownClosed="rcbAddEncounterStatus_OnClientDropDownClosed" Height="180px"
                                                            DropDownWidth="550px" SelectedValue='<%# Bind("ADD_ENC_STA_ID") %>' EmptyMessage="Select"
                                                            Width="70px" DataSourceID="edsAddEncounterStatus" OnClientSelectedIndexChanged="rcbAddEncounterStatus_OnClientSelectedIndexChanged">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 50px; font: bold;">
                                                                            <b>Code </b>
                                                                        </td>
                                                                        <td style="width: 500px; font: bold;">
                                                                            <b>Description </b>
                                                                        </td>
                                                                        <td align="left" style="font: bold;">
                                                                            <b>Type </b>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 50px">
                                                                            <%# DataBinder.Eval(Container.DataItem, "ENC_STA_CODE")%>
                                                                        </td>
                                                                        <td style="width: 500px">
                                                                            <asp:Label ID="lblEncDesc" runat="server" SkinID="NoBold" Text='<%# DataBinder.Eval(Container.DataItem, "ENC_STA_DESC")%>'></asp:Label>
                                                                        </td>
                                                                        <td align="left">
                                                                            <asp:Label ID="lblEncType" runat="server" SkinID="NoBold" Text='<%# DataBinder.Eval(Container.DataItem, "ENC_STA_TYPE")%>'></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </ItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblEnounterCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvEncounterCode" runat="server" ControlToValidate="rcbAddEncounterStatus"
                                                            Display="Dynamic" ErrorMessage="<br/>Please select Code" ValidationGroup="ValidateInjSiteEncounter"
                                                            InitialValue="" ForeColor="Red"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblEncCode" runat="server" Text='<%#Eval("ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE")%>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" Wrap="True" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC" FilterControlAltText="Filter ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC column"
                                                    HeaderText="Description" AutoPostBackOnFilter="true" SortExpression="ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC"
                                                    FilterControlWidth="63%" UniqueName="ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC" CurrentFilterFunction="StartsWith">
                                                    <InsertItemTemplate>
                                                        <asp:Label ID="lblEEncDesc" runat="server" SkinID="NoBold"></asp:Label></InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEEncDesc" runat="server" Text='<%# Eval("ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC")%>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblEncDesc" runat="server" Text='<%# Eval("ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC")%>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="300px" Wrap="True" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE" FilterControlAltText="Filter ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE column"
                                                    HeaderText="Type" AutoPostBackOnFilter="true" SortExpression="ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE"
                                                    FilterControlWidth="63%" UniqueName="ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE" CurrentFilterFunction="StartsWith">
                                                    <InsertItemTemplate>
                                                        <asp:Label ID="lblEEncType" runat="server" SkinID="NoBold"></asp:Label></InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblEEncType" runat="server" Text='<%# Eval("ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE")%>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblEncType" runat="server" Text='<%# Eval("ADDL_ENCOUNTER_STATUSES.ENC_STA_TYPE")%>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" Wrap="True" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                    UniqueName="DeleteColumn" ConfirmTextFormatString="Are you sure you want to delete this Code - {0}?"
                                                    ConfirmTextFields="ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE">
                                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="45px" VerticalAlign="Top" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:EntityDataSource ID="edsInjSiteEncStatus" runat="server" DefaultContainerName="ADSBodyArea"
                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                        OrderBy="it.ADDL_ENCOUNTER_STATUSES.ENC_STA_CODE, it.ADDL_ENCOUNTER_STATUSES.ENC_STA_DESC"
                                        EntitySetName="INJ_SITE_ENC_STATUSES" Include="ADDL_ENCOUNTER_STATUSES" Where="it.INJ_SITE_ID=@INJ_SITE_ID">
                                        <InsertParameters>
                                            <asp:ControlParameter ControlID="hfInjsiteID" Name="INJ_SITE_ID" DbType="Int32" />
                                        </InsertParameters>
                                        <WhereParameters>
                                            <asp:ControlParameter ControlID="hfInjsiteID" Name="INJ_SITE_ID" DbType="Int32" />
                                        </WhereParameters>
                                    </asp:EntityDataSource>
                                </td>
                            </tr>
                        </table>
                        <asp:HiddenField ID="hfInjsiteID" runat="server" />
                    </ContentTemplate>
                </telerik:RadWindow>
            </Windows>
        </telerik:RadWindowManager>
        <asp:EntityDataSource ID="edsAddEncounterStatus" runat="server" DefaultContainerName="ADSBodyArea"
            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
            EntitySetName="ADDL_ENCOUNTER_STATUSES" OrderBy="it.ENC_STA_CODE, it.ENC_STA_DESC">
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
