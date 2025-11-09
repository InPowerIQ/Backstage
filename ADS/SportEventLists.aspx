<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SportEventLists.aspx.vb"
    Inherits="ADS_SportEventLists" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input
        {
            width: 18px;
            height: 12px;
        }
    </style>
</head>
<body onclick="return window_onclick()">
    <form id="frmSportEvent" runat="server">
    <telerik:RadScriptManager ID="rsmSportEvent" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpSportEvent" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbSportEvent" runat="server">
            <script type="text/javascript" language="javascript">
                var EventTypeMode = "";
                var EventSeasonMode = "";
                var EventVenueMode = "";
                var EventSurfaceMode = "";
                var EventEquipMode = "";
                var selFirstEventType = "Y";
                var selFirstEventSeason = "Y";
                var selFirstEventVenue = "Y";
                var selFirstEventSurface = "Y";
                var selFirstEventEquipment = "Y";

                function pageLoad() {

                    var rtsSportEvent = $find("<%= rtsSportEvent.ClientID %>");
                    if (rtsSportEvent != null) {
                        if (rtsSportEvent.get_selectedTab().get_value() == "EVENTTYPES") {
                            var rgSportEventTypes = $find("<%= rgSportEventTypes.ClientID %>");
                            BindEventTypesGrid();
                            BindEventTypesEmptyGrid();
                            rgSportEventTypes.get_masterTableView().hideFilterItem();
                            $telerik.findElement(rgSportEventTypes.get_element(), "lnkEvntTypClearFilter").style.display = "none";
                        }
                        if (rtsSportEvent.get_selectedTab().get_value() == "EVENTSEASONS") {
                            BindEventSeasonsGrid();
                        }
                        if (rtsSportEvent.get_selectedTab().get_value() == "EVENTVENUES") {
                            BindEventVenuesGrid();
                        }
                        if (rtsSportEvent.get_selectedTab().get_value() == "EVENTSURFACES") {
                            BindEventSurfacesGrid();
                        }
                        if (rtsSportEvent.get_selectedTab().get_value() == "EVENTEQUIPMENT") {
                            BindEventEquipGrid();
                        }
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

              function rgRadGrid_OnGridCreated(sender, args) {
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
                    var provdecidedHt = browserWinHeight - 180;

                    if (provdecidedHt < 50)
                        provdecidedHt = 50;

                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            sender.GridHeaderDiv.style.marginRight = "17px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }
  
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                function rtsSportEventLists_OnClientTabSelected(sender, args) {
                    if (sender.get_selectedTab().get_value() == "EVENTTYPES") {
                        var rgSportEventTypes = $find("<%= rgSportEventTypes.ClientID %>");
                        BindEventTypesEmptyGrid()
                        clearEventTypeFilter();
                        rgSportEventTypes.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgSportEventTypes.get_element(), "lnkEvntTypClearFilter").style.display = "none";
                        $telerik.findElement(rgSportEventTypes.get_element(), "lnkShowHideEventTypFilter").innerHTML = "Show Filter";
                    }
                    if (sender.get_selectedTab().get_value() == "EVENTSEASONS") {
                        var rgSportSeasons = $find("<%= rgSportSeasons.ClientID %>");
                        clearEventSeasonFilter();
                        BindEventSeasonsEmptyGrid();
                        rgSportSeasons.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgSportSeasons.get_element(), "lnkEvntSeasonClearFilter").style.display = "none";
                        $telerik.findElement(rgSportSeasons.get_element(), "lnkShowHideEventSeasonFilter").innerHTML = "Show Filter";
                    }
                    if (sender.get_selectedTab().get_value() == "EVENTVENUES") {
                        var rgEventVenues = $find("<%= rgEventVenues.ClientID %>");
                        clearEventVenuesFilter();
                        BindEventVenuesEmptyGrid();
                        rgEventVenues.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgEventVenues.get_element(), "lnkEvntVenueClearFilter").style.display = "none";
                        $telerik.findElement(rgEventVenues.get_element(), "lnkShowHideEventVenueFilter").innerHTML = "Show Filter";
                    }
                    if (sender.get_selectedTab().get_value() == "EVENTSURFACES") {
                        var rgEventSurface = $find("<%= rgEventSurface.ClientID %>");
                        clearEventSurfaceFilter();
                        BindEventSurfacesEmptyGrid();
                        rgEventSurface.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgEventSurface.get_element(), "lnkEvntSurfaceClearFilter").style.display = "none";
                        $telerik.findElement(rgEventSurface.get_element(), "lnkShowHideEventSurfaceFilter").innerHTML = "Show Filter";
                    }
                    if (sender.get_selectedTab().get_value() == "EVENTEQUIPMENT") {
                        var rgEventEquip = $find("<%= rgEventEquip.ClientID %>")
                        clearEventEquipFilter();
                        BindEventEquipEmptyGrid();
                        rgEventEquip.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgEventEquip.get_element(), "lnkEvntEquipClearFilter").style.display = "none";
                        $telerik.findElement(rgEventEquip.get_element(), "lnkShowHideEventEquipFilter").innerHTML = "Show Filter";
                    }
                }

                //----- Event Types Tab - Begin -----

                function BindEventTypesEmptyGrid() {
                    var rgSportEventTypes = $find("<%= rgSportEventTypes.ClientID %>").get_masterTableView();
                    rgSportEventTypes.clearSelectedItems();
                    rgSportEventTypes.set_virtualItemCount(0);
                    rgSportEventTypes.set_dataSource(new Array());
                    rgSportEventTypes.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgSportEventTypes.ClientID %>"), '');
                }

                function BindEventTypesGrid() {
                    $find("<%= ralpSportEvent.ClientID %>").show("<%= tblSportEvent.ClientID %>");
                    var rgSportEventTypes = $find("<%= rgSportEventTypes.ClientID %>");
                    rgSportEventTypes.get_masterTableView().clearSelectedItems();

                    PageMethods.GetEventTypes(rgSportEventTypes.get_masterTableView().get_currentPageIndex(), rgSportEventTypes.get_masterTableView().get_pageSize(), rgSportEventTypes.get_masterTableView().get_sortExpressions().toString(), rgSportEventTypes.get_masterTableView().get_filterExpressions().toList(), GetEventTypeSuccess, GetEventTypeFailure);
                    return false;
                }

                function GetEventTypeSuccess(retList) {
                    var masterTableView = $find("<%= rgSportEventTypes.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].RowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();

                            if (document.getElementById("<%= hfSportEventTypID.ClientID %>").value != "")
                                document.getElementById("<%= hfSportEventTypID.ClientID %>").value = ""

                            if (selFirstEventType == "Y") {
                                masterTableView.get_dataItems()[0].set_selected(true);
                            }
                        }
                        else {
                            $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEventTypesEmptyGrid();
                    }
                    selFirstEventType = "Y";
                    rgRadGrid_OnGridCreated($find("<%= rgSportEventTypes.ClientID %>"), "");
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    return false;
                }

                function GetEventTypeFailure(result) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    alert(result.get_message());
                    BindEventTypesEmptyGrid();
                    return false;
                }

                function lnkEvntTypClearFilter_OnClientClick(sender) {
                    clearEventTypeFilter();
                    return false;
                }


                function clearEventTypeFilter() {
                    var rgSportEventTypes = $find("<%= rgSportEventTypes.ClientID%>");
                    var filterRow = $telerik.$(rgSportEventTypes.get_element()).find(".rgFilterRow");
                    rgSportEventTypes.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "datalys_event_type_code").value = "";
                    $telerik.findControl(document, "rcbEntTypeDatalysFlag").set_text("All");
                    BindEventTypesGrid();
                    return false;
                }

                function rgSportEventTypes_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindEventTypesGrid();
                    }
                    if (args.get_commandName() == "Edit") {
                        EventTypeMode = "UPDATE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfSportEventTypID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sport_event_typ_id");

                        var display_seq = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("display_seq");
                        if (display_seq != null) {
                            $find("<%= rntbTypSeq.ClientID%>").set_value(display_seq);
                        }
                        else {
                            $find("<%= rntbTypSeq.ClientID%>").set_value("");
                        }

                        var datalys_reporting_flag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("datalys_reporting_flag");
                        if (datalys_reporting_flag == "Y") {
                            document.getElementById("<%= cbTypDatalysRpt.ClientID%>").checked = true;
                        }
                        else {
                            document.getElementById("<%= cbTypDatalysRpt.ClientID%>").checked = false;
                        }

                        var description = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description");
                        if (description != null) {
                            $find("<%= rtbTypEvent.ClientID%>").set_value(description);
                        }
                        else {
                            $find("<%= rtbTypEvent.ClientID%>").set_value("");
                        }

                        var datalys_event_type_code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("datalys_event_type_code");
                        if (datalys_event_type_code != null) {
                            $find("<%= rtbTypDatalysCode.ClientID%>").set_value(datalys_event_type_code);
                        }
                        else {
                            $find("<%= rtbTypDatalysCode.ClientID%>").set_value("");
                        }

                        $find("<%= rwEventTypes.ClientID%>").set_title("Edit Event Type: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description"));
                        $find("<%= rwEventTypes.ClientID%>").show();
                        var rgSportEventTypes = $find("<%= rgSportEventTypes.ClientID %>");

                    }
                    if (args.get_commandName() == "Delete") {
                        EventTypeMode = "DELETE";
                        if (confirm("Are you sure you want to delete the Event Type - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description") + "?")) {
                            PageMethods.ManageEventTypes(EventTypeMode, sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sport_event_typ_id"), "", "", "", "", ManageEventTypesSuccess, ManageEventTypesFailure);
                        }
                    }

                }

                function rgSportEventTypes_OnRowDataBound(sender, args) {
                    var cbReportingFlag = args.get_item().findElement("cbReportingFlag");

                    if (cbReportingFlag != null) {
                        if (args.get_dataItem()["datalys_reporting_flag"] == "N")
                            cbReportingFlag.checked = false;
                        else
                            cbReportingFlag.checked = true;
                    }
                    if (args.get_dataItem()["sport_event_typ_id"] == document.getElementById("<%= hfSportEventTypID.ClientID %>").value && selFirstEventType == "Y") {
                        selFirstEventType = "N";
                        var masterTableView = sender.get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.selectItem(args.get_item().get_element());
                    }
                }

                function lnkShowHideEventTypFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgSportEventTypes.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgSportEventTypes.ClientID%>").get_element(), "lnkEvntTypClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgSportEventTypes.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgSportEventTypes.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgSportEventTypes.ClientID%>").get_element(), "lnkEvntTypClearFilter").style.display = "none";
                        clearEventTypeFilter();
                    }
                    return false;
                }


                function imgEventTypRefresh_OnClientClick(sender, args) {
                    BindEventTypesGrid();
                    return false;
                }

                function AddEventTypesRecord_OnClientClick(sender) {
                    $find("<%= rntbTypSeq.ClientID %>").set_value("0");
                    document.getElementById("<%= cbTypDatalysRpt.ClientID %>").checked = false;
                    $find("<%= rwEventTypes.ClientID %>").set_title("Add Event Type");
                    $find("<%= rwEventTypes.ClientID %>").show();
                    $find("<%= rntbTypSeq.ClientID%>").focus();
                    EventTypeMode = "INSERT";
                    return false;
                }

                function rwEventTypes_OnClientClose(sender, args) {
                    $find("<%= rntbTypSeq.ClientID %>").set_value("");
                    $find("<%= rtbTypEvent.ClientID %>").set_value("");
                    document.getElementById("<%= cbTypDatalysRpt.ClientID %>").checked = false;
                    $find("<%= rtbTypDatalysCode.ClientID %>").set_value("");
                    $find("<%= rwEventTypes.ClientID %>").close();
                }

                function rbEventTypeSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgEventTypes")) {
                        args.set_cancel(true);
                    }
                    else {

                        if (EventTypeMode == "INSERT") {
                            document.getElementById("<%= hfSportEventTypID.ClientID %>").value = "";
                        }

                        if (document.getElementById("<%= cbTypDatalysRpt.ClientID %>").checked == true) {
                            if ($find("<%= rtbTypDatalysCode.ClientID %>").get_value() == "") {
                                alert("Please enter Datalys Code");
                                return false;
                            }
                        }
                        selFirstEventType = "Y";
                        $find("<%= ralpSportEvent.ClientID %>").show("<%= tblSportEvent.ClientID %>");
                        var Disp_Seq_Type = $find("<%= rntbTypSeq.ClientID %>").get_value();
                        var DescType = $find("<%= rtbTypEvent.ClientID %>").get_value();
                        var Datalys_Rept_Flag_Type = document.getElementById("<%= cbTypDatalysRpt.ClientID %>").checked == true ? "Y" : "N";
                        var Datalys_Type_Code = $find("<%= rtbTypDatalysCode.ClientID %>").get_value();
                        PageMethods.ManageEventTypes(EventTypeMode, document.getElementById("<%= hfSportEventTypID.ClientID %>").value, Disp_Seq_Type, DescType, Datalys_Rept_Flag_Type, Datalys_Type_Code, ManageEventTypesSuccess, ManageEventTypesFailure);
                    }
                }

                function ManageEventTypesSuccess(retval) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%=  hfSportEventTypID.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rwEventTypes.ClientID %>").close();
                            BindEventTypesGrid();
                        }
                        else {
                            alert(retval.split("|")[1]);
                        }
                        return false;
                    }

                }

                function ManageEventTypesFailure(result) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    alert(result.get_message());
                    return false;
                }
                //----- Event Types Tab - End -----  

                //----- Event Seasons Tab - Begin -----

                function BindEventSeasonsEmptyGrid() {
                    var rgSportSeasons = $find("<%= rgSportSeasons.ClientID %>").get_masterTableView();
                    rgSportSeasons.clearSelectedItems();
                    rgSportSeasons.set_virtualItemCount(0);
                    rgSportSeasons.set_dataSource(new Array());
                    rgSportSeasons.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgSportSeasons.ClientID %>"), '');
                }

                function BindEventSeasonsGrid() {
                    $find("<%= ralpSportEvent.ClientID %>").show("<%= tblSportEvent.ClientID %>");
                    var rgSportSeasons = $find("<%= rgSportSeasons.ClientID %>");
                    rgSportSeasons.get_masterTableView().clearSelectedItems();

                    PageMethods.GetEventSeasons(rgSportSeasons.get_masterTableView().get_currentPageIndex(), rgSportSeasons.get_masterTableView().get_pageSize(), rgSportSeasons.get_masterTableView().get_sortExpressions().toString(), rgSportSeasons.get_masterTableView().get_filterExpressions().toList(), GetEventSeasonsSuccess, GetEventSeasonsFailure);
                    return false;
                }

                function GetEventSeasonsSuccess(retList) {
                    var masterTableView = $find("<%= rgSportSeasons.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].RowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            rgRadGrid_OnGridCreated($find("<%= rgSportSeasons.ClientID %>"), "");
                            if (document.getElementById("<%= hfEventSeasonID.ClientID %>").value != "")
                                document.getElementById("<%= hfEventSeasonID.ClientID %>").value = ""

                            if (selFirstEventSeason == "Y") {
                                masterTableView.get_dataItems()[0].set_selected(true);
                            }
                        }
                        else {
                            $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEventSeasonsEmptyGrid();
                    }
                    selFirstEventSeason = "Y";
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    return false;
                }

                function GetEventSeasonsFailure(result) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    alert(result.get_message());
                    BindEventSeasonsEmptyGrid();
                    return false;
                }


                function clearEventSeasonFilter() {
                    var rgSportSeasons = $find("<%= rgSportSeasons.ClientID%>");
                    var filterRow = $telerik.$(rgSportSeasons.get_element()).find(".rgFilterRow");
                    rgSportSeasons.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "datalys_season_code").value = "";
                    $telerik.findControl(document, "rcbEntSeasonDatalysFlag").set_text("All");
                    BindEventSeasonsGrid();
                    return false;
                }

                function rgSportSeasons_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindEventSeasonsGrid();
                    }
                    if (args.get_commandName() == "Edit") {
                        EventSeasonMode = "UPDATE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfEventSeasonID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sport_event_season_id");

                        var display_seq = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("display_seq");
                        if (display_seq != null) {
                            $find("<%= rntbEveSeasSeq.ClientID%>").set_value(display_seq);
                        }
                        else {
                            $find("<%= rntbEveSeasSeq.ClientID%>").set_value("");
                        }

                        var datalys_reporting_flag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("datalys_reporting_flag");
                        if (datalys_reporting_flag == "Y") {
                            document.getElementById("<%= cbEveSeasDatalysRpt.ClientID%>").checked = true;
                        }
                        else {
                            document.getElementById("<%= cbEveSeasDatalysRpt.ClientID%>").checked = false;
                        }

                        var description = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description");
                        if (description != null) {
                            $find("<%= rtbEveSeason.ClientID%>").set_value(description);
                        }
                        else {
                            $find("<%= rtbEveSeason.ClientID%>").set_value("");
                        }

                        var datalys_season_code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("datalys_season_code");
                        if (datalys_season_code != null) {
                            $find("<%= rtbSeasDatalysCode.ClientID%>").set_value(datalys_season_code);
                        }
                        else {
                            $find("<%= rtbSeasDatalysCode.ClientID%>").set_value("");
                        }

                        $find("<%= rwEventSeasons.ClientID%>").set_title("Edit Event Season: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description"));
                        $find("<%= rwEventSeasons.ClientID%>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        EventSeasonMode = "DELETE";
                        if (confirm("Are you sure you want to delete the Event Season - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description") + "?")) {
                            PageMethods.ManageEventSeasons(EventSeasonMode, sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sport_event_season_id"), "", "", "", "", ManageEventSeasonsSuccess, ManageEventSeasonsFailure);
                        }
                    }

                }


                function rgSportSeasons_OnRowDataBound(sender, args) {
                    var cbSeasonReportingFlag = args.get_item().findElement("cbSeasonReportingFlag");

                    if (cbSeasonReportingFlag != null) {
                        if (args.get_dataItem()["datalys_reporting_flag"] == "N")
                            cbSeasonReportingFlag.checked = false;
                        else
                            cbSeasonReportingFlag.checked = true;
                    }
                    if (args.get_dataItem()["sport_event_season_id"] == document.getElementById("<%= hfEventSeasonID.ClientID %>").value && selFirstEventSeason == "Y") {
                        selFirstEventSeason = "N";
                        var masterTableView = sender.get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.selectItem(args.get_item().get_element());
                    }
                }

                function lnkShowHideEventSeasonFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgSportSeasons.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgSportSeasons.ClientID%>").get_element(), "lnkEvntSeasonClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgSportSeasons.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgSportSeasons.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgSportSeasons.ClientID%>").get_element(), "lnkEvntSeasonClearFilter").style.display = "none";
                        clearEventSeasonFilter();
                    }
                    return false;
                }

                function lnkEvntSeasonClearFilter_OnClientClick(sender) {
                    clearEventSeasonFilter();
                    return false;
                }

                function imgEventSeasonRefresh_OnClientClick(sender, args) {
                    BindEventSeasonsGrid();
                    return false;
                }

                function AddEventSeasonRecord_OnClientClick(sender) {
                    $find("<%= rntbEveSeasSeq.ClientID %>").set_value("0");
                    document.getElementById("<%= cbEveSeasDatalysRpt.ClientID %>").checked = false;
                    $find("<%= rwEventSeasons.ClientID %>").set_title("Add Event Season");
                    $find("<%= rwEventSeasons.ClientID %>").show();
                    $find("<%= rntbEveSeasSeq.ClientID%>").focus();
                    EventSeasonMode = "INSERT";
                    return false;
                }

                function rwEventSeasons_OnClientClose(sender, args) {
                    $find("<%= rntbEveSeasSeq.ClientID %>").set_value("");
                    $find("<%= rtbEveSeason.ClientID %>").set_value("");
                    document.getElementById("<%= cbEveSeasDatalysRpt.ClientID %>").checked = false;
                    $find("<%= rtbSeasDatalysCode.ClientID %>").set_value("");
                    $find("<%= rwEventSeasons.ClientID %>").close();
                }

                function rbSeasonSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgEventSeasons")) {
                        args.set_cancel(true);
                    }
                    else {

                        if (EventSeasonMode == "INSERT") {
                            document.getElementById("<%= hfEventSeasonID.ClientID %>").value = "";
                        }

                        if (document.getElementById("<%= cbEveSeasDatalysRpt.ClientID %>").checked == true) {
                            if ($find("<%= rtbSeasDatalysCode.ClientID %>").get_value() == "") {
                                alert("Please enter Datalys Code");
                                return false;
                            }
                        }
                        selFirstEventSeason = "Y";
                        $find("<%= ralpSportEvent.ClientID %>").show("<%= tblSportEvent.ClientID %>");
                        var Disp_Seq_Season = $find("<%= rntbEveSeasSeq.ClientID %>").get_value();
                        var DescSeason = $find("<%= rtbEveSeason.ClientID %>").get_value();
                        var Datalys_Rept_Flag_Season = document.getElementById("<%= cbEveSeasDatalysRpt.ClientID %>").checked == true ? "Y" : "N";
                        var Datalys_Season_Code = $find("<%= rtbSeasDatalysCode.ClientID %>").get_value();
                        PageMethods.ManageEventSeasons(EventSeasonMode, document.getElementById("<%= hfEventSeasonID.ClientID %>").value, Disp_Seq_Season, DescSeason, Datalys_Rept_Flag_Season, Datalys_Season_Code, ManageEventSeasonsSuccess, ManageEventSeasonsFailure);
                    }
                }
                function ManageEventSeasonsSuccess(retval) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%=  hfEventSeasonID.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rwEventSeasons.ClientID %>").close();
                            BindEventSeasonsGrid();
                        }
                        else {

                            alert(retval.split("|")[1]);
                        }
                        return false;
                    }

                }

                function ManageEventSeasonsFailure(result) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                //----- Event Seasons Tab - End -----

                //----- Event Venues Tab - Begin -----

                function BindEventVenuesEmptyGrid() {
                    var rgEventVenues = $find("<%= rgEventVenues.ClientID %>").get_masterTableView();
                    rgEventVenues.clearSelectedItems();
                    rgEventVenues.set_virtualItemCount(0);
                    rgEventVenues.set_dataSource(new Array());
                    rgEventVenues.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgEventVenues.ClientID %>"), '');
                }

                function BindEventVenuesGrid() {
                    $find("<%= ralpSportEvent.ClientID %>").show("<%= tblSportEvent.ClientID %>");
                    var rgEventVenues = $find("<%= rgEventVenues.ClientID %>");
                    rgEventVenues.get_masterTableView().clearSelectedItems();

                    PageMethods.GetEventVenues(rgEventVenues.get_masterTableView().get_currentPageIndex(), rgEventVenues.get_masterTableView().get_pageSize(), rgEventVenues.get_masterTableView().get_sortExpressions().toString(), rgEventVenues.get_masterTableView().get_filterExpressions().toList(), GetEventVenuesSuccess, GetEventVenuesFailure);
                    return false;
                }

                function GetEventVenuesSuccess(retList) {
                    var masterTableView = $find("<%= rgEventVenues.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].RowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();

                            if (document.getElementById("<%= hfEventVenueID.ClientID %>").value != "")
                                document.getElementById("<%= hfEventVenueID.ClientID %>").value = ""

                            if (selFirstEventVenue == "Y") {
                                masterTableView.get_dataItems()[0].set_selected(true);
                            }
                        }
                        else {
                            $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEventVenuesEmptyGrid();
                    }
                    selFirstEventVenue = "Y";
                    rgRadGrid_OnGridCreated($find("<%= rgEventVenues.ClientID %>"), "");
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    return false;
                }

                function GetEventVenuesFailure(result) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    alert(result.get_message());
                    BindEventVenuesEmptyGrid();
                    return false;
                }

                function clearEventVenuesFilter() {
                    var rgEventVenues = $find("<%= rgEventVenues.ClientID%>");
                    var filterRow = $telerik.$(rgEventVenues.get_element()).find(".rgFilterRow");
                    rgEventVenues.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findElement(filterRow[0], "description").value = "";
                    BindEventVenuesGrid();
                    return false;
                }

                function rgEventVenues_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindEventVenuesGrid();
                    }
                    if (args.get_commandName() == "Edit") {
                        EventVenueMode = "UPDATE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfEventVenueID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sport_event_ven_id");

                        var display_seq = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("display_seq");
                        if (display_seq != null) {
                            $find("<%= rntbVenSeq.ClientID%>").set_value(display_seq);
                        }
                        else {
                            $find("<%= rntbVenSeq.ClientID%>").set_value("");
                        }

                        var description = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description");
                        if (description != null) {
                            $find("<%= rtbEventVenue.ClientID%>").set_value(description);
                        }
                        else {
                            $find("<%= rtbEventVenue.ClientID%>").set_value("");
                        }

                        $find("<%= rwEventVenues.ClientID%>").set_title("Edit Event Venue: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description"));
                        $find("<%= rwEventVenues.ClientID%>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        EventVenueMode = "DELETE";
                        if (confirm("Are you sure you want to delete the Event Venue - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description") + "?")) {
                            PageMethods.ManageEventVenues(EventVenueMode, sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sport_event_ven_id"), "", "", ManageEventVenuesSuccess, ManageEventVenuesFailure);
                        }
                    }

                }

                function rgEventVenues_OnRowDataBound(sender, args) {
                    if (args.get_dataItem()["sport_event_ven_id"] == document.getElementById("<%= hfEventVenueID.ClientID %>").value && selFirstEventVenue == "Y") {
                        selFirstEventVenue = "N";
                        var masterTableView = sender.get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.selectItem(args.get_item().get_element());
                    }
                }

                function lnkShowHideEventVenueFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgEventVenues.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgEventVenues.ClientID%>").get_element(), "lnkEvntVenueClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgEventVenues.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgEventVenues.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgEventVenues.ClientID%>").get_element(), "lnkEvntVenueClearFilter").style.display = "none";
                        clearEventVenuesFilter();
                    }
                    return false;
                }

                function lnkEvntVenueClearFilter_OnClientClick(sender) {
                    clearEventVenuesFilter();
                    return false;
                }

                function imgEventVenueRefresh_OnClientClick(sender, args) {
                    BindEventVenuesGrid();
                    return false;
                }

                function AddEventVenueRecord_OnClientClick(sender) {
                    $find("<%= rntbVenSeq.ClientID %>").set_value("0");
                    $find("<%= rwEventVenues.ClientID %>").set_title("Add Event Venue");
                    $find("<%= rwEventVenues.ClientID %>").show();
                    $find("<%= rntbVenSeq.ClientID%>").focus();
                    EventVenueMode = "INSERT";
                    return false;
                }

                function rbVenueSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgEventVenues")) {
                        args.set_cancel(true);
                    }
                    else {
                        if (EventVenueMode == "INSERT") {
                            document.getElementById("<%= hfEventVenueID.ClientID %>").value = "";
                        }
                        selFirstEventVenue == "Y"
                        $find("<%= ralpSportEvent.ClientID %>").show("<%= tblSportEvent.ClientID %>");
                        var Disp_Seq_Venue = $find("<%= rntbVenSeq.ClientID %>").get_value();
                        var DescVenue = $find("<%= rtbEventVenue.ClientID %>").get_value();
                        PageMethods.ManageEventVenues(EventVenueMode, document.getElementById("<%= hfEventVenueID.ClientID %>").value, Disp_Seq_Venue, DescVenue, ManageEventVenuesSuccess, ManageEventVenuesFailure);
                    }

                }

                function ManageEventVenuesSuccess(retval) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfEventVenueID.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rwEventVenues.ClientID %>").close();
                            BindEventVenuesGrid();
                        }
                        else {
                            alert(retval.split("|")[1]);
                        }
                        return false;
                    }

                }

                function ManageEventVenuesFailure(result) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function rwEventVenues_OnClientClose(sender, args) {
                    $find("<%= rntbVenSeq.ClientID %>").set_value("");
                    $find("<%= rtbEventVenue.ClientID %>").set_value("");
                    $find("<%= rwEventVenues.ClientID %>").close();
                }

                //----- Event Venues Tab - End -----

                //----- Event Surfaces Tab - Begin -----

                function BindEventSurfacesEmptyGrid() {
                    var rgEventSurface = $find("<%= rgEventSurface.ClientID %>").get_masterTableView();
                    rgEventSurface.clearSelectedItems();
                    rgEventSurface.set_virtualItemCount(0);
                    rgEventSurface.set_dataSource(new Array());
                    rgEventSurface.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgEventSurface.ClientID %>"), '');
                }

                function BindEventSurfacesGrid() {
                    $find("<%= ralpSportEvent.ClientID %>").show("<%= tblSportEvent.ClientID %>");
                    var rgEventSurface = $find("<%= rgEventSurface.ClientID %>");
                    rgEventSurface.get_masterTableView().clearSelectedItems();

                    PageMethods.GetEventSurfaces(rgEventSurface.get_masterTableView().get_currentPageIndex(), rgEventSurface.get_masterTableView().get_pageSize(), rgEventSurface.get_masterTableView().get_sortExpressions().toString(), rgEventSurface.get_masterTableView().get_filterExpressions().toList(), GetEventSurfacesSuccess, GetEventSurfacesFailure);
                    return false;
                }

                function GetEventSurfacesSuccess(retList) {
                    var masterTableView = $find("<%= rgEventSurface.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].RowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();

                            if (document.getElementById("<%= hfEventSurfaceID.ClientID %>").value != "")
                                document.getElementById("<%= hfEventSurfaceID.ClientID %>").value = ""

                            if (selFirstEventSurface == "Y") {
                                masterTableView.get_dataItems()[0].set_selected(true);
                            }
                        }
                        else {
                            $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEventSurfacesEmptyGrid();
                    }
                    selFirstEventSurface = "Y";
                    rgRadGrid_OnGridCreated($find("<%= rgEventSurface.ClientID %>"), "");
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    return false;
                }

                function GetEventSurfacesFailure(result) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    alert(result.get_message());
                    BindEventSurfacesEmptyGrid();
                    return false;
                }

                function clearEventSurfaceFilter() {
                    var rgEventSurface = $find("<%= rgEventSurface.ClientID%>");
                    var filterRow = $telerik.$(rgEventSurface.get_element()).find(".rgFilterRow");
                    rgEventSurface.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findElement(filterRow[0], "description").value = "";
                    $telerik.findElement(filterRow[0], "datalys_surface_code").value = "";
                    $telerik.findControl(document, "rcbEventSurfaceDatalysFlag").set_text("All");
                    BindEventSurfacesGrid();
                    return false;
                }

                function rgEventSurface_OnRowDataBound(sender, args) {
                    var cbSurfaceReportingFlag = args.get_item().findElement("cbSurfaceReportingFlag");

                    if (cbSurfaceReportingFlag != null) {
                        if (args.get_dataItem()["datalys_reporting_flag"] == "N")
                            cbSurfaceReportingFlag.checked = false;
                        else
                            cbSurfaceReportingFlag.checked = true;
                    }
                    if (args.get_dataItem()["sport_event_sur_id"] == document.getElementById("<%= hfEventSurfaceID.ClientID %>").value && selFirstEventSurface == "Y") {
                        selFirstEventSurface = "N";
                        var masterTableView = sender.get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.selectItem(args.get_item().get_element());
                    }
                }

                function rgEventSurface_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindEventSurfacesGrid();
                    }
                    if (args.get_commandName() == "Edit") {
                        EventSurfaceMode = "UPDATE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfEventSurfaceID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sport_event_sur_id");

                        var display_seq = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("display_seq");
                        if (display_seq != null) {
                            $find("<%= rntbSurSeq.ClientID%>").set_value(display_seq);
                        }
                        else {
                            $find("<%= rntbSurSeq.ClientID%>").set_value("");
                        }

                        var description = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description");
                        if (description != null) {
                            $find("<%= rtbSurface.ClientID%>").set_value(description);
                        }
                        else {
                            $find("<%= rtbSurface.ClientID%>").set_value("");
                        }

                        var datalys_reporting_flag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("datalys_reporting_flag");
                        if (datalys_reporting_flag == "Y") {
                            document.getElementById("<%= cbSurDataRpt.ClientID%>").checked = true;
                        }
                        else {
                            document.getElementById("<%= cbSurDataRpt.ClientID%>").checked = false;
                        }

                        var datalys_surface_code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("datalys_surface_code");
                        if (datalys_surface_code != null) {
                            $find("<%= rtbSurDataCode.ClientID%>").set_value(datalys_surface_code);
                        }
                        else {
                            $find("<%=rtbSurDataCode.ClientID%>").set_value("");
                        }
                        $find("<%= rwEventSurface.ClientID%>").set_title("Edit Event Surface: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description"));
                        $find("<%= rwEventSurface.ClientID%>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        EventSurfaceMode = "DELETE";
                        if (confirm("Are you sure you want to delete the Event Surface - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description") + "?")) {
                            PageMethods.ManageEventSurfaces(EventSurfaceMode, sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sport_event_sur_id"), "", "", "", "", ManageEventSurfacesSuccess, ManageEventSurfacesFailure);
                        }
                    }

                }


                function lnkShowHideEventSurfaceFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgEventSurface.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgEventSurface.ClientID%>").get_element(), "lnkEvntSurfaceClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgEventSurface.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgEventSurface.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgEventSurface.ClientID%>").get_element(), "lnkEvntSurfaceClearFilter").style.display = "none";
                        clearEventSurfaceFilter();
                    }
                    return false;
                }

                function lnkEvntSurfaceClearFilter_OnClientClick(sender) {
                    clearEventSurfaceFilter();
                    return false;
                }

                function imgEventSurfaceRefresh_OnClientClick(sender, args) {
                    BindEventSurfacesGrid();
                    return false;
                }

                function AddEventSurfaceRecord_OnClientClick(sender) {
                    $find("<%= rntbSurSeq.ClientID %>").set_value("0");
                    document.getElementById("<%= cbSurDataRpt.ClientID %>").checked = false;
                    $find("<%= rwEventSurface.ClientID%>").set_title("Add Event Surface");
                    $find("<%= rwEventSurface.ClientID%>").show();
                    $find("<%= rntbSurSeq.ClientID%>").focus();
                    EventSurfaceMode = "INSERT";
                    return false;
                }

                function rwEventSurface_OnClientClose(sender, args) {
                    $find("<%= rntbSurSeq.ClientID %>").set_value("");
                    $find("<%= rtbSurface.ClientID %>").set_value("");
                    document.getElementById("<%= cbSurDataRpt.ClientID %>").checked = false;
                    $find("<%= rtbSurDataCode.ClientID %>").set_value("");
                    $find("<%= rwEventSurface.ClientID %>").close();
                }

                function rbSurfaceSave_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgEventSurface")) {
                        args.set_cancel(true);
                    }
                    else {
                        if (EventSurfaceMode == "INSERT") {
                            document.getElementById("<%= hfEventSurfaceID.ClientID %>").value = "";
                        }

                        if (document.getElementById("<%= cbSurDataRpt.ClientID %>").checked == true) {
                            if ($find("<%= rtbSurDataCode.ClientID %>").get_value() == "") {
                                alert("Please enter Datalys Code");
                                return false;
                            }
                        }
                        selFirstEventSurface == "Y"
                        $find("<%= ralpSportEvent.ClientID %>").show("<%= tblSportEvent.ClientID %>");
                        var Disp_Seq_Surf = $find("<%= rntbSurSeq.ClientID %>").get_value();
                        var DescSurf = $find("<%= rtbSurface.ClientID %>").get_value();
                        var Datalys_Rept_Flag_surf = document.getElementById("<%= cbSurDataRpt.ClientID %>").checked == true ? "Y" : "N";
                        var Datalys_surf_Code = $find("<%= rtbSurDataCode.ClientID %>").get_value();
                        PageMethods.ManageEventSurfaces(EventSurfaceMode, document.getElementById("<%= hfEventSurfaceID.ClientID %>").value, Disp_Seq_Surf, DescSurf, Datalys_Rept_Flag_surf, Datalys_surf_Code, ManageEventSurfacesSuccess, ManageEventSurfacesFailure);
                    }
                }

                function ManageEventSurfacesSuccess(retval) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%=  hfEventSurfaceID.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rwEventSurface.ClientID %>").close();
                            BindEventSurfacesGrid();
                        }
                        else {
                            alert(retval.split("|")[1]);
                        }
                        return false;
                    }

                }

                function ManageEventSurfacesFailure(result) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    alert(result.get_message());
                    return false;
                }
                //----- Event Surfaces Tab - End -----

                //----- Event Equipment Tab - Begin -----

                function BindEventEquipEmptyGrid() {
                    var rgEventEquip = $find("<%= rgEventEquip.ClientID %>").get_masterTableView();
                    rgEventEquip.clearSelectedItems();
                    rgEventEquip.set_virtualItemCount(0);
                    rgEventEquip.set_dataSource(new Array());
                    rgEventEquip.dataBind();
                    rgRadGrid_OnGridCreated($find("<%= rgEventEquip.ClientID %>"), '');
                }

                function BindEventEquipGrid() {
                    $find("<%= ralpSportEvent.ClientID %>").show("<%= tblSportEvent.ClientID %>");
                    var rgEventEquip = $find("<%= rgEventEquip.ClientID %>");
                    rgEventEquip.get_masterTableView().clearSelectedItems();

                    PageMethods.GetEventEquipment(rgEventEquip.get_masterTableView().get_currentPageIndex(), rgEventEquip.get_masterTableView().get_pageSize(), rgEventEquip.get_masterTableView().get_sortExpressions().toString(), rgEventEquip.get_masterTableView().get_filterExpressions().toList(), GetEventEquipSuccess, GetEventEquipFailure);
                    return false;
                }

                function GetEventEquipSuccess(retList) {
                    var masterTableView = $find("<%= rgEventEquip.ClientID %>").get_masterTableView();

                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].RowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();

                            if (document.getElementById("<%= hfEventEquipID.ClientID %>").value != "")
                                document.getElementById("<%= hfEventEquipID.ClientID %>").value = ""

                            if (selFirstEventEquipment == "Y") {
                                masterTableView.get_dataItems()[0].set_selected(true);
                            }
                        }
                        else {
                            $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEventEquipEmptyGrid();
                    }
                    selFirstEventEquipment = "Y";
                    rgRadGrid_OnGridCreated($find("<%= rgEventEquip.ClientID %>"), "");
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    return false;
                }

                function GetEventEquipFailure(result) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblSportEvent.ClientID %>");
                    alert(result.get_message());
                    BindEventEquipEmptyGrid();
                    return false;
                }

                function clearEventEquipFilter() {
                    var rgEventEquip = $find("<%= rgEventEquip.ClientID%>");
                    var filterRow = $telerik.$(rgEventEquip.get_element()).find(".rgFilterRow");
                    rgEventEquip.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findElement(filterRow[0], "description").value = "";
                    BindEventEquipGrid();
                    return false;
                }

                function rgEventEquip_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindEventEquipGrid();
                    }
                    if (args.get_commandName() == "Edit") {
                        EventEquipMode = "UPDATE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfEventEquipID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sport_event_equip_id");

                        var display_seq = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("display_seq");
                        if (display_seq != null) {
                            $find("<%= rntbEquipSeq.ClientID%>").set_value(display_seq);
                        }
                        else {
                            $find("<%= rntbEquipSeq.ClientID%>").set_value("");
                        }

                        var description = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description");
                        if (description != null) {
                            $find("<%= rtbEquipment.ClientID%>").set_value(description);
                        }
                        else {
                            $find("<%= rtbEquipment.ClientID%>").set_value("");
                        }

                        $find("<%= rwEventEquipment.ClientID%>").set_title("Edit Event Equipment: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description"));
                        $find("<%= rwEventEquipment.ClientID%>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        EventEquipMode = "DELETE";
                        if (confirm("Are you sure you want to delete the Event Equipment - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description") + "?")) {
                            PageMethods.ManageEventEquip(EventEquipMode, sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sport_event_equip_id"), "", "", ManageEventEquipSuccess, ManageEventEquipFailure);
                        }
                    }

                }

                function lnkShowHideEventEquipFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgEventEquip.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgEventEquip.ClientID%>").get_element(), "lnkEvntEquipClearFilter").style.display = "";
                        rgRadGrid_OnGridCreated($find("<%= rgEventEquip.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgEventEquip.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgEventEquip.ClientID%>").get_element(), "lnkEvntEquipClearFilter").style.display = "none";
                        clearEventEquipFilter();
                    }
                    return false;
                }

                function rgEventEquip_OnRowDataBound(sender, args) {
                    if (args.get_dataItem()["sport_event_equip_id"] == document.getElementById("<%= hfEventEquipID.ClientID %>").value && selFirstEventEquipment == "Y") {
                        selFirstEventEquipment = "N";
                        var masterTableView = sender.get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.selectItem(args.get_item().get_element());
                    }
                }

                function lnkEvntEquipClearFilter_OnClientClick(sender) {
                    clearEventEquipFilter();
                    return false;
                }

                function imgEventEquipRefresh_OnClientClick(sender, args) {
                    BindEventEquipGrid();
                    return false;
                }
                function AddEventEquipRecord_OnClientClick(sender) {
                    $find("<%= rntbEquipSeq.ClientID %>").set_value("0");
                    $find("<%= rwEventEquipment.ClientID %>").set_title("Add Event Equipment");
                    $find("<%= rwEventEquipment.ClientID %>").show();
                    $find("<%= rntbEquipSeq.ClientID%>").focus();
                    EventEquipMode = "INSERT";
                    return false;
                }

                function rbsaveEquipment_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgEventEquip")) {
                        args.set_cancel(true);
                    }
                    else {
                        if (EventEquipMode == "INSERT") {
                            document.getElementById("<%= hfEventEquipID.ClientID %>").value = "";
                        }

                        selFirstEventEquipment = "Y";
                        $find("<%= ralpSportEvent.ClientID %>").show("<%= tblEventEquip.ClientID %>");
                        var Disp_Seq_Equip = $find("<%= rntbEquipSeq.ClientID %>").get_value();
                        var DescEquip = $find("<%= rtbEquipment.ClientID %>").get_value();
                        PageMethods.ManageEventEquip(EventEquipMode, document.getElementById("<%= hfEventEquipID.ClientID %>").value, Disp_Seq_Equip, DescEquip, ManageEventEquipSuccess, ManageEventEquipFailure);
                    }

                }

                function ManageEventEquipSuccess(retval) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblEventEquip.ClientID %>");
                    {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfEventEquipID.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rwEventEquipment.ClientID %>").close();
                            BindEventEquipGrid();
                        }
                        else {
                            alert(retval.split("|")[1]);
                        }
                        return false;
                    }

                }



                function ManageEventEquipFailure(result) {
                    $find("<%= ralpSportEvent.ClientID %>").hide("<%= tblEventEquip.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function rwEventEquipment_OnClientClose(sender, args) {
                    $find("<%= rntbEquipSeq.ClientID %>").set_value("");
                    $find("<%= rtbEquipment.ClientID %>").set_value("");
                    $find("<%= rwEventEquipment.ClientID %>").close();
                }


                //----- Event Equipment Tab - End -----

            </script>
        </telerik:RadScriptBlock>
        <table id="tblSportEvent" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsSportEvent" runat="server" MultiPageID="rmpSportEvent"
                        AutoPostBack="false" SelectedIndex="0" Width="100%" ResolvedRenderMode="Classic"
                        OnClientTabSelected="rtsSportEventLists_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="Event Types" runat="server" Value="EVENTTYPES" PageViewID="rpvEventTypes"
                                ToolTip="Add Event Type">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Event Seasons" runat="server" Value="EVENTSEASONS" PageViewID="rpvEventSeasons"
                                ToolTip="Add Event Season">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Event Venues" runat="server" Value="EVENTVENUES" PageViewID="rpvEventVenues"
                                ToolTip="Add Event Venue">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Event Surfaces" runat="server" Value="EVENTSURFACES" PageViewID="rpvEventSurfaces"
                                ToolTip="Add Event Surface">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Event Equipment" runat="server" Value="EVENTEQUIPMENT" PageViewID="rpvEventEquip"
                                ToolTip="Add Event Equipment">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpSportEvent" runat="server" SelectedIndex="0" Width="100%">
                        <telerik:RadPageView ID="rpvEventTypes" runat="server" Selected="true">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgSportEventTypes" runat="server" AutoGenerateColumns="false"
                                            AllowFilteringByColumn="true" AllowSorting="true" AllowPaging="true" Width="700px"
                                            PageSize="50">
                                            <PagerStyle AlwaysVisible="true" />
                                            <PagerStyle PageSizeControlType="None" />
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnRowDataBound="rgSportEventTypes_OnRowDataBound"
                                                    OnCommand="rgSportEventTypes_OnCommand" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="ValidateEventTypes" />
                                            <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="sport_event_typ_id, display_seq, description, datalys_event_type_code, datalys_reporting_flag"
                                                DataKeyNames="sport_event_typ_id" AllowMultiColumnSorting="true" CommandItemDisplay="Top" TableLayout="Fixed">
                                                <CommandItemSettings AddNewRecordText="Add Event Type" />
                                                <NoRecordsTemplate>
                                                    <center style="text-align: center">
                                                        No Records to Display
                                                    </center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tbldocs" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Event Type"
                                                                    ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddEventTypesRecord_OnClientClick(this);" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddEventTypes" runat="server" Text="Add Event Type" CommandName="InitInsert"
                                                                    SkinID="NoBold" OnClientClick="return AddEventTypesRecord_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkEvntTypClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkEvntTypClearFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkShowHideEventTypFilter" runat="server" Text="Show Filter"
                                                                    OnClientClick="return lnkShowHideEventTypFilter_OnClientClick(this)" CommandName="ShowFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgEventTypRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgEventTypRefresh_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommand">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridBoundColumn DataField="display_seq" DataType="System.Int16" FilterControlAltText="Filter display_seq column"
                                                        HeaderText="Seq" SortExpression="display_seq" FilterControlWidth="60%" UniqueName="display_seq"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowFiltering="false">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="right" Width="50px" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="50px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="description" DataType="System.String" FilterControlAltText="Filter description column"
                                                        HeaderText="Event Type" SortExpression="description" FilterControlWidth="70%"
                                                        UniqueName="description" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="370px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="370px" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="datalys_reporting_flag" FilterControlAltText="Filter datalys_reporting_flag column"
                                                        HeaderText="Datalys Rpt?" SortExpression="datalys_reporting_flag" UniqueName="datalys_reporting_flag"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbEntTypeDatalysFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("datalys_reporting_flag").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbEntTypeDatalysFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbEventType" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbEntTypeDatalysFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("datalys_reporting_flag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("datalys_reporting_flag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbReportingFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="datalys_event_type_code" DataType="System.String"
                                                        FilterControlAltText="Filter datalys_event_type_code column" HeaderText="Datalys Code"
                                                        SortExpression="datalys_event_type_code" FilterControlWidth="60%" UniqueName="datalys_event_type_code"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommand">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>

                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvEventSeasons" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgSportSeasons" runat="server" AutoGenerateColumns="false" Width="700px"
                                            AllowFilteringByColumn="true" AllowSorting="true" AllowPaging="true" PageSize="50">
                                            <PagerStyle AlwaysVisible="true" />
                                            <PagerStyle PageSizeControlType="None" />
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnRowDataBound="rgSportSeasons_OnRowDataBound"
                                                    OnCommand="rgSportSeasons_OnCommand" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="ValidateSportSeason" />
                                            <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="sport_event_season_id, display_seq, description, datalys_season_code, datalys_reporting_flag"
                                                DataKeyNames="sport_event_season_id" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                Width="100%">
                                                <CommandItemSettings AddNewRecordText="Add Event Season" />
                                                <NoRecordsTemplate>
                                                    <center style="text-align: center">
                                                        No Records to Display
                                                    </center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tbldocs" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Event Season"
                                                                    ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddEventSeasonRecord_OnClientClick(this);" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddEventSeason" runat="server" Text="Add Event Season" CommandName="InitInsert"
                                                                    SkinID="NoBold" OnClientClick="return AddEventSeasonRecord_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkEvntSeasonClearFilter" runat="server" Text="Clear Filter"
                                                                    CommandName="ClearFilter" OnClientClick="return lnkEvntSeasonClearFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkShowHideEventSeasonFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" OnClientClick="return lnkShowHideEventSeasonFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgEventSeasonRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgEventSeasonRefresh_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommand">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridBoundColumn DataField="display_seq" DataType="System.Int16" FilterControlAltText="Filter display_seq column"
                                                        HeaderText="Seq" SortExpression="display_seq" FilterControlWidth="60%" UniqueName="display_seq"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowFiltering="false">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="right" Width="50px" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="50px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="description" DataType="System.String" FilterControlAltText="Filter description column"
                                                        HeaderText="Season" SortExpression="description" FilterControlWidth="70%" UniqueName="description"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="370px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="370px" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="datalys_reporting_flag" FilterControlAltText="Filter datalys_reporting_flag column"
                                                        HeaderText="Datalys Rpt?" SortExpression="datalys_reporting_flag" UniqueName="datalys_reporting_flag"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbEntSeasonDatalysFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("datalys_reporting_flag").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbEntSeasonDatalysFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbEventSeason" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbEntSeasonDatalysFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("datalys_reporting_flag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("datalys_reporting_flag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbSeasonReportingFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="datalys_season_code" DataType="System.String"
                                                        FilterControlAltText="Filter datalys_season_code column" HeaderText="Datalys Code"
                                                        SortExpression="datalys_season_code" FilterControlWidth="60%" UniqueName="datalys_season_code"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommand">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvEventVenues" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgEventVenues" runat="server" AutoGenerateColumns="false" Width="530px"
                                            AllowFilteringByColumn="true" AllowSorting="true" AllowPaging="true" PageSize="50">
                                            <PagerStyle AlwaysVisible="true" />
                                            <PagerStyle PageSizeControlType="None" />
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgEventVenues_OnCommand"
                                                    OnRowDataBound="rgEventVenues_OnRowDataBound" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="ValidateEventVenues" />
                                            <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="sport_event_ven_id, display_seq, description"
                                                DataKeyNames="sport_event_ven_id" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                Width="100%">
                                                <CommandItemSettings AddNewRecordText="Add Event Venue" />
                                                <NoRecordsTemplate>
                                                    <center style="text-align: center">
                                                        No Records to Display
                                                    </center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tbldocs" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddEventVenueRecord" runat="server" ToolTip="Add Event Venue"
                                                                    ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddEventVenueRecord_OnClientClick(this);" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddEventVenue" runat="server" Text="Add Event Venue" CommandName="InitInsert"
                                                                    SkinID="NoBold" OnClientClick="return AddEventVenueRecord_OnClientClick(this);"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkEvntVenueClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkEvntVenueClearFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkShowHideEventVenueFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" OnClientClick="return lnkShowHideEventVenueFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgEventVenueRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgEventVenueRefresh_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommand">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridBoundColumn DataField="display_seq" DataType="System.Int16" FilterControlAltText="Filter display_seq column"
                                                        HeaderText="Seq" SortExpression="display_seq" FilterControlWidth="60%" UniqueName="display_seq"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowFiltering="false">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Right" VerticalAlign="Top" Width="50px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="description" DataType="System.String" FilterControlAltText="Filter description column"
                                                        HeaderText="Venue" SortExpression="description" FilterControlWidth="70%" UniqueName="description"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="380px" />
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="left" VerticalAlign="Top" Width="380px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommand">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvEventSurfaces" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgEventSurface" runat="server" AutoGenerateColumns="false" Width="700px"
                                            AllowFilteringByColumn="true" AllowSorting="true" AllowPaging="true" PageSize="50">
                                            <PagerStyle AlwaysVisible="true" />
                                            <PagerStyle PageSizeControlType="None" />
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnRowDataBound="rgEventSurface_OnRowDataBound"
                                                    OnCommand="rgEventSurface_OnCommand" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="ValidateEventSurface" />
                                            <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="sport_event_sur_id, display_seq, description, datalys_surface_code, datalys_reporting_flag"
                                                DataKeyNames="sport_event_sur_id" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                Width="100%">
                                                <CommandItemSettings AddNewRecordText="Add Event Surface" />
                                                <NoRecordsTemplate>
                                                    <center style="text-align: center">
                                                        No Records to Display
                                                    </center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tbldocs" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Event Surface"
                                                                    ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddEventSurfaceRecord_OnClientClick(this);" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddEventSurface" runat="server" Text="Add Event Surface" CommandName="InitInsert"
                                                                    OnClientClick="return AddEventSurfaceRecord_OnClientClick(this);" SkinID="NoBold">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkEvntSurfaceClearFilter" runat="server" Text="Clear Filter"
                                                                    CommandName="ClearFilter" OnClientClick="return lnkEvntSurfaceClearFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkShowHideEventSurfaceFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" OnClientClick="return lnkShowHideEventSurfaceFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgEventSurfaceRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgEventSurfaceRefresh_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommand">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridBoundColumn DataField="display_seq" DataType="System.Int16" FilterControlAltText="Filter display_seq column"
                                                        HeaderText="Seq" SortExpression="display_seq" FilterControlWidth="60%" UniqueName="display_seq"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowFiltering="false">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="right" Width="50px" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="50px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="description" DataType="System.String" FilterControlAltText="Filter description column"
                                                        HeaderText="Surface" SortExpression="description" FilterControlWidth="70%" UniqueName="description"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="370px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="370px" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="datalys_reporting_flag" FilterControlAltText="Filter datalys_reporting_flag column"
                                                        HeaderText="Datalys Rpt?" SortExpression="datalys_reporting_flag" UniqueName="datalys_reporting_flag"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbEventSurfaceDatalysFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("datalys_reporting_flag").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbEventSurfaceDatalysFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbEventSurface" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbEventSurfaceDatalysFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("datalys_reporting_flag", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("datalys_reporting_flag", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                    function window_onclick() {

                                                                    }

                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbSurfaceReportingFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="datalys_surface_code" DataType="System.String"
                                                        FilterControlAltText="Filter datalys_surface_code column" HeaderText="Datalys Code"
                                                        SortExpression="datalys_surface_code" FilterControlWidth="60%" UniqueName="datalys_surface_code"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommand">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvEventEquip" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgEventEquip" runat="server" AutoGenerateColumns="false" Width="530px"
                                            AllowFilteringByColumn="true" AllowSorting="true" AllowPaging="true" PageSize="50">
                                            <PagerStyle AlwaysVisible="true" />
                                            <PagerStyle PageSizeControlType="None" />
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgRadGrid_OnGridCreated" OnCommand="rgEventEquip_OnCommand"
                                                    OnRowDataBound="rgEventEquip_OnRowDataBound" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="ValidateEventEquip" />
                                            <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="sport_event_equip_id, display_seq, description"
                                                DataKeyNames="sport_event_equip_id" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                Width="100%">
                                                <CommandItemSettings AddNewRecordText="Add Event Equipment" />
                                                <NoRecordsTemplate>
                                                    <center style="text-align: center">
                                                        No Records to Display
                                                    </center>
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tbldocs" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Event Equipment"
                                                                    ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddEventEquipRecord_OnClientClick(this);" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddEventEquip" runat="server" Text="Add Event Equipment" CommandName="InitInsert"
                                                                    OnClientClick="return AddEventEquipRecord_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkEvntEquipClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                    OnClientClick="return lnkEvntEquipClearFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkShowHideEventEquipFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" OnClientClick="return lnkShowHideEventEquipFilter_OnClientClick(this)">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgEventEquipRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgEventEquipRefresh_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommand">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridBoundColumn DataField="display_seq" DataType="System.Int16" FilterControlAltText="Filter display_seq column"
                                                        HeaderText="Seq" SortExpression="display_seq" FilterControlWidth="60%" UniqueName="display_seq"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AllowFiltering="false">
                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Width="50px" />
                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="description" DataType="System.String" FilterControlAltText="Filter description column"
                                                        HeaderText="Equipment" SortExpression="description" FilterControlWidth="70%"
                                                        UniqueName="description" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="380px" />
                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="380px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommand">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="40px" VerticalAlign="Top" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfSportEventTypID" runat="server" />
                    <asp:HiddenField ID="hfEventSeasonID" runat="server" />
                    <asp:HiddenField ID="hfEventVenueID" runat="server" />
                    <asp:HiddenField ID="hfEventSurfaceID" runat="server" />
                    <asp:HiddenField ID="hfEventEquipID" runat="server" />
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwEventTypes" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" Width="630px" Height="155px" OnClientClose="rwEventTypes_OnClientClose">
                        <ContentTemplate>
                            <validationsummary id="vgEventTypes" showsummary="true" runat="server" />
                            <table>
                                <tr>
                                    <td valign="top" style="white-space: nowrap; width: 88px;">
                                        <asp:Label ID="lblTypSeq" runat="server" Text="Seq: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top" style="width: 150px">
                                        <telerik:RadNumericTextBox ID="rntbTypSeq" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="100px" MaxLength="3" IncrementSettings-InterceptArrowKeys="false"
                                            IncrementSettings-InterceptMouseWheel="false" NumberFormat-DecimalDigits="0"
                                            NumberFormat-GroupSeparator="" />
                                        <asp:Label ID="lblErrTypSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvTypSeq" runat="server" ControlToValidate="rntbTypSeq"
                                            ValidationGroup="vgEventTypes" Display="Dynamic" ErrorMessage="<br/>Please enter Seq"
                                            ForeColor="Red" />
                                    </td>
                                    <td align="left" valign="top" style="width: 90px">
                                        <asp:Label ID="lblTypEvent" runat="server" Text="Event: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top">
                                        <telerik:RadTextBox ID="rtbTypEvent" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="240px" MaxLength="60" />
                                        <asp:Label ID="lblErrTypEvent" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvTypEvent" runat="server" ControlToValidate="rtbTypEvent"
                                            ValidationGroup="vgEventTypes" Display="Dynamic" ErrorMessage="<br/>Please enter Event"
                                            ForeColor="Red" />
                                    </td>
                                </tr>
                                </table>
                                <table>
                                <tr>
                                    <td valign="top" style="white-space: nowrap; width: 84px;">
                                        <asp:Label ID="lblTypDatalysRpt" runat="server" Text="Datalys Rpt?: "></asp:Label>
                                    </td>
                                    <td align="left" valign="top" style="width: 150px">
                                        <asp:CheckBox ID="cbTypDatalysRpt" runat="server" TabIndex="3" />
                                    </td>
                                    <td align="left" valign="top" style="width: 94px">
                                        <asp:Label ID="lblTypDatalysCode" runat="server" Text="Datalys Code: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top">
                                        <telerik:RadTextBox ID="rtbTypDatalysCode" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="150px" MaxLength="10" />
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="5" align="center">
                                        <telerik:RadButton ID="rbEventTypeSave" runat="server" Text="Save" TabIndex="5" Width="80px"
                                            ToolTip="Save" AutoPostBack="false" OnClientClicking="rbEventTypeSave_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbEventTypeCancel" runat="server" Text="Cancel" TabIndex="6"
                                            Width="80px" ToolTip="Cancel" AutoPostBack="false" OnClientClicking="rwEventTypes_OnClientClose">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwEventSeasons" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" Width="630px" Height="155px" OnClientClose="rwEventSeasons_OnClientClose">
                        <ContentTemplate>
                            <validationsummary id="vgEventSeasons" showsummary="true" runat="server" />
                            <table>
                                <tr>
                                    <td align="left" valign="top" style="width: 88px">
                                        <asp:Label ID="lblEvSeasSeq" runat="server" Text="Seq: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top" style="width: 150px">
                                        <telerik:RadNumericTextBox ID="rntbEveSeasSeq" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="100px" MaxLength="3" IncrementSettings-InterceptArrowKeys="false"
                                            IncrementSettings-InterceptMouseWheel="false" NumberFormat-DecimalDigits="0"
                                            NumberFormat-GroupSeparator="" />
                                        <asp:Label ID="lblErrSeasSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvEveseasSeq" runat="server" ControlToValidate="rntbEveSeasSeq"
                                            ValidationGroup="vgEventSeasons" Display="Dynamic" ErrorMessage="<br/>Please enter Seq"
                                            ForeColor="Red" />
                                    </td>
                                    <td align="left" valign="top" style="width: 90px">
                                        <asp:Label ID="lblEveSeason" runat="server" Text="Season: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top">
                                        <telerik:RadTextBox ID="rtbEveSeason" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="240px" MaxLength="60" />
                                        <asp:Label ID="lblErrSeason" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvEveSeason" runat="server" ControlToValidate="rtbEveSeason"
                                            ValidationGroup="vgEventSeasons" Display="Dynamic" ErrorMessage="<br/>Please enter Season"
                                            ForeColor="Red" />
                                    </td>
                                </tr>
                                </table>
                                <table>
                                <tr>
                                    <td align="left" valign="top" style="width: 84px;">
                                        <asp:Label ID="lblSeasDatalysRpt" runat="server" Text="Datalys Rpt?: "></asp:Label>
                                    </td>
                                    <td align="left" valign="top" style="width: 150px">
                                        <asp:CheckBox ID="cbEveSeasDatalysRpt" runat="server" TabIndex="3" />
                                    </td>
                                    <td align="left" valign="top" style="width: 94px">
                                        <asp:Label ID="lblEveSeasDatalysCode" runat="server" Text="Datalys Code: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top">
                                        <telerik:RadTextBox ID="rtbSeasDatalysCode" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="150px" MaxLength="10">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="5" align="center">
                                        <telerik:RadButton ID="rbSeasonSave" runat="server" Text="Save" TabIndex="4" Width="80px"
                                            ToolTip="Save" AutoPostBack="false" OnClientClicking="rbSeasonSave_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbSeasonCancel" runat="server" Text="Cancel" TabIndex="5"
                                            Width="80px" ToolTip="Cancel" AutoPostBack="false" OnClientClicked="rwEventSeasons_OnClientClose">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwEventVenues" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" Width="580px" Height="120px" OnClientClose="rwEventVenues_OnClientClose">
                        <ContentTemplate>
                            <validationsummary id="vgEventVenues" showsummary="true" runat="server" />
                            <table>
                                <tr>
                                    <td align="left" valign="top" style="width: 50px">
                                        <asp:Label ID="lblVenSeq" runat="server" Text="Seq: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top" style="width: 150px">
                                        <telerik:RadNumericTextBox ID="rntbVenSeq" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="100px" MaxLength="3" IncrementSettings-InterceptArrowKeys="false"
                                            IncrementSettings-InterceptMouseWheel="false" NumberFormat-DecimalDigits="0"
                                            NumberFormat-GroupSeparator="" />
                                        <asp:Label ID="lblErrVenSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvVenSeq" runat="server" ControlToValidate="rntbVenSeq"
                                            ValidationGroup="vgEventVenues" Display="Dynamic" ErrorMessage="<br/>Please enter Seq"
                                            ForeColor="Red" />
                                    </td>
                                    <td align="left" valign="top" style="width: 60px">
                                        <asp:Label ID="lblEventVenue" runat="server" Text="Venue: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top">
                                        <telerik:RadTextBox ID="rtbEventVenue" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="240px" MaxLength="60" />
                                        <asp:Label ID="lblErrVenue" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvEventVenue" runat="server" ControlToValidate="rtbEventVenue"
                                            ValidationGroup="vgEventVenues" Display="Dynamic" ErrorMessage="<br/>Please enter Venue"
                                            ForeColor="Red" />
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="5" align="center">
                                        <telerik:RadButton ID="rbVenueSave" runat="server" Text="Save" TabIndex="4" Width="80px"
                                            ToolTip="Save" AutoPostBack="false" OnClientClicking="rbVenueSave_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbVenueCancel" runat="server" Text="Cancel" TabIndex="5" Width="80px"
                                            ToolTip="Cancel" AutoPostBack="false" OnClientClicking="rwEventVenues_OnClientClose">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwEventSurface" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" Width="630px" Height="155px" OnClientClose="rwEventSurface_OnClientClose">
                        <ContentTemplate>
                            <validationsummary id="vgEventSurface" showsummary="true" runat="server" />
                            <table>
                                <tr>
                                    <td align="left" valign="top" style="width: 88px">
                                        <asp:Label ID="lblSurSeq" runat="server" Text="Seq: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top" style="width: 150px">
                                        <telerik:RadNumericTextBox ID="rntbSurSeq" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="100px" MaxLength="3" IncrementSettings-InterceptArrowKeys="false"
                                            IncrementSettings-InterceptMouseWheel="false" NumberFormat-DecimalDigits="0"
                                            NumberFormat-GroupSeparator="" />
                                        <asp:Label ID="lblErrSurSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvSurSeq" runat="server" ControlToValidate="rntbSurSeq"
                                            ValidationGroup="vgEventSurface" Display="Dynamic" ErrorMessage="<br/>Please enter Seq"
                                            ForeColor="Red" />
                                    </td>
                                    <td align="left" valign="top" style="width: 90px">
                                        <asp:Label ID="lblSurface" runat="server" Text="Surface: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top">
                                        <telerik:RadTextBox ID="rtbSurface" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="240px" MaxLength="60" />
                                        <asp:Label ID="lblErrSurface" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvSurface" runat="server" ControlToValidate="rtbSurface"
                                            ValidationGroup="vgEventSurface" Display="Dynamic" ErrorMessage="<br/>Please enter Surface"
                                            ForeColor="Red" />
                                    </td>
                                </tr>
                                </table>
                                <table>
                                <tr>
                                    <td align="left" valign="top" style="width: 84px;">
                                        <asp:Label ID="lblSurDataRpt" runat="server" Text="Datalys Rpt?: "></asp:Label>
                                    </td>
                                    <td align="left" valign="top" style="width: 150px">
                                        <asp:CheckBox ID="cbSurDataRpt" runat="server" TabIndex="3" />
                                    </td>
                                    <td align="left" valign="top" style="width: 94px">
                                        <asp:Label ID="lblSurDataCode" runat="server" Text="Datalys Code: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top">
                                        <telerik:RadTextBox ID="rtbSurDataCode" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                          onkeydown="PreventBackSpaceTemp(this,event);" Width="150px" MaxLength="10" />
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="5" align="center">
                                        <telerik:RadButton ID="rbSaveSurface" runat="server" Text="Save" TabIndex="5" Width="80px"
                                            ToolTip="Save" AutoPostBack="false" OnClientClicking="rbSurfaceSave_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancelSurface" runat="server" Text="Cancel" TabIndex="6"
                                            Width="80px" ToolTip="Cancel" AutoPostBack="false" OnClientClicking="rwEventSurface_OnClientClose">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <table id="tblEventEquip" runat="server">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwEventEquipment" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" Width="610px" Height="120px" OnClientClose="rwEventEquipment_OnClientClose">
                        <ContentTemplate>
                            <validationsummary id="vgEventEquip" showsummary="true" runat="server" />
                            <table>
                                <tr>
                                    <td align="left" valign="top" style="width: 50px">
                                        <asp:Label ID="lblEquipSeq" runat="server" Text="Seq: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top" style="width: 150px">
                                        <telerik:RadNumericTextBox ID="rntbEquipSeq" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="100px" MaxLength="3" IncrementSettings-InterceptArrowKeys="false"
                                            IncrementSettings-InterceptMouseWheel="false" NumberFormat-DecimalDigits="0"
                                            NumberFormat-GroupSeparator="" />
                                        <asp:Label ID="lblErrEquipSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvEquipSeq" runat="server" ControlToValidate="rntbEquipSeq"
                                            ValidationGroup="vgEventEquip" Display="Dynamic" ErrorMessage="<br/>Please enter Seq"
                                            ForeColor="Red" />
                                    </td>
                                    <td align="left" valign="top" style="width: 100px">
                                        <asp:Label ID="lblEquipment" runat="server" Text="Equipment: "> </asp:Label>
                                    </td>
                                    <td align="left" valign="top">
                                        <telerik:RadTextBox ID="rtbEquipment" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this,event);" Width="240px" MaxLength="60" />
                                        <asp:Label ID="lblErrEquip" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvEquipment" runat="server" ControlToValidate="rtbEquipment"
                                            ValidationGroup="vgEventEquip" Display="Dynamic" ErrorMessage="<br/>Please enter Equipment"
                                            ForeColor="Red" />
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="5" align="center">
                                        <telerik:RadButton ID="rbSaveEquipment" runat="server" Text="Save" TabIndex="4" Width="80px"
                                            ToolTip="Save" AutoPostBack="false" OnClientClicking="rbsaveEquipment_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancelEquipment" runat="server" Text="Cancel" TabIndex="5"
                                            Width="80px" ToolTip="Cancel" AutoPostBack="false" OnClientClicking="rwEventEquipment_OnClientClose">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
