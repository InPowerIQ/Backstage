<%@ Page Language="VB" AutoEventWireup="false" CodeFile="DatalysCodes.aspx.vb" Inherits="ADS_DatalysCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCarrierPayment" runat="server" EnablePageMethods="true">
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSelParty" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampGeneralLists" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tbTabControl">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tbTabControl" LoadingPanelID="ralpSelParty" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPayroll" runat="server">
            <script language="javascript" type="text/javascript">

                var AllowRowSelect = 'Y';
                var SelectedIndex;
                var browserWinHeight;
                var browserWinWidth;
                var rgScrollPos;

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

                function pageLoad() {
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
                    browserWinHeight = (browserWinHeight - 280);
                    document.getElementById("<%= hfBrowHt.ClientID %>").value = browserWinHeight;

                    var tabStrip = $find("<%= rtsDataLists.ClientID %>");
                    if (tabStrip != null) {
                        if (tabStrip.get_selectedTab().get_text() == "Activities") {
                            rgActivities_OnGridCreated($find("<%= rgActivities.ClientID %>"), '');

                        }
                    }
                }

                function rgInjuryMechanisms_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%=hfSaveChanges.ClientID %>").value == "General") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                        if (document.getElementById("<%=hfSaveChanges.ClientID %>").value == "Specific") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y";
                            args.set_cancel(true);
                        }
                    }
                }


                function rgInjuryMechanisms_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgInjuryMechanisms_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {

                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "General") {
                            alert("Please save or cancel  Sports changes");
                            args.set_cancel(true);
                        }

                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Specific") {
                            alert("Please save or cancel Position changes");
                            args.set_cancel(true);
                        }
                    }

                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgInjuryMechanisms")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgInjuryMech_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {

                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "General") {
                            alert("Please save or cancel  Sports changes");
                            args.set_cancel(true);
                        }

                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Specific") {
                            alert("Please save or cancel Position changes");
                            args.set_cancel(true);
                        }
                    }

                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgInjMech")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgLocations_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgLocations.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 1.0;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgLocations.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgLocations.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgLocations.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgActivities_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgActivities.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 1.0;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgActivities.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgActivities.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgActivities.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgInjuryMechanisms_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgInjuryMechanisms.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.4;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgInjuryMechanisms.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {

                            scrollArea.style.height = provdecidedHt + "px";
                        }
                        if ($find("<%= rgInjuryMechanisms.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgInjuryMechanisms.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgResolutions_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgResolutions.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 1.0;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgResolutions.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgResolutions.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgResolutions.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgOutcomes_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgOutcomes.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.8;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgOutcomes.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgOutcomes.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgOutcomes.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgConcussion_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgConcussion.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 1.0;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgConcussion.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgConcussion.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgConcussion.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgPositions_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgPositions.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 1.0;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPositions.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgPositions.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgPositions.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgSegevents_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgSegevents.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 1.0;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgSegevents.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgSegevents.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgSegevents.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgInjMech_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgInjMech.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.4;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgInjMech.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {

                            scrollArea.style.height = provdecidedHt + "px";
                        }
                        if ($find("<%= rgInjMech.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgInjMech.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }


                function rbFind_OnClientClicked(sender) {
                    $find("<%= rtbDatalysCode.ClientID %>").set_value("");
                    $find("<%= rtbDatalysDesc.ClientID %>").set_value("");
                    $find("<%= rwDatalysFind.ClientID %>").show();
                    EmptyGrid();
                    return false;
                }


                function EmptyGrid() {
                    var rgDatalysFind = $find("<%= rgDatalysFind.ClientID %>").get_masterTableView();
                    rgDatalysFind.set_virtualItemCount(0);
                    rgDatalysFind.set_dataSource(new Array());
                    rgDatalysFind.dataBind();
                    rgDatalysFind.clearSelectedItems();
                    $find("<%= rgDatalysFind.ClientID %>").get_element().style.height = "85px";
                    $find("<%= rgDatalysFind.ClientID %>").repaint();
                    $find("<%= rwDatalysFind.ClientID %>").set_height(document.getElementById("<%= tblViewStudents.ClientID %>").clientHeight + 55 + "px");
                    $find("<%= rtbDatalysCode.ClientID %>").focus();
                }

                function rtbDatalysFind_OnClientClicked(sender, args) {
                    BindPortalUserGrid();

                }


                function BindPortalUserGrid() {
                    $find("<%= ralpSelParty.ClientID %>").show("<%= rgDatalysFind.ClientID %>");
                    var code = "";
                    var desc = "";

                    var masterTableView = $find("<%= rgDatalysFind.ClientID %>").get_masterTableView()

                    if ($find("<%= rtbDatalysCode.ClientID %>").get_value() != "") {
                        code = $find("<%= rtbDatalysCode.ClientID %>").get_value();
                    }
                    if ($find("<%= rtbDatalysDesc.ClientID %>").get_value() != "") {
                        desc = $find("<%= rtbDatalysDesc.ClientID %>").get_value();
                    }

                    PageMethods.GetDatalysFindList(masterTableView.get_sortExpressions().toString(), code, desc, GetPortalUserListSuccess, GetPortalUserListFailure);
                }

                function GetPortalUserListFailure(result) {
                    $find("<%= ralpSelParty.ClientID %>").hide("<%= rgDatalysFind.ClientID %>");
                    alert("Problem in getting Datalys Codes list. Please contact administrator.");
                }

                function GetPortalUserListSuccess(portaluserlist) {
                    var rgDatalysFind = $find("<%= rgDatalysFind.ClientID %>").get_masterTableView();
                    if (portaluserlist.length > 0) {
                        if (portaluserlist[0].ErrMsg == "SUCCESS") {
                            rgDatalysFind.set_virtualItemCount(portaluserlist[0].RowCount);
                            rgDatalysFind.set_dataSource(portaluserlist)
                            rgDatalysFind.dataBind();

                            //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                            var grid = $find("<%= rgDatalysFind.ClientID %>");
                            var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                            for (var i = 0; i < altRow.length; i++) {
                                altRow[i].style.background = "#E0E0E0";
                            }

                            if ($find("<%= rgDatalysFind.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {
                                $find("<%= rgDatalysFind.ClientID %>").get_element().style.height = "85px";
                                $find("<%= rgDatalysFind.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgDatalysFind.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {
                                $find("<%= rgDatalysFind.ClientID %>").get_element().style.height = "400px";
                                $find("<%= rgDatalysFind.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgDatalysFind.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {
                                $find("<%= rgDatalysFind.ClientID %>").get_element().style.height = $find("<%= rgDatalysFind.ClientID %>").get_masterTableView().get_element().clientHeight + 70 + "px";
                                $find("<%= rgDatalysFind.ClientID %>").repaint();
                            }
                        }
                        else {
                            alert(portaluserlist[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }

                    $find("<%= rwDatalysFind.ClientID %>").set_height(document.getElementById("<%= tblViewStudents.ClientID %>").clientHeight + 50 + "px");
                    $find("<%= rwDatalysFind.ClientID %>").set_width(document.getElementById("<%= rgDatalysFind.ClientID %>").clientWidth + 55 + "px");
                    $find("<%= ralpSelParty.ClientID %>").hide("<%= rgDatalysFind.ClientID %>");
                    return false
                }

                function SelDataCode(sender, args) {
                    $find("<%= rwDatalysFind.ClientID %>").close();
                    Return(args.get_item().get_dataItem()["sportid"]);
                }


                function Return(sportid) {
                    document.getElementById("<%= hfDatalysFind.ClientID %>").value = sportid;

                    document.getElementById("<%= btnGrpSelect.ClientID %>").click();
                }

                function rgDatalysFind_OnCommand(sender, args) {
                    if (args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize") {
                        BindPortalUserGrid();
                        args.set_cancel(true);
                    }
                }


                function AddLocationRecordButton_OnClientClick(sender) {

                    if (document.getElementById("<%= hfDatalysFind.ClientID %>").value == "0") {
                        alert("Please select a Datalys Code");
                        return false;
                    }
                }


                function AddSegeventsRecordButton_OnClientClick(sender) {

                    if (document.getElementById("<%= hfDatalysFind.ClientID %>").value == "0") {
                        alert("Please select a Datalys Code");
                        return false;
                    }
                }

                function AddAthleticTrainerRecordButton_OnClientClick(sender) {

                    if (document.getElementById("<%= hfDatalysFind.ClientID %>").value == "0") {
                        alert("Please select a Datalys Code");
                        return false;
                    }
                }

                function AddInjMech_OnClientClick(sender) {
                    if (document.getElementById("<%= hfDatalysFind.ClientID %>").value == "0") {
                        alert("Please select a Datalys Code");
                        return false;
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "General") {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Specific") {
                        alert("Please save or cancel the changes");
                        return false;
                    }

                }

                function AddPositionsRecordButton_OnClientClick(sender) {
                    if (document.getElementById("<%= hfDatalysFind.ClientID %>").value == "0") {
                        alert("Please select a Datalys Code");
                        return false;
                    }

                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rgInjMech_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgInjMech_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tbTabControl" runat="server" width="80%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadPanelBar ID="rpbGroups" runat="server" Width="100%">
                        <Items>
                            <telerik:RadPanelItem runat="server" Text="Datalys Codes" Font-Bold="true" ChildGroupCssClass="splitterItem"
                                PostBack="false" Expanded="true" Value="rpiGroups">
                                <ContentTemplate>
                                    <table>
                                        <tr>
                                            <td align="center" style="width: 5%" height="35px">
                                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Search Sports" OnClientClick="return rbFind_OnClientClicked(this);" />
                                            </td>
                                            <td align="center" style="width: 5%; white-space: nowrap">
                                                <asp:Label ID="lblDataCode" runat="server" Text="Datalys Code"></asp:Label>
                                            </td>
                                            <td style="width: 15%">
                                                <telerik:RadTextBox ID="rtbDataCode" runat="server" ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 5%">
                                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                            </td>
                                            <td style="width: 20%">
                                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="320PX">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </ContentTemplate>
                            </telerik:RadPanelItem>
                        </Items>
                    </telerik:RadPanelBar>
                    <asp:HiddenField ID="hfDatalysFind" runat="server" Value="0" />
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow runat="server" ID="rwDatalysFind" Title="Select Sport" VisibleStatusbar="false"
                        Width="590px" Height="220px" Modal="true" EnableShadow="true" Opacity="100" DestroyOnClose="true"
                        Behaviors="Move,Close" KeepInScreenBounds="true" AutoSize="true" CssClass="AutoHeight">
                        <ContentTemplate>
                            <table id="tblViewStudents" runat="server" width="550px">
                                <tr>
                                    <td>
                                        <asp:Label ID="lblDSCode" runat="server" Text="Datalys Code"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbDatalysCode" runat="server" Width="125px" TabIndex="1">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblDatalysDesc" runat="server" Text="Description"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbDatalysDesc" runat="server" Width="125px" TabIndex="2">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4" align="center">
                                        <telerik:RadButton ID="rtbDatalysFind" runat="server" Text="Find" AutoPostBack="false"
                                            OnClientClicked="rtbDatalysFind_OnClientClicked" TabIndex="5">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4">
                                        <telerik:RadGrid ID="rgDatalysFind" runat="server" EnableViewState="true" Width="100%"
                                            AllowPaging="false" GridLines="None">
                                            <ClientSettings ClientEvents-OnCommand="rgDatalysFind_OnCommand" Selecting-AllowRowSelect="true"
                                                Scrolling-AllowScroll="true" ClientEvents-OnRowSelected="SelDataCode" Scrolling-UseStaticHeaders="true">
                                            </ClientSettings>
                                            <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                CommandItemDisplay="None">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No records to display.</center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center"
                                                        ItemStyle-VerticalAlign="Top">
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn HeaderText="Datalys Code" DataField="DataCode" SortExpression="DataCode"
                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                        ItemStyle-Width="70px" HeaderStyle-Width="70px" ItemStyle-HorizontalAlign="Left">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Description" DataField="DataDesc" SortExpression="DataDesc"
                                                        HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                        ItemStyle-Width="135px" HeaderStyle-Width="135px" ItemStyle-HorizontalAlign="left">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn UniqueName="sportid" Visible="false" DataField="sportid">
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsDataLists" runat="server" MultiPageID="rmpDatalysCode"
                        SelectedIndex="0" AutoPostBack="True" ResolvedRenderMode="Classic">
                        <Tabs>
                            <telerik:RadTab Text="Activities" runat="server" PageViewID="rpvActivities">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Locations" runat="server" PageViewID="rpvLocations">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Segevents" runat="server" PageViewID="rpvSegevents">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Positions" runat="server" PageViewID="rpvPositions">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Injury Mechanisms" runat="server" PageViewID="rpvInjuryMechanisms">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Concussion Questions" runat="server" PageViewID="rpvConcussion">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Concussion Resolutions" runat="server" PageViewID="rpvResolutions">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Outcomes" runat="server" PageViewID="rpvOutcomes">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadMultiPage ID="rmpDatalysCode" runat="server" Width="100%" SelectedIndex="0"
                        RenderSelectedPageOnly="true">
                        <telerik:RadPageView ID="rpvActivities" runat="server">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgActivities" runat="server" DataSourceID="edsActivities" AutoGenerateColumns="false"
                                            Width="70%" AllowAutomaticInserts="True" AllowAutomaticDeletes="True" AllowAutomaticUpdates="True"
                                            AllowFilteringByColumn="false" AllowSorting="True">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgActivities_OnGridCreated" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="True" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgActivities" />
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="DAT_ACT_ID" DataSourceID="edsActivities"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace" Width="100%">
                                                <CommandItemSettings AddNewRecordText="Add Activities" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Activity" ImageUrl="~/Picture/AddRecord.gif"
                                                                    CommandName="InitInsert" OnClientClick="return AddAthleticTrainerRecordButton_OnClientClick(this); " />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddAthletic" runat="server" Text="Add Activity" CommandName="InitInsert"
                                                                    ToolTip="Add Activity" SkinID="NoBold" OnClientClick="return AddAthleticTrainerRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkAthleticClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkAthleticShowHideFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" Visible="true">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save" UpdateText="Update">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="ACTIVITY_CODE" FilterControlAltText="Filter ACTIVITY_CODE column"
                                                        CurrentFilterFunction="EqualTo" HeaderText="Code" UniqueName="ACTIVITY_CODE"
                                                        SortExpression="ACTIVITY_CODE" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbActvityCode" MaxLength="10" Width="80%" SkinID="NoBold"
                                                                NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                TabIndex="1" runat="server" Text='<%# Bind("ACTIVITY_CODE") %>'>
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblCodeStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvActvityCode" runat="server" ControlToValidate="rntbActvityCode"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Code" ForeColor="Red" ValidationGroup="vgActivities"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblOutCode" SkinID="NoBold" runat="server" Text='<%# Eval("ACTIVITY_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" Width="25%" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="25%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ACTIVITY_DESC" FilterControlAltText="Filter ACTIVITY_DESC column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Description" SortExpression="ACTIVITY_DESC"
                                                        UniqueName="ACTIVITY_DESC" FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbActivities" MaxLength="60" Width="60%" SkinID="NoBold"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("ACTIVITY_DESC") %>'
                                                                TabIndex="2">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblMandActivities" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvActivities" runat="server" ControlToValidate="rtbActivities"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Description" ForeColor="Red"
                                                                ValidationGroup="vgActivities"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblIDescription" runat="server" SkinID="NoBold" Text='<%# Eval("ACTIVITY_DESC") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="35%" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="35%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                        FilterControlWidth="40%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                        HeaderText="Disp?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbActivityDispFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbActivityDispFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbActivity" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbActivityDispFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                                            <asp:CheckBox ID="CHKDatalysAct" runat="server" TabIndex="3" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysAct" runat="server" Checked="true" TabIndex="3" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysAct" runat="server" Enabled="False" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Activitiy Code - {0}?"
                                                        ConfirmTextFields="ACTIVITY_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                    <td>
                                        <asp:EntityDataSource ID="edsActivities" runat="server" DefaultContainerName="DatalysCodeEntities"
                                            EnableFlattening="False" EnableDelete="True" EnableInsert="true" EnableUpdate="true"
                                            OrderBy="it.ACTIVITY_CODE" EntitySetName="DATALYS_ACTIVITIES">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="hfDatalysFind" PropertyName="Value" Name="SPORT_ID"
                                                    DbType="Int32" />
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:ControlParameter ControlID="hfDatalysFind" PropertyName="Value" Name="SPORT_ID"
                                                    DbType="Int32" />
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvLocations" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgLocations" runat="server" DataSourceID="edsDataLocations"
                                            AutoGenerateColumns="false" AllowAutomaticInserts="True" AllowAutomaticDeletes="True"
                                            AllowAutomaticUpdates="True" Width="70%" AllowFilteringByColumn="false" AllowSorting="True">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgLocations_OnGridCreated" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="True" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgLocations" />
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="DAT_LOC_ID" DataSourceID="edsDataLocations"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace" Width="100%"
                                                CommandItemSettings-AddNewRecordText="Add Location">
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Location" ImageUrl="~/Picture/AddRecord.gif"
                                                                    CommandName="InitInsert" OnClientClick="return AddLocationRecordButton_OnClientClick(this); " />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddLocation" runat="server" Text="Add Location" CommandName="InitInsert"
                                                                    ToolTip="Add Location" SkinID="NoBold" OnClientClick="return AddLocationRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkAddLocationClearFilter" runat="server" Text="Clear Filter"
                                                                    CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkAddLocationShowHideFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" Visible="true">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="left" width="5%" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save" UpdateText="Update">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="LOCATION_CODE" FilterControlAltText="Filter LOCATION_CODE column"
                                                        CurrentFilterFunction="EqualTo" HeaderText="Code" UniqueName="LOCATION_CODE"
                                                        SortExpression="LOCATION_CODE" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbSportLocCode" MaxLength="10" Width="80%" SkinID="NoBold"
                                                                NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                runat="server" Text='<%# Bind("LOCATION_CODE") %>' TabIndex="1">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblCodeStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvSportLocCode" runat="server" ControlToValidate="rntbSportLocCode"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Code" ForeColor="Red" ValidationGroup="vgLocations"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblLocCode" SkinID="NoBold" runat="server" Text='<%# Eval("LOCATION_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" Width="25%" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="25%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="LOCATION_DESC" FilterControlAltText="Filter LOCATION_DESC column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Description" SortExpression="LOCATION_DESC"
                                                        UniqueName="LOCATION_DESC" FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbLocations" MaxLength="60" Width="60%" SkinID="NoBold"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("LOCATION_DESC") %>'
                                                                TabIndex="2">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblMandLocation" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvActivities" runat="server" ControlToValidate="rtbLocations"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Description" ForeColor="Red"
                                                                ValidationGroup="vgLocations"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblLocDescription" runat="server" SkinID="NoBold" Text='<%# Eval("LOCATION_DESC") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="35%" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="35%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                        FilterControlWidth="40%" CurrentFilterFunction="StartsWith" HeaderText="Disp?"
                                                        SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" AutoPostBackOnFilter="true">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbLocationDispFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbLocationDispFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbLocation" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbLocationDispFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                                            <asp:CheckBox ID="CHKDatalysLoc" runat="server" TabIndex="3" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysLoc" runat="server" Checked="true" TabIndex="3" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysLoc" runat="server" Enabled="False" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Location Code - {0}?"
                                                        ConfirmTextFields="LOCATION_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                    <td>
                                        <asp:EntityDataSource ID="edsDataLocations" runat="server" DefaultContainerName="DatalysCodeEntities"
                                            EnableFlattening="False" EnableDelete="True" EnableInsert="true" EnableUpdate="true"
                                            EntitySetName="DATALYS_LOCATIONS" OrderBy="it.location_code">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="hfDatalysFind" PropertyName="Value" Name="SPORT_ID"
                                                    DbType="Int32" />
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:ControlParameter ControlID="hfDatalysFind" PropertyName="Value" Name="SPORT_ID"
                                                    DbType="Int32" />
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvSegevents" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgSegevents" runat="server" DataSourceID="edsDataSegevents"
                                            AutoGenerateColumns="false" AllowAutomaticInserts="True" AllowAutomaticDeletes="True"
                                            AllowAutomaticUpdates="True" Width="70%" AllowFilteringByColumn="false" AllowSorting="True">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgSegevents_OnGridCreated" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="True" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgDataSegevents" />
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="DAT_SEG_ID" DataSourceID="edsDataSegevents"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace" Width="100%">
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Segevent" ImageUrl="~/Picture/AddRecord.gif"
                                                                    CommandName="InitInsert" OnClientClick="return AddSegeventsRecordButton_OnClientClick(this); " />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkSegevents" runat="server" Text="Add Segevent" CommandName="InitInsert"
                                                                    ToolTip="Add Segevent" SkinID="NoBold" OnClientClick="return AddSegeventsRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkSegeventsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkSegeventsShowHideFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" Visible="true">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save" UpdateText="Update">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="SEGEVENT_CODE" FilterControlAltText="Filter SEGEVENT_CODE column"
                                                        CurrentFilterFunction="EqualTo" HeaderText="Code" UniqueName="SEGEVENT_CODE"
                                                        SortExpression="SEGEVENT_CODE" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbSportSegCode" MaxLength="10" Width="80%" SkinID="NoBold"
                                                                NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                runat="server" Text='<%# Bind("SEGEVENT_CODE") %>' TabIndex="1">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblCodeStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvSportSegCode" runat="server" ControlToValidate="rntbSportSegCode"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Code" ForeColor="Red" ValidationGroup="vgDataSegevents"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSegCode" SkinID="NoBold" runat="server" Text='<%# Eval("SEGEVENT_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" Width="25%" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="25%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEGEVENT_DESC" FilterControlAltText="Filter SEGEVENT_DESC column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Description" SortExpression="SEGEVENT_DESC"
                                                        UniqueName="SEGEVENT_DESC" FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSegevents" MaxLength="60" Width="60%" SkinID="NoBold"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("SEGEVENT_DESC") %>'
                                                                TabIndex="2">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblMandLocation" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvSegevents" runat="server" ControlToValidate="rtbSegevents"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Description" ForeColor="Red"
                                                                ValidationGroup="vgDataSegevents"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSegDescription" runat="server" SkinID="NoBold" Text='<%# Eval("SEGEVENT_DESC") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="35%" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="35%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Disp?"
                                                        FilterControlWidth="40%" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbSegeventDispFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbSegeventDispFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbSegevent" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbSegeventDispFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                                            <asp:CheckBox ID="CHKDatalySegevents" runat="server" TabIndex="3" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalySegevents" runat="server" Checked="true" TabIndex="3" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalySegevents" runat="server" Enabled="False" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Segevent Code - {0}?"
                                                        ConfirmTextFields="SEGEVENT_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                    <td>
                                        <asp:EntityDataSource ID="edsDataSegevents" runat="server" DefaultContainerName="DatalysCodeEntities"
                                            EnableFlattening="False" EnableDelete="True" EnableInsert="true" EnableUpdate="true"
                                            EntitySetName="DATALYS_SEGEVENTS" OrderBy="it.SEGEVENT_CODE">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="hfDatalysFind" PropertyName="Value" Name="SPORT_ID"
                                                    DbType="Int32" />
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:ControlParameter ControlID="hfDatalysFind" PropertyName="Value" Name="SPORT_ID"
                                                    DbType="Int32" />
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvPositions" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgPositions" runat="server" DataSourceID="edsDataPositions"
                                            AutoGenerateColumns="false" AllowAutomaticInserts="True" AllowAutomaticDeletes="True"
                                            AllowAutomaticUpdates="True" Width="70%" AllowFilteringByColumn="false" AllowSorting="True">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgPositions_OnGridCreated" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="True" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="VgDataPositions" />
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="DAT_POS_ID" DataSourceID="edsDataPositions"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace" Width="100%">
                                                <CommandItemSettings AddNewRecordText="Add Positions" RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Position" ImageUrl="~/Picture/AddRecord.gif"
                                                                    OnClientClick="return AddPositionsRecordButton_OnClientClick(this);" CommandName="InitInsert" />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkAddPositions" runat="server" Text="Add Position" ToolTip="Add Position"
                                                                    CommandName="InitInsert" OnClientClick="return AddPositionsRecordButton_OnClientClick(this);"
                                                                    SkinID="NoBold">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkAddPositionsClearFilter" runat="server" Text="Clear Filter"
                                                                    CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkAddPositionsShowHideFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" Visible="true">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save" UpdateText="Update">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="POSITION_CODE" FilterControlAltText="Filter POSITION_CODE column"
                                                        CurrentFilterFunction="EqualTo" HeaderText="Code" UniqueName="POSITION_CODE"
                                                        SortExpression="POSITION_CODE" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbSportPosCode" MaxLength="10" Width="80%" SkinID="NoBold"
                                                                NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                runat="server" Text='<%# Bind("POSITION_CODE") %>' TabIndex="1">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblCodePosStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvSportPosCode" runat="server" ControlToValidate="rntbSportPosCode"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Code" ForeColor="Red" ValidationGroup="VgDataPositions"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPosCode" SkinID="NoBold" runat="server" Text='<%# Eval("POSITION_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" Width="25%" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="25%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="POSITION_DESC" FilterControlAltText="Filter POSITION_DESC column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Description" SortExpression="POSITION_DESC"
                                                        UniqueName="POSITION_DESC" FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbPositions" MaxLength="60" Width="60%" SkinID="NoBold"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("POSITION_DESC") %>'
                                                                TabIndex="2">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblMandLocation" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvPositions" runat="server" ControlToValidate="rtbPositions"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Description" ForeColor="Red"
                                                                ValidationGroup="VgDataPositions"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPosDescription" runat="server" SkinID="NoBold" Text='<%# Eval("POSITION_DESC") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="35%" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="35%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Disp?"
                                                        SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" FilterControlWidth="40%">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbPositionDispFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbPositionDispFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbPosition" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbPositionDispFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                                            <asp:CheckBox ID="CHKDatalysPosition" runat="server" TabIndex="3" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysPosition" runat="server" Checked="true" TabIndex="3" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysPosition" runat="server" Enabled="False" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Positions Code - {0}?"
                                                        ConfirmTextFields="POSITION_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                    <td>
                                        <asp:EntityDataSource ID="edsDataPositions" runat="server" DefaultContainerName="DatalysCodeEntities"
                                            EnableFlattening="False" EnableDelete="True" EnableInsert="true" EnableUpdate="true"
                                            EntitySetName="DATALYS_POSITIONS" OrderBy="it.POSITION_CODE">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="hfDatalysFind" PropertyName="Value" Name="SPORT_ID"
                                                    DbType="Int32" />
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:ControlParameter ControlID="hfDatalysFind" PropertyName="Value" Name="SPORT_ID"
                                                    DbType="Int32" />
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvInjuryMechanisms" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgInjuryMechanisms" runat="server" DataSourceID="edsDatalysInjury"
                                            Width="70%" AutoGenerateColumns="false" AllowAutomaticInserts="True" AllowAutomaticDeletes="True"
                                            AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgInjuryMechanisms_OnGridCreated" OnCommand="rgInjuryMechanisms_OnCommand"
                                                    OnRowClick="rgInjuryMechanisms_OnRowClick" OnRowSelecting="rgInjuryMechanisms_OnRowSelecting" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgInjuryMechanisms" />
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="DAT_INJ_MEC_ID" DataSourceID="edsDatalysInjury"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace" Width="100%">
                                                <CommandItemSettings AddNewRecordText="Add Injury Mechanisms[General]" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Injury Mechanism[General]"
                                                                    ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddInjMech_OnClientClick(this); " />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkAddinjmech" runat="server" Text="Add Injury Mechanism[General]"
                                                                    ToolTip="Add Injury Mechanism[General]" CommandName="InitInsert" OnClientClick="return AddInjMech_OnClientClick(this); "
                                                                    SkinID="NoBold">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkInjuryClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkInjuryShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    Visible="true">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save" UpdateText="Update">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="DATALYS_INJ_MEC_CODE" FilterControlAltText="Filter DATALYS_INJ_MEC_CODE column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Code" UniqueName="DATALYS_INJ_MEC_CODE"
                                                        SortExpression="DATALYS_INJ_MEC_CODE" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbInjCode" MaxLength="10" Width="80%" SkinID="NoBold" runat="server"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("DATALYS_INJ_MEC_CODE") %>'
                                                                TabIndex="1">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblmandInjMech" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvSportPosCode" runat="server" ControlToValidate="rtbInjCode"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Code" ForeColor="Red" ValidationGroup="vgInjuryMechanisms"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInjCode" SkinID="NoBold" runat="server" Text='<%# Eval("DATALYS_INJ_MEC_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" Width="25%" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="25%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DATALYS_INJ_MEC_DESC" FilterControlAltText="Filter DATALYS_INJ_MEC_DESC column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Description" SortExpression="DATALYS_INJ_MEC_DESC"
                                                        UniqueName="DATALYS_INJ_MEC_DESC" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSports" MaxLength="60" Width="60%" SkinID="NoBold" runat="server"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("DATALYS_INJ_MEC_DESC") %>'
                                                                TabIndex="2">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblmandInj" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvSports" runat="server" ControlToValidate="rtbSports"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Description" ForeColor="Red"
                                                                ValidationGroup="vgInjuryMechanisms"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSports" runat="server" SkinID="NoBold" Text='<%# Eval("DATALYS_INJ_MEC_DESC") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="35%" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="35%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Disp?"
                                                        SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" FilterControlWidth="40%">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbInjuryGeneralDispFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbInjuryGeneralDispFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbInjuryGeneral" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbInjuryGeneralDispFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                                            <asp:CheckBox ID="cbInjDisplay" runat="server" TabIndex="3" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="cbInjDisplay" runat="server" Checked="true" TabIndex="3" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbInjDisplay" runat="server" Enabled="False" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Injury Mechanisms Code - {0}?"
                                                        ConfirmTextFields="DATALYS_INJ_MEC_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgInjMech" runat="server" DataSourceID="edsDatalysSim" AutoGenerateColumns="false"
                                            Width="70%" AllowAutomaticInserts="True" AllowAutomaticDeletes="True" AllowAutomaticUpdates="True"
                                            AllowFilteringByColumn="false" AllowSorting="True">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgInjMech_OnGridCreated" OnRowSelecting="rgInjuryMechanisms_OnRowSelecting"
                                                    OnRowClick="rgInjuryMechanisms_OnRowClick" OnCommand="rgInjuryMech_OnCommand" />
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="45px" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgInjMech" />
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="DAT_SIM_ID" DataSourceID="edsDatalysSim"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace" Width="100%">
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add Injury Mechanism[Specific]" CommandName="InitInsert" OnClientClick="return AddInjMech_OnClientClick(this); " />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddinjmechSpec" runat="server" Text="Add Injury Mechanism[Specific]"
                                                                    ToolTip="Add Injury Mechanism[Specific]" CommandName="InitInsert" OnClientClick="return AddInjMech_OnClientClick(this);"
                                                                    SkinID="NoBold">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkInjuryMechClearFilter" runat="server" Text="Clear Filter"
                                                                    CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkInjuryMechShowHideFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" Visible="true">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save" UpdateText="Update">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="DATALYS_SIM_CODE" FilterControlAltText="Filter DATALYS_SIM_CODE column"
                                                        CurrentFilterFunction="EqualTo" HeaderText="Code" UniqueName="DATALYS_SIM_CODE"
                                                        SortExpression="DATALYS_SIM_CODE" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbSportInjCode" MaxLength="10" Width="60%" SkinID="NoBold"
                                                                NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                runat="server" Text='<%# Bind("DATALYS_SIM_CODE") %>' TabIndex="1">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblCodeDataInjStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvSportInjCode" runat="server" ControlToValidate="rntbSportInjCode"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Code" ForeColor="Red" ValidationGroup="vgInjMech"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCodeDataInj" SkinID="NoBold" runat="server" Text='<%# Eval("DATALYS_SIM_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" Width="15%" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="25%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DATALYS_SIM_DESC" FilterControlAltText="Filter DATALYS_SIM_DESC column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Description" SortExpression="DATALYS_SIM_DESC"
                                                        UniqueName="DATALYS_SIM_DESC" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbInjSpecdesc" MaxLength="60" Width="80%" SkinID="NoBold"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("DATALYS_SIM_DESC") %>'
                                                                TabIndex="2">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvInjSpecdesc" runat="server" ControlToValidate="rtbInjSpecdesc"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Description" ForeColor="Red"
                                                                ValidationGroup="vgInjMech"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPositionErrorMsg" runat="server" SkinID="NoBold" Text='<%# Eval("DATALYS_SIM_DESC") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="35%" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="35%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                        FilterControlWidth="40%" CurrentFilterFunction="StartsWith" HeaderText="Disp?"
                                                        SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" AutoPostBackOnFilter="true">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbInjurySpecificDispFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbInjurySpecificDispFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbInjurySpecific" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbInjurySpecificDispFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                                            <asp:CheckBox ID="cbInjSpecDisplay" runat="server" TabIndex="3" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="cbInjSpecDisplay" runat="server" Checked="true" TabIndex="3" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbInjSpecDisplay" runat="server" Enabled="False" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Injury Specific Code - {0}?"
                                                        ConfirmTextFields="DATALYS_SIM_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                    <td align="left">
                                        <asp:EntityDataSource ID="edsDatalysInjury" runat="server" DefaultContainerName="DatalysCodeEntities"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="DATALYS_INJURY_MECHANISMS" OrderBy="it.DATALYS_INJ_MEC_CODE">
                                            <InsertParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                        <asp:EntityDataSource ID="edsDatalysSim" runat="server" DefaultContainerName="DatalysCodeEntities"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="DATALYS_SIM" OrderBy="it.DATALYS_SIM_CODE">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="rgInjuryMechanisms" DbType="Int32" Name="DAT_INJ_MEC_ID"
                                                    PropertyName="SelectedValue" />
                                                <asp:ControlParameter ControlID="hfDatalysFind" PropertyName="Value" Name="SPORT_ID"
                                                    DbType="Int32" />
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:ControlParameter ControlID="rgInjuryMechanisms" DbType="Int32" Name="DAT_INJ_MEC_ID"
                                                    PropertyName="SelectedValue" />
                                                <asp:ControlParameter ControlID="hfDatalysFind" PropertyName="Value" Name="SPORT_ID"
                                                    DbType="Int32" />
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvConcussion" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgConcussion" runat="server" AutoGenerateColumns="false" Width="70%"
                                            DataSourceID="edsConcussions" AllowAutomaticInserts="True" AllowAutomaticDeletes="True"
                                            AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgConcussion_OnGridCreated" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgConcussion" />
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="DAT_CONC_QUES_ID" CommandItemDisplay="Top"
                                                AllowMultiColumnSorting="true" DataSourceID="edsConcussions" EditMode="InPlace"
                                                Width="100%">
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Concussion Question"
                                                                    ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkAddConcussion" runat="server" Text="Add Concussion Question"
                                                                    ToolTip="Add Concussion Question" CommandName="InitInsert" SkinID="NoBold">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkConClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkConShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    Visible="true">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save" UpdateText="Update">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="9%"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="9%" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="CONC_CODE" FilterControlAltText="Filter CONC_CODE column"
                                                        SortExpression="CONC_CODE" CurrentFilterFunction="StartsWith" HeaderText="Code"
                                                        UniqueName="CONC_CODE" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <InsertItemTemplate>
                                                            <telerik:RadTextBox ID="rtbconCode" MaxLength="30" Width="80%" SkinID="NoBold" runat="server"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("CONC_CODE") %>' TabIndex="1">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblEDispSeqStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvconCode" runat="server" ControlToValidate="rtbconCode"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Code" ForeColor="Red" ValidationGroup="vgConcussion"></asp:RequiredFieldValidator>
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblCode" SkinID="NoBold" runat="server" Text='<%# Eval("CONC_CODE") %>'></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCode" SkinID="NoBold" runat="server" Text='<%# Eval("CONC_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" Width="30%" VerticalAlign="Top" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="30%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Question" SortExpression="DESCRIPTION"
                                                        UniqueName="DESCRIPTION" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbConDesription" MaxLength="60" Width="80%" SkinID="NoBold"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                TabIndex="2">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblDescStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvConDesription" runat="server" ControlToValidate="rtbConDesription"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Question" ForeColor="Red" ValidationGroup="vgConcussion"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblIDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="30%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Disp?"
                                                        SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" FilterControlWidth="40%">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbConcussionDispFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbConcussionDispFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbConcussion" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbConcussionDispFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                                            <asp:CheckBox ID="CHKDatalysConcussion" runat="server" TabIndex="3" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysConcussion" runat="server" Checked="true" TabIndex="3" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysConcussion" runat="server" Enabled="False" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Concussion Code - {0}?"
                                                        ConfirmTextFields="CONC_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" Wrap="false" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                    <td>
                                        <asp:EntityDataSource ID="edsConcussions" runat="server" DefaultContainerName="DatalysCodeEntities"
                                            EnableFlattening="False" EnableDelete="True" EnableInsert="true" EnableUpdate="true"
                                            EntitySetName="DATALYS_CONC_QUESTIONS" OrderBy="it.CONC_CODE">
                                            <InsertParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvResolutions" runat="server">
                            <table id="tblSports" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgResolutions" runat="server" AutoGenerateColumns="false" AllowAutomaticInserts="True"
                                            DataSourceID="edsResolutions" AllowAutomaticDeletes="True" AllowAutomaticUpdates="True"
                                            Width="70%" AllowFilteringByColumn="false" AllowSorting="True">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgResolutions_OnGridCreated" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgResolutions" />
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="DAT_CONC_RES_ID" CommandItemDisplay="Top"
                                                AllowMultiColumnSorting="true" DataSourceID="edsResolutions" EditMode="InPlace"
                                                Width="100%">
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Resolution"
                                                                    ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkResolutions" runat="server" Text="Add Resolution" CommandName="InitInsert"
                                                                    ToolTip="Add Resolution" SkinID="NoBold"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkResolutionsClearFilter" runat="server" Text="Clear Filter"
                                                                    CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkResolutionsShowHideFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" Visible="true">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save" UpdateText="Update">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="7%"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="7%" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Resolution" SortExpression="DESCRIPTION"
                                                        UniqueName="DESCRIPTION" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbResDesription" MaxLength="60" Width="60%" SkinID="NoBold"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                TabIndex="1">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblResDescStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvResDesription" runat="server" ControlToValidate="rtbResDesription"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" Display="Dynamic" ErrorMessage="<br>Please enter Resolution"
                                                                ForeColor="Red" ValidationGroup="vgResolutions"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblResDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="30%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Disp?"
                                                        SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" FilterControlWidth="40%">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbResolutionDispFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbResolutionDispFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbResolution" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbResolutionDispFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                                            <asp:CheckBox ID="CHKResDisp" runat="server" TabIndex="2" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="CHKResDisp" runat="server" Checked="true" TabIndex="2" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="CHKResDisp" runat="server" Enabled="False" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Font-Bold="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Resolution - {0}?"
                                                        ConfirmTextFields="DESCRIPTION">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsResolutions" runat="server" DefaultContainerName="DatalysCodeEntities"
                                            EnableFlattening="False" EnableDelete="True" OrderBy="it.DESCRIPTION" EnableInsert="true"
                                            EnableUpdate="true" EntitySetName="DATALYS_CONC_RESOLUTIONS">
                                            <InsertParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvOutcomes" runat="server" Width="100%">
                            <table width="100%" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgOutcomes" runat="server" AutoGenerateColumns="false" AllowAutomaticInserts="True"
                                            DataSourceID="edsOutcomes" AllowAutomaticDeletes="True" AllowAutomaticUpdates="True"
                                            Width="90%" AllowFilteringByColumn="false" AllowSorting="True">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgOutcomes_OnGridCreated" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgOutcomes" />
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="DAT_OUTCOME_ID" CommandItemDisplay="Top"
                                                AllowMultiColumnSorting="true" DataSourceID="edsOutcomes" EditMode="InPlace"
                                                Width="100%">
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Outcome" ImageUrl="~/Picture/AddRecord.gif"
                                                                    CommandName="InitInsert" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddOutcomes" runat="server" Text="Add Outcome" CommandName="InitInsert"
                                                                    ToolTip="Add Outcome" SkinID="NoBold">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkOutcomesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkOutcomesShowHideFilter" runat="server" Text="Show Filter"
                                                                    CommandName="ShowFilter" Visible="true">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save" UpdateText="Update">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="OUTCOME_CODE" FilterControlAltText="Filter OUTCOME_CODE column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Code" UniqueName="OUTCOME_CODE"
                                                        SortExpression="OUTCOME_CODE" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbEDispSeq" MaxLength="10" Width="80%" SkinID="NoBold" runat="server"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("OUTCOME_CODE") %>'
                                                                TabIndex="1">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblEDispSeqStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvDispSeq" runat="server" ControlToValidate="rtbEDispSeq"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Code" ForeColor="Red" ValidationGroup="vgOutcomes"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblOutCode" SkinID="NoBold" runat="server" Text='<%# Eval("OUTCOME_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" Width="10%" VerticalAlign="Top"
                                                            Wrap="true" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="10%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Description" SortExpression="DESCRIPTION"
                                                        UniqueName="DESCRIPTION" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbEDesription" MaxLength="200" Width="80%" SkinID="NoBold"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                TabIndex="2">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblEDescStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvEvent" runat="server" ControlToValidate="rtbEDesription"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter Description" ForeColor="Red"
                                                                ValidationGroup="vgOutcomes"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblIDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="32%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="RETURN_DATE_REQ_FLAG" FilterControlAltText="Filter RETURN_DATE_REQ_FLAG column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Req &Return date?" SortExpression="RETURN_DATE_REQ_FLAG"
                                                        AutoPostBackOnFilter="true" FilterControlWidth="40%" UniqueName="RETURN_DATE_REQ_FLAG"
                                                        AllowFiltering="true">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbOutcomeReqFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("RETURN_DATE_REQ_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbOutcomeReqFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbReqReturnDate" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbOutcomeReqFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("RETURN_DATE_REQ_FLAG", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("RETURN_DATE_REQ_FLAG", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <EditItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysreturnReq" runat="server" TabIndex="3" Checked='<%# IIF(Eval("RETURN_DATE_REQ_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysreturnReq" runat="server" Checked="true" TabIndex="3" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysDateReq" runat="server" Enabled="False" Checked='<%# IIF(Eval("RETURN_DATE_REQ_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" Font-Bold="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="TERMINATED_FLAG" FilterControlAltText="Filter TERMINATED_FLAG column"
                                                        FilterControlWidth="40%" CurrentFilterFunction="StartsWith" HeaderText="Termed?"
                                                        AutoPostBackOnFilter="true" SortExpression="TERMINATED_FLAG" UniqueName="TERMINATED_FLAG"
                                                        AllowFiltering="true">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbOutcomeTerminatedFlag" Width="100%" MarkFirstMatch="true"
                                                                runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TERMINATED_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbOutcomeTerminatedFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbTerminatedFlag" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbOutcomeTerminatedFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("TERMINATED_FLAG", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("TERMINATED_FLAG", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <EditItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysTermFlag" runat="server" TabIndex="4" Checked='<%# IIF(Eval("TERMINATED_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysTermFlag" runat="server" Checked="true" TabIndex="4" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="CHKDatalysTermFlag" runat="server" Enabled="False" Checked='<%# IIF(Eval("TERMINATED_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" Font-Bold="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="FROM_DAYS" FilterControlAltText="Filter FROM_DAYS column"
                                                        CurrentFilterFunction="EqualTo" HeaderText="From Days" SortExpression="FROM_DAYS"
                                                        UniqueName="FROM_DAYS" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbFrom" MaxLength="10" Width="60%" SkinID="NoBold" runat="server"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("FROM_DAYS") %>' TabIndex="5">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvFrom" runat="server" ControlToValidate="rtbFrom"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter From Days " ForeColor="Red"
                                                                ValidationGroup="vgOutcomes"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblFrom" runat="server" SkinID="NoBold" Text='<%# Eval("FROM_DAYS") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="10%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="TO_DAYS" FilterControlAltText="Filter TO_DAYS column"
                                                        CurrentFilterFunction="EqualTo" HeaderText="To Days" SortExpression="TO_DAYS"
                                                        UniqueName="TO_DAYS" FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbToDays" MaxLength="10" Width="60%" SkinID="NoBold" runat="server"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("TO_DAYS") %>' TabIndex="6">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblImportantToDays" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvDays" runat="server" ControlToValidate="rtbToDays"
                                                                Display="Dynamic" ErrorMessage="<br>Please enter To Days" ForeColor="Red" ValidationGroup="vgOutcomes"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblToDays" runat="server" SkinID="NoBold" Text='<%# Eval("TO_DAYS") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="10%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Disp?"
                                                        FilterControlWidth="40%" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbOutcomeDispFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbOutcomeDispFlag_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbDispFlag" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbOutcomeDispFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                                            <asp:CheckBox ID="CHKOutComeDisp" runat="server" TabIndex="7" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="CHKOutComeDisp" runat="server" Checked="true" TabIndex="7" />
                                                        </InsertItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="CHKOutComeDisp" runat="server" Enabled="False" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" Font-Bold="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Outcome Code - {0}?"
                                                        ConfirmTextFields="OUTCOME_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                    <td>
                                        <asp:EntityDataSource ID="edsOutcomes" runat="server" DefaultContainerName="DatalysCodeEntities"
                                            EnableFlattening="False" EnableDelete="True" EnableInsert="true" EnableUpdate="true"
                                            EntitySetName="DATALYS_OUTCOMES" OrderBy="it.OUTCOME_CODE">
                                            <InsertParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                <asp:Parameter Name="TERMINATED_FLAG" DbType="String" />
                                                <asp:Parameter Name="RETURN_DATE_REQ_FLAG" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                <asp:Parameter Name="TERMINATED_FLAG" DbType="String" />
                                                <asp:Parameter Name="RETURN_DATE_REQ_FLAG" DbType="String" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Button ID="btnGrpSelect" runat="server" Text="Hidden" Style="display: none;" />
                    <asp:HiddenField ID="hfSaveChanges" runat="server" />
                    <asp:HiddenField ID="hfRowSelect" runat="server" Value="No" />
                    <asp:HiddenField ID="hfBrowHt" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
