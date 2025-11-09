<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ManualCardTxns.aspx.vb"
    Inherits="Cards_ManualCardTxns" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmManualCardTxns" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmManualCardTxns" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpManualCardTxns" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramManualCardTxns" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblManualCardTxns">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblManualCardTxns" LoadingPanelID="ralpManualCardTxns" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsManualCardTxns" runat="server">
            <script type="text/javascript" language="javascript">

                var PlnId = "";
                var alertFlag = "YES";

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

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgManualCardTxns_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 200;
                    var usableHt = browserWinHeight - otherCtrlHt;
                    var rgManualCardTxns = $find("<%= rgManualCardTxns.ClientID %>").GridDataDiv;
                    var dhManualCardTxns = $find("<%= rgManualCardTxns.ClientID %>").get_masterTableView().get_element().clientHeight;
                    var DecidedHt = usableHt * 0.91;

                    if (DecidedHt > dhManualCardTxns) {
                        rgManualCardTxns.style.height = dhManualCardTxns + 0 + "px";
                    }
                    else {
                        rgManualCardTxns.style.height = DecidedHt + "px";
                    }
                }

                function rcbGroupNum_OnClientDropDownOpened(sender, args) {
                    sender.requestItems(sender.get_text());
                }

                function rcbGroupNum_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["FilterStr"] = "COPY";
                }

                function OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroupNum_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbGroupNum", "lblEdPlanName")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("Plan");
                        document.getElementById(sender.get_id().replace("rcbGroupNum", "lblEdPlanEffDate")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("EffDte");
                        PlnId = sender.get_selectedItem().get_attributes().getAttribute("PlnId");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("GrpId");
                        document.getElementById("<%= hfPlanID.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("PlnId");
                        $find(sender.get_id().replace("rcbGroupNum", "rcbSSN")).clearSelection();
                        $find(sender.get_id().replace("rcbGroupNum", "rcbSSN")).clearItems();
                        document.getElementById(sender.get_id().replace("rcbGroupNum", "lblFirstNames")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("rcbGroupNum", "lblLastName")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("rcbGroupNum", "lblMemberID")).innerHTML = "";
                        $find(sender.get_id().replace("rcbGroupNum", "rcbNetwork")).clearSelection();
                        $find(sender.get_id().replace("rcbGroupNum", "rcbNetwork")).clearItems();
                    }
                }

                function rcbGroupNum_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbGroupNum", "lblEdPlanName")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("rcbGroupNum", "lblEdPlanEffDate")).innerHTML = "";
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                        document.getElementById("<%= hfPlanID.ClientID %>").value = "";
                        $find(sender.get_id().replace("rcbGroupNum", "rcbSSN")).clearSelection();
                        $find(sender.get_id().replace("rcbGroupNum", "rcbSSN")).clearItems();
                        document.getElementById(sender.get_id().replace("rcbGroupNum", "lblFirstNames")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("rcbGroupNum", "lblLastName")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("rcbGroupNum", "lblMemberID")).innerHTML = "";
                        $find(sender.get_id().replace("rcbGroupNum", "rcbNetwork")).clearSelection();
                        $find(sender.get_id().replace("rcbGroupNum", "rcbNetwork")).clearItems();
                    }
                }

                function rcbSSN_OnClientDropDownOpening(sender, args) {
                    if ($find(sender.get_id().replace("rcbSSN", "rcbGroupNum")).get_value() == "") {
                        $find(sender.get_id().replace("rcbSSN", "rcbGroupNum")).set_text("");
                        alert("Please select Group");
                        args.set_cancel(true);
                    }
                    else {
                        sender.requestItems();
                    }
                }

                function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbSSN", "lblFirstNames")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("first_name");
                        document.getElementById(sender.get_id().replace("rcbSSN", "lblLastName")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("name");
                        document.getElementById(sender.get_id().replace("rcbSSN", "lblMemberID")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("member_id");
                        document.getElementById("<%= hfPtyID.ClientID %>").value = sender.get_selectedItem().get_value();
                        document.getElementById("<%= hfGroupPtyId.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("principal_pty_id");

                        PageMethods.GetPlanType(sender.get_selectedItem().get_value(), document.getElementById("<%= hfPlanID.ClientID %>").value
                            , function GetPlanTypeSuccess(result) {
                                if (result.split("|")[0] == "ERROR") {
                                    alert(result.split("|")[1]);
                                }
                                else {
                                    if ($find(sender.get_id().replace("rcbSSN", "rtbPlanTypes")) != null) {
                                        $find(sender.get_id().replace("rcbSSN", "rtbPlanTypes")).set_value(result.split("|")[1]);
                                    }
                                    else {
                                        document.getElementById(sender.get_id().replace("rcbSSN", "lblPlanTypes")).innerHTML = (result.split("|")[1]);
                                    }

                                }

                            }, function GetPlanTypeFailure(result) {
                                alert(result.get_message());
                            });
                        Page_ClientValidate("VgManualCardTxns")
                        return false;
                    }
                }

                function rcbSSN_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbSSN", "lblFirstNames")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("rcbSSN", "lblLastName")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("rcbSSN", "lblMemberID")).innerHTML = "";
                        document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                        document.getElementById("<%= hfGroupPtyId.ClientID %>").value = "";
                        $find(sender.get_id().replace("rcbSSN", "rcbNetwork")).clearSelection();
                        $find(sender.get_id().replace("rcbSSN", "rcbNetwork")).clearItems();
                    }
                }

                function rcbSSN_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                    args.get_context()["planid"] = PlnId;
                }


                function rgManualCardTxns_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_id");
                        document.getElementById("<%= hfPlanID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pln_id");
                        PlnId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pln_id");
                        document.getElementById("<%= hfPtyID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("related_pty_id");
                        document.getElementById("<%= hfGroupPtyId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("principal_pty_id");
                    }

                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("VgManualCardTxns")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                    if (args.get_commandName() == "Sort") {
                        if (document.getElementById("<%=hfSaveChang.ClientID %>").value == "YES") {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function rcbNetwork_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["PlanID"] = PlnId;
                    args.get_context()["PtyID"] = document.getElementById("<%= hfPtyID.ClientID %>").value;
                    if ($find(sender.get_id().replace("rcbNetwork", "rdpCardEffDate")).get_selectedDate() != null) {
                        args.get_context()["EffDate"] = $find(sender.get_id().replace("rcbNetwork", "rdpCardEffDate")).get_selectedDate().format("dd-MMM-yyyy");
                    }
                    else {
                        args.get_context()["EffDate"] = "";
                    }
                }

                function rcbNetwork_OnClientDropDownOpening(sender, args) {
                    sender.requestItems();
                    if ($find(sender.get_id().replace("rcbNetwork", "rcbSSN")).get_value() == "") {
                        $find(sender.get_id().replace("rcbNetwork", "rcbSSN")).set_text("");
                        alert("Please select SSN");
                        args.set_cancel(true);
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function imgRefresh_OnClientClick(sender) {
                    if (document.getElementById("<%=hfSaveChang.ClientID %>").value == "YES") {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function cvSSN_ClientValidationFunction(sender, args) {
                    var rcbSSN = $find(sender.id.replace("cvSSN", "rcbSSN"));
                    if (rcbSSN.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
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
        <table id="tblManualCardTxns" runat="server" style="table-layout: fixed;" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgManualCardTxns" runat="server" AllowSorting="True" DataSourceID="sdsManualCard"
                        GroupPanelPosition="Top" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false"
                        AllowMultiRowSelection="false" Width="100%">
                        <ValidationSettings ValidationGroup="VgManualCardTxns" />
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgManualCardTxns_OnGridCreated" OnCommand="rgManualCardTxns_OnCommand" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="crd_txn_id" Width="100%"
                            DataSourceID="sdsManualCard" ClientDataKeyNames="pln_id,related_pty_id,principal_pty_id,grp_id"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="True">
                            <CommandItemTemplate>
                                <table id="tblManualCard" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Manual Card Txns" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkManualCard" runat="server" Text="Add Manual Card Txns" CommandName="InitInsert"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkManualCardClearFilter" runat="server" Text="Clear Filter"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkManualCardShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                OnClientClick="return imgRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ManualCardEditCmdClmn"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="GroupNum" FilterControlAltText="Filter GroupNum column"
                                    HeaderText="Group" SortExpression="GroupNum" UniqueName="GroupNum" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbGroupNum" runat="server" EmptyMessage="" Filter="StartsWith"
                                            DataValueField="grp_id" DataTextField="GroupNum" Width="90px" DropDownWidth="850px"
                                            HighlightTemplatedItems="true" TabIndex="1" OnClientDropDownOpened="rcbGroupNum_OnClientDropDownOpened"
                                            AppendDataBoundItems="true" MarkFirstMatch="true" AutoPostBack="false" EnableLoadOnDemand="true"
                                            OnClientDropDownClosed="rcbGroupNum_OnClientDropDownClosed" OnClientItemsRequesting="rcbGroupNum_OnClientItemsRequesting"
                                            OnClientItemsRequested="OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbGroupNum_OnClientSelectedIndexChanged">
                                            <WebServiceSettings Path="../wsCards.asmx" Method="GetCopyRenewPlan">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table width="100%" style="table-layout: fixed;">
                                                    <tr>
                                                        <td width="100px" align="left" valign="top">
                                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                        </td>
                                                        <td width="220px" align="left" valign="top">
                                                            <asp:Label ID="lblGroupName" runat="server" Text="Group Name">
                                                            </asp:Label>
                                                        </td>
                                                        <td width="100px" align="left" valign="top">
                                                            <asp:Label ID="lblPlan" runat="server" Text="Plan Num">
                                                            </asp:Label>
                                                        </td>
                                                        <td width="200px" align="left" valign="top">
                                                            <asp:Label ID="lblPlnDesc" runat="server" Text="Description">
                                                            </asp:Label>
                                                        </td>
                                                        <td width="80px" align="left" valign="top">
                                                            <asp:Label ID="lblEffDte" runat="server" Text="Eff Date">
                                                            </asp:Label>
                                                        </td>
                                                        <td width="80px" align="left" valign="top">
                                                            <asp:Label ID="lblTermDate" runat="server" Text="Term Date">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                            <table  width="100%" style="table-layout: fixed;" >
                                                        <tr>
                                                            <td width="100px" align="left" valign="top">
                                                               #= Text #
                                                            </td>
                                                            <td  width="220px"  align="left" valign="top">
                                                                #= Attributes.Name #     
                                                            </td>
                                                               <td width="100px" align="left" valign="top">
                                                                #= Attributes.Plan #     
                                                            </td>
                                                               <td width="200px" align="left" valign="top" >
                                                                #= Attributes.Desc #     
                                                            </td>
                                                              <td width="80px" align="left" valign="top">
                                                                #= Attributes.EffDte #     
                                                            </td>
                                                              <td width="80px" align="left"  valign="top">
                                                                #= Attributes.TrmDte #     
                                                            </td>
                                                             
                                                        </tr>
                                                    </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfGroup" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvGroup" runat="server" ControlToValidate="rcbGroupNum"
                                            ValidationGroup="VgManualCardTxns" Display="Dynamic" ErrorMessage="Please select Group"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGroup" runat="server" SkinID="NoBold" Text='<%# Eval("GroupNum") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="true"
                                        Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="120px" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PlanNum" FilterControlAltText="Filter PlanNum column"
                                    HeaderText="Plan" SortExpression="PlanNum" FilterControlWidth="70%" UniqueName="PlanNum"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEdPlanName" runat="server" Text='<%# Eval("PlanNum") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblEdPlanName" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPlanName" runat="server" SkinID="NoBold" Text='<%# Eval("PlanNum") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="false"
                                        Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="90px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Effdate" DataType="System.DateTime" FilterControlAltText="Filter Effdate column"
                                    HeaderText="Eff Date" SortExpression="Effdate" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                    UniqueName="Effdate" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEdPlanEffDate" runat="server" Text='<%# Eval("Effdate","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblEdPlanEffDate" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEffectDate" runat="server" SkinID="NoBold" Text='<%# Eval("Effdate","{0:MM-dd-yyyy}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="120px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" Width="120px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="FidSSN" FilterControlAltText="Filter FidSSN column"
                                    HeaderText="SSN" FilterControlWidth="70%" SortExpression="FidSSN" UniqueName="FidSSN"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbSSN" runat="server" EnableLoadOnDemand="true" Height="200px"
                                            EnableVirtualScrolling="true" DropDownWidth="460px" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged"
                                            AutoPostBack="false" Width="90px" TabIndex="2" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting"
                                            OnClientDropDownOpening="rcbSSN_OnClientDropDownOpening" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed"
                                            OnClientItemsRequested="OnClientItemsRequested" MarkFirstMatch="true" DataValueField="PtyId"
                                            DataTextField="FidSSN" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                            OnClientKeyPressing="OnClientKeyPressing">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 80px;" align="left" valign="top">
                                                            <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                                        </td>
                                                        <td style="width: 98px;" align="left" valign="top">
                                                            <asp:Label ID="lblHdrMemID" runat="server" Text="Member ID"></asp:Label>
                                                        </td>
                                                        <td style="width: 95px;" align="left" valign="top">
                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                        </td>
                                                        <td style="width: 90px;" align="left" valign="top">
                                                            <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                                        </td>
                                                        <td style="width: 90px;" align="center" valign="top">
                                                            <asp:Label ID="lblHdrdob" runat="server" Text="DOB"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 80px; " align="left" valign="top">
                                                                 #= Text #
                                                            </td> 
                                                             <td align="left" style="width: 100px; " align="left" valign="top">
                                                                 #= Attributes.member_id #     
                                                            </td>
                                                            <td align="left" style="width: 100px; " align="left" valign="top">
                                                                 #= Attributes.name #     
                                                            </td>
                                                             <td align="left" style="width: 100px; " align="left" valign="top">
                                                                 #= Attributes.first_name #     
                                                            </td> 
                                                             <td  align="center" style="width: 90px; " align="center"  valign="top">
                                                                 #= Attributes.birth_date #     
                                                            </td>
                                                        </tr>
                                                     </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="../wsCards.asmx" Method="GetcardSSN">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfSSN" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:CustomValidator ID="cvSSN" runat="server" ControlToValidate="rcbSSN" Display="Dynamic"
                                            ValidateEmptyText="true" ErrorMessage="Please select SSN" ValidationGroup="VgManualCardTxns"
                                            Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvSSN_ClientValidationFunction">
                                        </asp:CustomValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSSN" runat="server" SkinID="NoBold" Text='<%# Eval("FidSSN") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="true"
                                        Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="120px" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                   <telerik:GridTemplateColumn DataField="MemberID" FilterControlAltText="Filter MemberID column"
                                    HeaderText="Member ID" SortExpression="MemberID" FilterControlWidth="70%" UniqueName="MemberID"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblMemberID" runat="server" SkinID="NoBold" Text='<%# Eval("MemberID") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblMemberID" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMemID" runat="server" SkinID="NoBold" Text='<%# Eval("MemberID") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CardEffDate" DataType="System.DateTime" FilterControlAltText="Filter CardEffDate column"
                                    HeaderText="Card Eff Date" SortExpression="CardEffDate" UniqueName="CardEffDate"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="67%">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpCardEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                            DbSelectedDate='<%# Bind("CardEffDate") %>' Width="100px">
                                            <DateInput ID="diEffDate" runat="server" TabIndex="3" DateFormat="MM-dd-yyyy">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblrfvCarEFFDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvCarEFFDate" runat="server" ControlToValidate="rdpCardEffDate"
                                            ValidationGroup="VgManualCardTxns" Display="Dynamic" ErrorMessage="Please select Card Eff Date"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("CardEffDate", "{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PtyNum" FilterControlAltText="Filter PtyNum column"
                                    HeaderText="Network" SortExpression="PtyNum" UniqueName="PtyNum" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="67%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbNetwork" runat="server" TabIndex="4" DropDownWidth="500px"
                                            AutoPostBack="false" EnableLoadOnDemand="true" EmptyMessage="Select" EnableVirtualScrolling="true"
                                            OnClientItemsRequesting="rcbNetwork_OnClientItemsRequesting" Text='<%# Eval("PtyNum") %>'
                                            OnClientDropDownOpening="rcbNetwork_OnClientDropDownOpening" Width="90px" OnClientItemsRequested="OnClientItemsRequested"
                                            MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                            DataTextField="PtyNum" DataValueField="PtyId" HighlightTemplatedItems="true">
                                            <HeaderTemplate>
                                                <table width="100%">
                                                    <tr>
                                                        <td style="width: 100px" align="left" valign="top">
                                                            <asp:Label ID="lblPlanNetwork" runat="server" Text="Pty Num"></asp:Label>
                                                        </td>
                                                        <td style="width: 240px" align="left" valign="top">
                                                            <asp:Label ID="lblDescription" runat="server" Text="Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>                                          
                                                <table width="100%">
                                                    <tr>
                                                        <td align="left" style="width: 100px;" valign="top">
                                                            #= Text #
                                                        </td>
                                                        <td align="left" style="width: 240px;" valign="top">
                                                            #= Attributes.name #
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="ManualCardTxns.aspx" Method="GetNetwork">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblNetwork" runat="server" Text='<%# Eval("PtyNum") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PlnTyp" FilterControlAltText="Filter PlnTyp column"
                                    HeaderText="Plan type" SortExpression="PlnTyp" UniqueName="PlnTyp" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="67%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPlanTypes" runat="server" Width="100px" ReadOnly="true"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbPlanTypes" runat="server" Width="100px" ReadOnly="true"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPlanTypes" runat="server" SkinID="NoBold" Text='<%# IIF(Eval("PlnTyp ") = "M", "Medical", (IIF(Eval("PlnTyp") = "D", "Dental", "Both"))) %>'></asp:Label>
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbPlanTypesfilter" runat="server" Width="70px" Filter="StartsWith"
                                            SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PlnTyp").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbPlanTypesfilter_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Medical" Value="M" />
                                                <telerik:RadComboBoxItem Text="Dental" Value="D" />
                                                <telerik:RadComboBoxItem Text="Both" Value="B" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbPlanTypes" runat="server">
                                            <script type="text/javascript">
                                                function rcbPlanTypesfilter_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("PlnTyp", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("PlnTyp", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Lastname" FilterControlAltText="Filter Lastname column"
                                    HeaderText="Last name" SortExpression="Lastname" FilterControlWidth="77%" UniqueName="Lastname"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblLastName" runat="server" SkinID="NoBold" Text='<%# Eval("Lastname") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblLastName" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblName" runat="server" SkinID="NoBold" Text='<%# Eval("Lastname") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Firstname" FilterControlAltText="Filter Firstname column"
                                    HeaderText="First name" SortExpression="Firstname" FilterControlWidth="77%" UniqueName="Firstname"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblFirstNames" runat="server" SkinID="NoBold" Text='<%# Eval("Firstname") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblFirstNames" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFirstName" runat="server" SkinID="NoBold" Text='<%# Eval("Firstname") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Wrap="false"
                                        Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GrpEmpAddress" FilterControlAltText="Filter GrpEmpAddress column"
                                    HeaderText="Send to Grp/Emp" SortExpression="GrpEmpAddress" UniqueName="GrpEmpAddress"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="67%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbGrpEmpAddrees" runat="server" TabIndex="6" SelectedValue='<%# Bind("GrpEmpAddress") %>'
                                            Filter="StartsWith" Width="100px" ResolvedRenderMode="Classic">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="Group" Value="G" />
                                                <telerik:RadComboBoxItem Text="Employee" Value="E" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrpEmpAddrees" runat="server" Text='<%# (IF(Eval("GrpEmpAddress") = "G", "Group", "Employee")) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbGrpEmpAddreesFilter" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("GrpEmpAddress").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbGrpEmpAddreesFilter_OnClientSelectedIndexChanged"
                                            Filter="StartsWith">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Group" Value="G" />
                                                <telerik:RadComboBoxItem Text="Employee" Value="E" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbGrpEmpAddrees" runat="server">
                                            <script type="text/javascript">
                                                function rcbGrpEmpAddreesFilter_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("GrpEmpAddress", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("GrpEmpAddress", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Cobraflag" FilterControlAltText="Filter Cobraflag  column"
                                    HeaderText="Cobra?" SortExpression="Cobraflag" UniqueName="Cobraflag" AutoPostBackOnFilter="true"
                                    FilterControlWidth="56%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbCobra" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Cobraflag").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbCobra_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCobra" runat="server">
                                            <script type="text/javascript">
                                                function rcbCobra_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("Cobraflag", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("Cobraflag", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbCobra" runat="server" Checked='<%# IIF(Eval("Cobraflag")="Y","True","False") %>'
                                            TabIndex="7" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbCobra" runat="server" TabIndex="7" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbCobra" runat="server" Enabled="false" Checked='<%# IIF(Eval("Cobraflag")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="80px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" Width="80px" VerticalAlign="Top" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="ManualCardDelcmdClmn"
                                    ConfirmTextFormatString="Are you sure you want to delete the Group - {0} ?" ConfirmTextFields="GroupNum">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsManualCard" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
                                             ct.crd_txn_id
                                            , p.pln_id    
                                            , ct.related_pty_id
                                            , ct.principal_pty_id
                                            , ct.grp_id                         
                                            , pty.pty_id                       PtyId
                                            , g.name                           name          
                                        	, g.grp_num	                       GroupNum
	                                        , p.pln_num	         	           PlanNum
                                           	, p.effective_date                 Effdate	
	                                        , ct.card_eff_date            	   CardEffDate
                                           	, ct.no_of_cards                   Noofcards
                                        	, ct.plan_types                    PlnTyp 
	                                        , ct.grp_emp_address               GrpEmpAddress
	                                        , ct.cobra_flag                    Cobraflag 
                                        	, pty.fid_ssn		               FidSSN
                                            , pty.member_id                    MemberID
	                                        , pty.name                         Lastname
	                                        , pty.first_name                   Firstname
	                                        , pty2.pty_num		               PtyNum
                                FROM  
	                                        card_txns 	ct
                                           	JOIN plans 	p	ON ( p.pln_id = ct.pln_id )
	                                        JOIN  parties    	pty 	ON ( pty.pty_id = ct.related_pty_id )
	                                        JOIN  groups   	g	ON ( g.grp_id = ct.grp_id )
	                                        LEFT JOIN parties	pty2	ON ( pty2.pty_id = ct.network_pty_id )
                              WHERE  
	                                        ct.txn_source_type = 'M' 
                                        	AND ct.crd_bat_id  IS NULL
                              ORDER BY
	                                    p.effective_date
	                                    , pty.name
	                                    , pty.first_name 
	                                    , g.grp_num"></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                    <asp:HiddenField ID="hfPlanID" runat="server" />
                    <asp:HiddenField ID="hfPtyID" runat="server" />
                    <asp:HiddenField ID="hfGroupPtyId" runat="server" />
                    <asp:HiddenField ID="hfSaveChang" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
