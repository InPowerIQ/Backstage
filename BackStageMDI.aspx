<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BackStageMDI.aspx.vb" Inherits="BackStageMDI"
    MasterPageFile="~/BackStageMaster.master" Title="BackStage" %>

<%@ Register TagPrefix="telerik" Namespace="Telerik.Web.UI" Assembly="Telerik.Web.UI" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="Server">
    <telerik:RadAjaxLoadingPanel ID="ralpManageMenu" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampManageMenu" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rwmBkstgMDI">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rtsBKstgMDI" />
                    <telerik:AjaxUpdatedControl ControlID="rwmBkstgMDI" LoadingPanelID="ralpManageMenu" />
                    <telerik:AjaxUpdatedControl ControlID="rwmBkstgMDI" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div id="MenuZone" runat="server">
        <telerik:RadMenu ID="rmBKstgMDI" runat="server" ClickToOpen="true" OnClientItemClicking="CheckNewWindow"
            Skin="Default" Style="z-index: 2147483640" EnableRoundedCorners="true" EnableShadows="false"
            OnClientMouseOver="OnClientMouseOver" OnClientItemOpening="OnClientItemOpening"
            EnableTextHTMLEncoding="true" EnableRootItemScroll="true" Width="100%">
        </telerik:RadMenu>
        <div id="MainRestrictionZone" runat="server">
            <div id="RestrictionZone" class="restrictionZone">
                <!-- / -->
            </div>
        </div>
        <telerik:RadTabStrip OnClientTabSelected="OnClientTabSelected" ID="rtsBKstgMDI" ScrollChildren="true"
            ScrollButtonsPosition="Right" Width="98%" CssClass="taskbar" Orientation="HorizontalTop"
            runat="server">
            <Tabs>
                <telerik:RadTab IsBreak="true" Style="display: none;">
                </telerik:RadTab>
            </Tabs>
        </telerik:RadTabStrip>
    </div>
    <style type="text/css">
        .HelpButton
        {
            background-image: url('Picture/helpIcon.jpg') !important;
            background-size: 18px 18px !important;
            background-position: center;
        }
        .RadWindow .rwControlButtons
        {
            width: auto !important;
        }
        
        input[type="radio"]
        {
            margin: 5px 2px 0px 5px;
        }
        
        .RadWindow .rwTitleRow em
        {
            padding: 3px 8px 0 2px;
            width: auto !important;
        }
    </style>
    <telerik:RadWindowManager ShowOnTopWhenMaximized="false" ShowContentDuringLoad="false" 
        OnClientBeforeClose="rwmBkstgMDI_OnClientBeforeClose" DestroyOnClose="true" Left="1px"
        ReloadOnShow="false" OnClientActivate="OnClientActivate" OnClientClose="OnClientClose"
        OnClientAutoSizeEnd="OnClientAutoSizeEnd" Behaviors="Close,Maximize,Move,Resize"
        OnClientCommand="OnClientCommand" ID="rwmBkstgMDI" RestrictionZoneID="RestrictionZone"
        runat="server" EnableShadow="true" InitialBehaviors="Maximize">
   </telerik:RadWindowManager>
    <telerik:RadScriptBlock ID="rcbHdr" runat="server">
        <script type="text/javascript">
            var winList = new Array();
            var menuList = new Array();
            var gvar = 0;
            var manager = null;
            var tabStrip = null;
            var menu = null;
            var menuTabsItem = null, itemText;
            var closeFlag = "Y";
            var TabSelectedFlag = "N";
            var att_id = null;
            var DefaultTrdxFlag = "";
            var ShowReportButton = "";

            document.oncontextmenu = function () {
                return false;
            }

            function SessionExpireAlert(timeout) {
                var seconds = timeout;
                setInterval(function () {
                    seconds--;
                    if (seconds % 60 == 0) {
                        PageMethods.getSessionStatus(getSessionSuccess, getSessionFailure);
                        function getSessionSuccess(result) {
                            if (result == "True") {
                            }
                            else {
                                alert("Session Expired.");
                                redirectAutoLogout();
                                return;
                            }
                        }

                        function getSessionFailure(result) {
                            //                            alert("Problem in getting Session Expiration. Please contact Administrator");
                        }
                    }
                }, 1000);
            };

            function pageLoad() {
                //get a reference to the needed controls - 
                manager = $find("<%= rwmBkstgMDI.ClientID %>");
                ResizeWindow();
                tabStrip = $find("<%= rtsBKstgMDI.ClientID %>");
                menu = $find("<%= rmBKstgMDI.ClientID %>");
            }
            
            // Dhamu Added for Help Document.
            function OnClientShow(radWindow) {
                if (att_id != null) {
                    // Need to give document Name based on Page Title
                    var lbAttLst = document.getElementById("<% =lbAttLst.ClientID %>").dataSource
                    if (document.getElementById("MainContent_lbAttLst").dataSource.length > 0) {
                        if (TabSelectedFlag == "N") {
                            for (var AttItmLen = 0; AttItmLen < document.getElementById("MainContent_lbAttLst").dataSource.length; AttItmLen++) {
                                var TitleBar = radWindow.GetTitlebar();
                                var parent = TitleBar.parentNode;
                                var oUL = parent.getElementsByTagName('UL');
                                var oLI = oUL[0].getElementsByTagName('LI');
                                var newLI = oLI[0].cloneNode(true);
                                var newA = newLI.getElementsByTagName('a');
                                newA[0].title = document.getElementById("MainContent_lbAttLst").dataSource[AttItmLen].Description;
                                newA[0].value = document.getElementById("MainContent_lbAttLst").dataSource[AttItmLen].Attid;
                                newA[0].style.cursor = "pointer";
                                newA[0].className = "HelpButton";
                                newA[0].href = "javascript:LoadDatePicker(" + newA[0].value + ");";
                                oUL[0].insertBefore(newLI, oLI[0]);
                                TabSelectedFlag = "Y"
                            }
                        }
                    }
                    else {
                        newA[0].className = "";
                    }
                }
                // Added by M.Ushanandhini for showing radio buttons 
                if (ShowReportButton == "Y") {
                    var RptTitleBar = radWindow.GetTitlebar();
                    var Rptparent = RptTitleBar.parentNode;
                    var RptoUL = Rptparent.getElementsByTagName('UL');
                    if ($telerik.findElement(RptoUL[0], "rbTelerik") != undefined) {
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                        RptoUL[0].removeChild(RptoUL[0].childNodes[0]);
                    }

                    var RptoLI = RptoUL[0].getElementsByTagName('LI');
                    var LIspace = document.createElement("LI");
                    var emspace = document.createElement("em");
                    emspace.setAttribute("style", "padding-right:30px");
                    LIspace.appendChild(emspace);
                    RptoUL[0].insertBefore(LIspace, RptoLI[0]);

                    var LIlegacy = document.createElement("LI");
                    var emLegacy = document.createElement("em");
                    emLegacy.innerText = "Legacy";
                    LIlegacy.appendChild(emLegacy);
                    RptoUL[0].insertBefore(LIlegacy, RptoLI[0]);

                    var LIradio = document.createElement("LI");
                    var LegacyRadiobtn = document.createElement("input");
                    LegacyRadiobtn.type = "radio";
                    LegacyRadiobtn.id = "rbLegacy";
                    LegacyRadiobtn.name = "Legacy";

                    LIradio.appendChild(LegacyRadiobtn);
                    LegacyRadiobtn.onclick = function () { TelerikRadiobtn.checked = false; };
                    RptoUL[0].insertBefore(LIradio, RptoLI[0]);


                    var LITelerik = document.createElement("LI");
                    var emTelerik = document.createElement("em");
                    emTelerik.innerText = "New Technology";
                    LITelerik.appendChild(emTelerik);
                    RptoUL[0].insertBefore(LITelerik, RptoLI[0]);

                    var LIradioTelerik = document.createElement("LI");
                    var TelerikRadiobtn = document.createElement("input");
                    TelerikRadiobtn.type = "radio";
                    TelerikRadiobtn.name = "New Technology";
                    TelerikRadiobtn.id = "rbTelerik";

                    LIradioTelerik.appendChild(TelerikRadiobtn);
                    TelerikRadiobtn.onclick = function () { LegacyRadiobtn.checked = false; };
                    RptoUL[0].insertBefore(LIradioTelerik, RptoLI[0]);

                    if (DefaultTrdxFlag == "Y")
                        TelerikRadiobtn.checked = true;
                    else
                        LegacyRadiobtn.checked = true;

                    var LIrunby = document.createElement("LI");
                    var emrunby = document.createElement("em");
                    emrunby.innerText = "Reports : ";
                    LIrunby.appendChild(emrunby);
                    RptoUL[0].insertBefore(LIrunby, RptoLI[0]);

                }
            }

            function LoadDatePicker(att_id) {
                document.getElementById("<%= hfAttId.ClientID %>").value = att_id;
                document.getElementById("<%= btnHelp.ClientID %>").click();
            }


            function ResizeWindow() {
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
            }

            function OnClientMouseOver(sender, eventArgs) {
                //    if (eventArgs.get_item().get_parent() == sender) {
                sender.set_clicked(false);
                //    sender.close(false );
                // }
            }

            function OnClientItemOpening(sender, args) {
                if (closeFlag == "N") {
                    args.set_cancel(true);
                }
            }

            function rwmBkstgMDI_OnClientBeforeClose(oWnd, args) {
                var windowurl = oWnd.get_navigateUrl().split("?")[0];
                var ManualClose = oWnd.get_navigateUrl().split(",")[6];
                if (windowurl == "Claims/ClaimsEntry.aspx" && ManualClose != "ManualClose") {
                    if (!confirm("Are you sure you want to leave this page?")) {
                        args.set_cancel(true);
                    }
                    else {
                        wsClaims.ConnectionKiller(windowurl, GetSendSuccess, GetSendFailure);
                    }
                }
                else if (windowurl == "MAILROOM/REFUNDRECEIPTS.ASPX") {
                    wsClaims.ConnectionKiller(windowurl, GetSendSuccess, GetSendFailure);
                }
                else if (windowurl == "PAYROLL/PAYROLLLOADINTERFACE.ASPX") {
                    wsClaims.ConnectionKiller(windowurl, GetSendSuccess, GetSendFailure);
                }
                else if (windowurl == "BILL/CREDITMEMO.ASPX") {
                    wsClaims.ConnectionKiller(windowurl, GetSendSuccess, GetSendFailure);
                }
                else if (windowurl == "Reconciliation/ReconciliationAction.aspx") {
                    var rgReconcile = oWnd.get_contentFrame().contentWindow.$find("rgReconcile");
                    if (rgReconcile.get_batchEditingManager().hasChanges(rgReconcile.get_masterTableView())) {
                        if (!confirm("There are unsaved changes. Are you sure you want to leave this page?")) {
                            args.set_cancel(true);
                        }
                    }
                }
                else if (windowurl == "MAILROOM/CREATEPAYMENTBATCH.ASPX") {
                    for (var winItem = 0; winItem < manager.get_windows().length; winItem++) {
                        if (manager.get_windows()[winItem] != null) {
                            if ("MAILROOM/CREATECHECKBATCH.ASPX" == manager.get_windows()[winItem].get_navigateUrl().split("?")[0]) {
                                if ("Context=Redirect" == manager.get_windows()[winItem].get_navigateUrl().split("?")[1].split("&")[0])
                                    manager.get_windows()[winItem].close();
                            }
                        }
                        if (manager.get_windows()[winItem] != null) {
                            if ("MAILROOM/PRINTCHECKSANDEOBS.ASPX" == manager.get_windows()[winItem].get_navigateUrl().split("?")[0]) {
                                if ("Context=Redirect" == manager.get_windows()[winItem].get_navigateUrl().split("?")[1].split("&")[0])
                                    manager.get_windows()[winItem].close();
                            }
                        }
                    }
                    wsClaims.ConnectionKiller(windowurl, GetSendSuccess, GetSendFailure);
                }
                else if (windowurl == "MAILROOM/CREATECHECKBATCH.ASPX") {
                    for (var winItem = 0; winItem < manager.get_windows().length; winItem++) {
                        if (manager.get_windows()[winItem] != null) {
                            if ("MAILROOM/PRINTCHECKSANDEOBS.ASPX" == manager.get_windows()[winItem].get_navigateUrl().split("?")[0]) {
                                if ("Context=Redirect" == manager.get_windows()[winItem].get_navigateUrl().split("?")[1].split("&")[0])
                                    manager.get_windows()[winItem].close();
                            }
                        }
                    }
                    wsClaims.ConnectionKiller(windowurl, GetSendSuccess, GetSendFailure);
                }
            }

            function GetSendSuccess(returnvalue) {
                if (returnvalue == "SUCCESS") {
                }
            }

            function GetSendFailure(result) {
                alert(result.get_message());
            }

            function CheckNewWindow(sender, args) {
                if (args.get_item().get_parent() == sender) { //When click the root Item of the menu
                    if (sender.get_openedItem() == null) {
                        //If the menu is not openend, open the menu
                        closeFlag = "Y";
                        sender.close(false);
                    }
                    else {
                        //If the menu is already opened, close the menu
                        closeFlag = "N";
                        sender.close(true);
                    }
                }
                $get("contentDiv").style.height = browserWinHeight - 52 + "px";

                var item = args.get_item();
                var itemUrl = item.get_value();
                itemText = item.get_text();
                item.close();

                args.set_cancel(true);
                if ((item.get_items().get_count() == 0)) {
                    if ((item.get_parent()._text != undefined) && (itemUrl != null)) {
                        if (itemText == "Cascade") {
                            manager.cascade();
                        }
                        else if (itemText == "Exit") {
                            manager.CloseAll();
                            window.location = itemUrl;
                        }
                        else {
                            sender.close(true);
                            if (manager.get_windows().length > 0) {
                                var dupFlag = "N";
                                var newUrl;
                                if (item.get_attributes().getAttribute("View_Flag") == "Y") {
                                    newUrl = itemUrl + "?Context=View"
                                }
                                else {
                                    newUrl = itemUrl + "?Context=Normal"
                                }
                                for (var winItem = 0; winItem < manager.get_windows().length; winItem++) {
                                    if (newUrl == manager.get_windows()[winItem].get_navigateUrl().split('&')[0]) {
                                        dupFlag = "Y";
                                        if ("CLAIMS/CLAIMSQUERY.ASPX" == manager.get_windows()[winItem].get_navigateUrl().split("?")[0]) {
                                            var oWnd = manager.get_windows()[winItem];
                                            oWnd.show();
                                            oWnd.get_contentFrame().contentWindow.RefreshGrid("");
                                            oWnd.Maximize();
                                            oWnd.setActive(true);
                                            //                                            manager.get_windows()[winItem].close();
                                            break;
                                        }
                                        else if ("MAILROOM/CREATECHECKBATCH.ASPX" == manager.get_windows()[winItem].get_navigateUrl().split("?")[0]) {
                                            var oWnd = manager.get_windows()[winItem];
                                            oWnd.show();
                                            oWnd.Maximize();
                                            oWnd.setActive(true);
                                            break;
                                        }
                                        else if ("MAILROOM/PRINTCHECKSANDEOBS.ASPX" == manager.get_windows()[winItem].get_navigateUrl().split("?")[0]) {
                                            var oWnd = manager.get_windows()[winItem];
                                            oWnd.show();
                                            oWnd.Maximize();
                                            oWnd.setActive(true);
                                            break;
                                        }

                                        manager.get_windows()[winItem].show();
                                        manager.get_windows()[winItem].Maximize();
                                        manager.get_windows()[winItem].setActive(true);
                                        break;
                                    }
                                }
                                if (dupFlag == "N") {
                                    GetMenuAttachments(itemUrl, itemText, item);
                                }

                            }
                            else {
                                GetMenuAttachments(itemUrl, itemText, item);
                            }
                        }
                    }
                }
                else {
                    item.open();
                }
            }


            function GetMenuAttachments(itemUrl, itemText, item) {
                PageMethods.GetAttachments(itemText, getSuccess, getFailure);
                // Anandhi Added for Help Document on 13-Oct-2015
                function getSuccess(result) {
                    if (result[0].ErrMsg.split("|")[0] != "ERROR") {
                        if (result[0].ErrMsg == "SUCCESS") {
                            document.getElementById("<% =lbAttLst.ClientID %>").dataSource = result;
                            att_id = result;
                            TabSelectedFlag = "N"
                            openNewWindow(itemUrl, itemText, item);
                        }
                        else if (result[0].ErrMsg == "Session Expired") {
                            att_id = null;
                            alert("Session Expired");
                            redirectAutoLogout();
                        }
                        else {
                            att_id = null;
                            openNewWindow(itemUrl, itemText, item);
                        }
                    }
                    else {
                        att_id = null;
                        alert(result[0].ErrMsg.split("|")[1]);
                        openNewWindow(itemUrl, itemText, item);
                    }
                }
                function getFailure(result) {
                    alert(result);
                }
            }

            function redirectAutoLogout() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.onbeforeunload = function () { };    // Reset onbeforeunload event before redirect
                window.location = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.ASPX";
            }

            //If MDI window already exists for the call, restore and show the MDI
            // Else create a new MDI window
            function openNewWindow(newUrl, newText, newItem) {             
                var cond_flag = 0;

                // If MDI window not existing
                if (!cond_flag) {
                    var windowURL = newUrl;

                    if (newItem != null) {
                        if (newItem.get_attributes().getAttribute("View_Flag") == "Y") {
                            newUrl = newUrl + "?Context=View"
                        }
                        else {
                            newUrl = newUrl + "?Context=Normal"
                        }

                        if (newItem.get_attributes().getAttribute("rpt_sel_opt_flag") == "Y") {   // for checking rpt_sel_opt_flag is true or false 
                            newUrl = newUrl + "&ShowReportButton=Y"
                            ShowReportButton = "Y"
                        }
                        else {
                            newUrl = newUrl + "&ShowReportButton=N"
                            ShowReportButton = "N"
                        }

                        if (newItem.get_attributes().getAttribute("default_to_trdx") == "Y") {   // for checking default_to_trdx is true or false 
                            newUrl = newUrl + "&DefaultToTrdx=Y"
                            DefaultTrdxFlag = "Y"
                        }
                        else {
                            newUrl = newUrl + "&DefaultToTrdx=N"
                            DefaultTrdxFlag = "N"
                        }
                    }

                    // If we navigate to another page manually ,we need to set flag columns values and url (except ClaimsEntry Screen)
                    if (newItem == null) {                        
                        if ((newUrl.split("?")[0] == "CLAIMS/CLAIMSQUERY.ASPX") || (newUrl.split("?")[0] == "MAILROOM/PRINTCHECKSANDEOBS.ASPX") || (newUrl.split("?")[0] == "Enroll/Enrollment.aspx")) {
                            ShowReportButton = "N";
                            DefaultTrdxFlag = "Y";
                        }                       
                        newUrl = newUrl + "&ShowReportButton=" + ShowReportButton + "&DefaultToTrdx=" + DefaultTrdxFlag             // To form a URL
                    }

                    var oWnd = radopen(newUrl, null);
                    var Duplicatetab = '';

                    winList[winList.length] = oWnd;
                    gvar = gvar + 1;
                    oWnd.set_title(newText);

                    // Anandhi Added this condition to show Help Icon when document is available for Particular Menu on 13-Oct-2015
                    if (att_id != null) {
                        oWnd.add_show(OnClientShow);
                    }

                    if (newItem != null) {
                        if (newItem.get_attributes().getAttribute("rpt_sel_opt_flag") == "Y") {   // Added by M.Ushanandhini for Show/hide Radio buttons 
                            ShowReportButton = "Y";
                            oWnd.add_show(OnClientShow);
                        }
                        else {
                            ShowReportButton = "N";
                        }
                    }
                    //// for ClaimsEntry Screen alone, because the screen does not present in Manage Menus
                    //else if (newUrl.split("?")[0] == "Claims/ClaimsEntry.aspx") {                    
                    //    if (newUrl.indexOf("ShowReportButton") > 0) {         // If Query string has ShowReportButton
                    //        if (newUrl.split("&")[1].split("=")[1] == "Y") {    //If  ShowReportButton == Y
                    //            ShowReportButton = "Y";
                    //            oWnd.add_show(OnClientShow);
                    //        }
                    //        else
                    //            ShowReportButton = "N";
                    //    }
                    //}

                    // except ClaimsEntry,if we redirect to another screen 
                    else {
                        oWnd.add_show(OnClientShow);
                    }         

                    oWnd.set_visibleStatusbar(false);

                    document.getElementById("RestrictionZone").style.height = parseInt(document.getElementById("contentDiv").style.height.split("p")[0]) - 30 + "px";                    
                    oWnd.set_height(document.getElementById("RestrictionZone").style.height);
                    document.getElementById("<%=rtsBKstgMDI.ClientID %>").style.top = parseInt(document.getElementById("contentDiv").style.height.split("p")[0]) + 28 + "px";

                    oWnd.center();

                    // Add menu item in the menu list which would be removed when closing the MDI window
                    AddNewMenuItem(newText, newUrl);
                    tabStrip.trackChanges();

                    //create a new tab
                    var tab = new Telerik.Web.UI.RadTab();

                    //set the text of the tab
                    tab.set_text(newText);
                    // set  the attributes for the tab (if we navigate from rpt_sel_opt_flag="N" to rpt_sel_opt_flag="Y")
                    var attributes = tab.get_attributes();
                    attributes.setAttribute("default_to_trdx", DefaultTrdxFlag);
                    attributes.setAttribute("rpt_sel_opt_flag", ShowReportButton);
                    oWnd.correspondingTab = tab;

                    if (tabStrip.get_tabs().get_count() > 0) {

                        for (var tabitem = 0; tabitem < tabStrip.get_tabs().get_count(); tabitem++) {
                            if (newText == tabStrip.get_tabs().getItem(tabitem).get_text()) {
                                Duplicatetab = 'Y';
                                return false;
                            }
                            else {
                                Duplicatetab = 'N';
                            }
                        }

                        if (Duplicatetab = 'N') {
                            tabStrip.get_tabs().add(tab);
                        }
                    }
                    else {
                        tabStrip.get_tabs().add(tab);
                    }

                    //add the tab to the tabstrip

                    tabStrip.repaint();
                    tab.correspondingWnd = oWnd;
                    tabStrip.commitChanges();

                    //Select this tab
                    tab.select();
                }
            }
           

            function OnClientCommand(sender, args) {
                //because we don't want to show the minimized RadWindow, we hide it after minimizing
                //and raise the _Maximized flag (used in OnClientTabSelected)

                if (args.get_commandName() == "Minimize") {
                    if (sender.isMaximized()) {
                        sender._Maximized = true;
                    }
                    sender.hide();
                    sender._toMinimize = true;
                    var tab = sender.correspondingTab;
                    if (tab) {
                        tab.set_selected(false);
                    }
                }

                else if (args.get_commandName() == "Maximize") {
                    ResizeWindow()
                    document.getElementById("RestrictionZone").style.width = browserWinWidth - 30 + "px";
                    
                    sender.set_width(document.getElementById("RestrictionZone").style.width);

                    sender.set_left(0 + "px");
                    sender.get_popupElement().style.zIndex = "0";
                    sender.repaint();
                    var tab = sender.correspondingTab;
                    if (tab) {
                        tab.set_selected(true);
                        tab.correspondingWnd.setActive(true);
                    }
                }
                else if (args.get_commandName() == "Restore") {
                    ResizeWindow()
                    // document.getElementById("MainContent_divHelp").style.left = browserWinWidth - 150 + "px";
                    document.getElementById("RestrictionZone").style.width = browserWinWidth - 30 + "px";
                    var tab = sender.correspondingTab;
                    if (tab) {
                        tab.set_selected(true);
                        tab.correspondingWnd.setActive(true);
                    }
                }

            }

            function OnClientTabSelected(sender, args) {
                
                //get a reference to the corresponding window
                var win = args.get_tab().correspondingWnd;
                if (!win) return;
                win.show();
                win.Maximize();
                win.setActive(true);

            }

            function OnClientActivate(sender, args) {               
                var tab = sender.correspondingTab; 
                if (tab != undefined) {    // get the attributes of the tab
                    DefaultTrdxFlag = tab.get_attributes().getAttribute("default_to_trdx");
                    ShowReportButton = tab.get_attributes().getAttribute("rpt_sel_opt_flag");
                }
                if (tab && !sender._toMinimize) {
                    tab.set_selected(true);
                }

                sender._toMinimize = false;
                //maximized RadWindows do not update their z-index OOB
                if (sender.isMaximized()) {
                    increaseZindex(sender);
                }

                if (menu.get_openedItem() != null) {
                    //If the menu is not openend, open the menu
                    closeFlag = "Y";
                    menu.get_openedItem().close(false);
                }

            }


            function increaseZindex(wnd) {
                var currZIndex = wnd.get_zindex();
                var zIndexToSet = Telerik.Web.UI.RadWindowUtils.get_newZindex(currZIndex);
                wnd.get_popupElement().style.zIndex = zIndexToSet;
            }


            function OnClientClose(oWnd) {
                var irem;
                var selectedPage;
                for (var i = 0; i < winList.length; i++) {
                    if (winList[i] != null) {
                        if (winList[i].get_title() == oWnd.get_title()) {
                            irem = i;

                        }
                    }
                }

                // Reorder the menu List and MDI window list after
                // removing the menu and MDI window from the lists
                reorder_menu(irem);

                //remove the corresponding tab from the tabstrip
                var tab = oWnd.correspondingTab;

                if (tab) {
                    gvar = gvar - 1;
                    tabStrip.trackChanges();
                    tabStrip.get_tabs().remove(tab);
                    tabStrip.commitChanges();
                    if (tabStrip.get_tabs().get_count() == 1)
                        $get("contentDiv").style.height = browserWinHeight - 40 + "px";
                }
                var windowurl = oWnd.get_navigateUrl().split("?")[0];
                if (oWnd.get_navigateUrl().indexOf("ClaimsMain") > -1) {
                    selectedPage = "ClaimsMain";
                }
                else if (oWnd.get_navigateUrl().indexOf("ClaimQuery") > -1) {
                    selectedPage = "ClaimQuery";
                }
                if (windowurl == "Claims/ClaimsEntry.aspx") {

                    if (manager.get_windows().length > 0) {
                        //                                                var EntryFlag = "N";
                        //                        var QueryFlag = "N";
                        for (var winItem = 0; winItem < manager.get_windows().length; winItem++) {
                            if ("CLAIMS/CLAIMSMAIN.ASPX" == manager.get_windows()[winItem].get_navigateUrl().split("?")[0]) {
                                //                                                                EntryFlag = "Y";
                                //                                                                manager.get_windows()[winItem].close();

                                if (selectedPage == "ClaimsMain") {
                                    var oWnd = manager.get_windows()[winItem];
                                    oWnd.show();
                                    oWnd.get_contentFrame().contentWindow.$telerik.$("#rbSearch").click();
                                    oWnd.Maximize();
                                    oWnd.setActive(true);
                                    break;
                                }
                            }
                            else if ("CLAIMS/CLAIMSQUERY.ASPX" == manager.get_windows()[winItem].get_navigateUrl().split("?")[0]) {
                                if (selectedPage == "ClaimQuery") {
                                    var oWnd = manager.get_windows()[winItem];
                                    oWnd.Maximize();
                                    oWnd.setActive(true);
                                    break;
                                }
                            }
                        }
                    }
                    //                    if (EntryFlag == "Y") {
                    //                        $get("contentDiv").style.height = browserWinHeight - 52 + "px";
                    //                        openNewWindow("CLAIMS/CLAIMSMAIN.ASPX", "Claims", null);
                    //                                        };
                }
            }

            function CheckWindowOpen(itemUrl, parameter) {
                if (manager.get_windows().length > 0) {
                    for (var winItem = 0; winItem < manager.get_windows().length; winItem++) {
                        if (itemUrl.split("?")[0].toUpperCase() == manager.get_windows()[winItem].get_navigateUrl().split("?")[0].toUpperCase()) {
                            if (itemUrl.split("?")[0] == "Claims/ClaimsEntry.aspx") {
                                alert("Please close claims entry form already opened");
                                return "already_exist";
                            }
                            else if (itemUrl.split("?")[0] == "CLAIMS/CLAIMSQUERY.ASPX") {  // Added by Malathy on - 26-Dec-2016 To Refersh Claim Query Screen 
                                var oWnd = manager.get_windows()[winItem];
                                oWnd.show();

                                oWnd.get_contentFrame().contentWindow.RefreshGrid(parameter);
                                oWnd.Maximize();
                                oWnd.setActive(true);
                                return "already_exist";
                            }
                            else if (itemUrl.split("?")[0] == "Enroll/Enrollment.aspx") {   // Added by Karthik on 12-27-2016
                                var oWnd = manager.get_windows()[winItem];
                                if (oWnd.get_title() == "View Enrollment") {
                                    oWnd.show();
                                    oWnd.get_contentFrame().contentWindow.ucPartySearchReturn(itemUrl.split("=")[2], '', '', '');
                                    oWnd.Maximize();
                                    oWnd.setActive(true);
                                    return "already_exist";
                                }
                            }
                            else if (itemUrl.split("?")[0] == "MAILROOM/CREATECHECKBATCH.ASPX") {
                                var oWnd = manager.get_windows()[winItem];
                                oWnd.set_navigateUrl(itemUrl);
                                oWnd.show();
                                oWnd.get_contentFrame().contentWindow.RefreshCreateChkBatch(parameter);
                                oWnd.Maximize();
                                oWnd.setActive(true);
                                return "already_exist";

                            }
                            else if (itemUrl.split("?")[0] == "MAILROOM/PRINTCHECKSANDEOBS.ASPX") {
                                var oWnd = manager.get_windows()[winItem];
                                oWnd.set_navigateUrl(itemUrl);
                                oWnd.show();
                                oWnd.get_contentFrame().contentWindow.RefreshPrintChkandEOB(parameter);
                                oWnd.Maximize();
                                oWnd.setActive(true);
                                return "already_exist";

                            }
                            else {
                                manager.get_windows()[winItem].close();
                                //                                alert("Please close claim query form already opened");
                                return "already_exist";
                            }
                        }
                    }
                }
            }

            function AddNewMenuItem(itemText, itemValue) {
                var menuItem = new Telerik.Web.UI.RadMenuItem();
                var DuplicateFlag = '';
                menuItem.set_text(itemText);
                menuItem.set_value(itemValue);
                menu.trackChanges();

                for (var i = 0; i < winList.length; i++) {
                    if (winList[i] != null) {
                        if (winList[i].get_title() == itemText) {
                            menuList[i] = menuItem;
                        }
                    }
                }
                menu.commitChanges();
            }


            function OnClientAutoSizeEnd(oWnd) {

                var bounds = oWnd.getWindowBounds();

                var ht = bounds.height;
                var bt = bounds.width;
                var hx = bounds.x;
                var hy = bounds.y;

                if (ht > 600) {
                    oWnd.set_height(browserWinHeight + "px");
                    oWnd.set_width(browserWinWidth + "px");
                    oWnd.set_left(15 + "px");
                }
            }


            function reorder_menu(ord_num) {
                var istep;
                for (var i = ord_num; i < winList.length - 1; i++) {
                    istep = i + 1;
                    winList[i] = winList[istep];
                    menuList[i] = menuList[istep];
                }
                var n = winList.length - 1;
                winList[n] = null;
                menuList[n] = null;
            }

            window.onresize = function () {
                ResizeWindow()

                var menu = $find("<%= rmBKstgMDI.ClientID %>");
                menu.repaint();

                document.getElementById("RestrictionZone").style.width = browserWinWidth - 30 + "px";
                $get("contentDiv").style.height = browserWinHeight - 52 + "px";
                document.getElementById("RestrictionZone").style.height = parseInt(document.getElementById("contentDiv").style.height.split("p")[0]) - 30 + "px";
                document.getElementById("<%=rtsBKstgMDI.ClientID %>").style.top = parseInt(document.getElementById("contentDiv").style.height.split("p")[0]) + 28 + "px";
                for (var i = 0; i < winList.length; i++) {
                    if (winList[i] != null) {
                        winList[i].set_width(document.getElementById("RestrictionZone").style.width);
                        winList[i].set_height(document.getElementById("RestrictionZone").style.height);
                        // sender.set_top(60 + "px");
                        winList[i].set_left(browserWinWidth / 4 + "px");
                    }
                }

            }

            function CheckMailRoomWindow(itemUrl, ContextID) {
                var rmBKstgMDI = $find("<%= rmBKstgMDI.ClientID %>");

                if (rmBKstgMDI != null) {
                    var MenuItem = rmBKstgMDI.findItemByValue(itemUrl.split("?")[0]);
                    MenuItem.click();

                }
            }

            //Saravanan Thangaraj Added
            function GetRadWindow() {
                var oWindow = null;
                if (window.radWindow) oWindow = window.radWindow; //Will work in Moz in all cases, including clasic dialog
                else if (window.frameElement.radWindow) oWindow = window.frameElement.radWindow; //IE (and Moz az well)            
                return oWindow;
            }     
        </script>
    </telerik:RadScriptBlock>
    <asp:HiddenField runat="server" ID="hfAttId" Value="" />
    <asp:Button ID="btnHelp" runat="server" Style="display: none" />
    <asp:ListBox ID="lbAttLst" runat="server" Style="display: none" />
    <telerik:RadListBox ID="rlbAttLst" runat="server" Style="display: none" />
</asp:Content>
