<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ForwdUnknownPymt.aspx.vb"
    Inherits="PM_ForwdUnknownPymt" %>

<%@ Register Src="~/Tools/ucVWAttachments.ascx" TagName="ucVWAttachments" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <style type="text/css">
        div.RadGrid .rgSelectedRow
        {
            background-color: rgb(151, 184, 232) !important;
        }
    </style>
</head>
<body>
    <form id="frmUnknownReceipts" runat="server">
    <telerik:RadScriptManager ID="rsmUnknownReceipts" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpUnknownReceipts" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramUnknownReceipts" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblUnknownReceipts">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblUnknownReceipts" LoadingPanelID="ralpUnknownReceipts" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbUnknownReceipts" runat="server">
        <script type="text/javascript">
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

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function onRequestStart(sender, args) {
                if (args.get_eventTarget().indexOf("btnAttach") >= 0) {
                    args.set_enableAjax(false);
                }
            }

            function rgUnknownReceipts_OnGridCreated(sender, args) {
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
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.92;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 0 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rbRequestForward_OnClientClicking(sender, args) {
                if ($find("<%= rgUnknownReceipts.ClientID%>").get_masterTableView().get_selectedItems().length == "0") {
                    alert("Please select the Receipt");
                    args.set_cancel(true);
                }
                else {
                    if (!confirm("Are you sure you want to change the receipt status as 'Request Forward'?")) {
                        args.set_cancel(true);
                    }
                }
            }

            function rcbReceGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbReceGroup_OnClientSelectedIndexChanging(sender, args) {
                if (args.get_item() != null) {
                    args.get_item().set_text(args.get_item().get_attributes().getAttribute("name"));
                }
            }

            function rcbReceGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                }
            }

            function rcbReceGroup_OnClientItemsRequested(sender, args) {

                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        sender.commitChanges();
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
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Problem in getting Groups. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbReceCarrierName_OnClientDropDownOpening(sender, args) {
                if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
            }

            function rcbReceCarrierName_OnClientItemRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["match"] = sender.get_text();
                args.get_context()["GrpID"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
            }

            function rcbReceCarrierName_OnClientSelectedIndexChanging(sender, args) {
                if (args.get_item() != null) {
                    args.get_item().set_text(args.get_item().get_attributes().getAttribute("carrier_name"));

                }
            }

            function rcbReceCarrierName_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        sender.commitChanges();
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
                            sender.get_items().clear();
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

            function imgbtnAttach_OnClientClick(sender, pm_rec_id, rowindex) {
                $find("<%=rgUnknownReceipts.ClientID %>").clearSelectedItems();
                $find("<%=rgUnknownReceipts.ClientID %>").get_masterTableView().get_dataItems()[rowindex].set_selected(true);
                PageMethods.GetAttachmentIDs(pm_rec_id, function GetAttachmentIDsSuccess(result) {
                    if (result.split("|")[0] != "ERROR") {
                        var attIDs = result.split("|");
                        if (attIDs.length == 1) {
                            document.getElementById("<%= hfAttchID.ClientID %>").value = attIDs[0];
                            document.getElementById("<%= btnAttach.ClientID %>").click();
                            return false;
                        }
                        else {
                            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_REC_ID";
                            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPMRecId").value = pm_rec_id;
                            document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                            ucVWAttachments();
                        }
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }, function GetAttachmentIDsFailure(result) {
                    alert(result.get_message());
                });
                return false;
            }

            function rbGetReceipts_OnClientClicked(sender, args) {
                document.getElementById("<%= btnReceipts.ClientID%>").click();
            }

        </script>
    </telerik:RadScriptBlock>
    <table id="tblUnknownReceipts" runat="server" width="100%" style="table-layout: fixed">
        <tr>
            <td>
                <table>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblGroup" runat="server" Text="School"></asp:Label>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblCarrierName" runat="server" Text="Carrier Name"></asp:Label>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblAmount" runat="server" Text="Amount"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top" width="310px">
                            <telerik:RadComboBox ID="rcbReceGroup" runat="server" AppendDataBoundItems="true"
                                EmptyMessage=" " Width="300px" DropDownWidth="350px" EnableLoadOnDemand="true"
                                TabIndex="1" MarkFirstMatch="true" DataTextField="grp_num" OnClientItemsRequesting="rcbReceGroup_OnClientItemsRequesting"
                                OnClientSelectedIndexChanging="rcbReceGroup_OnClientSelectedIndexChanging" OnClientItemsRequested="rcbReceGroup_OnClientItemsRequested"
                                ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                OnClientSelectedIndexChanged="rcbReceGroup_OnClientSelectedIndexChanged" AutoPostBack="false"
                                HighlightTemplatedItems="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" style="width: 100px;">
                                                <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 270px;">
                                                <asp:Label ID="lblGroupName" runat="server" Text="Name"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate> 
                                  <table>
                                    <tr>
                                         <td align="left" style="width: 80px;">
                                              #= Attributes.grpnum #  
                                         </td>
                                         <td align="left" >
                                             #= Text #   
                                         </td>
                                    </tr>
                                  </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetGroups">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                            <asp:Label ID="lblGroupErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            <br />
                            <asp:RequiredFieldValidator ID="rfvGroup" runat="server" ControlToValidate="rcbReceGroup"
                                ErrorMessage="Please select Group" Display="Dynamic" ForeColor="Red" ValidationGroup="vgForwdPymt"></asp:RequiredFieldValidator>
                        </td>
                        <td valign="top" width="310px">
                            <telerik:RadComboBox ID="rcbReceCarrierName" runat="server" EnableLoadOnDemand="true"
                                Width="300px" Height="300px" DropDownWidth="650px" EmptyMessage="" AppendDataBoundItems="true"
                                TabIndex="2" DataTextField="name" AutoPostBack="false" OnClientItemsRequesting="rcbReceCarrierName_OnClientItemRequesting"
                                OnClientSelectedIndexChanging="rcbReceCarrierName_OnClientSelectedIndexChanging"
                                OnClientDropDownOpening="rcbReceCarrierName_OnClientDropDownOpening" OnClientKeyPressing="OnClientKeyPressing"
                                OnClientItemsRequested="rcbReceCarrierName_OnClientItemsRequested" MarkFirstMatch="true"
                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" style="width: 190px">
                                                <asp:Label ID="lblCarrier" runat="server" Text="Carrier"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 170px">
                                                <asp:Label ID="lblAddress" runat="server" Text="Address"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 90px">
                                                <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 80px">
                                                <asp:Label ID="lblState" runat="server" Text="State"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 90px">
                                                <asp:Label ID="lblZip" runat="server" Text="Zip"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                <table>
                                  <tr>
                                    <td align="left" style="width: 190px;">
                                       #= Text #
                                    </td>
                                    <td align="left" style="width: 170px;" >
                                        #= Attributes.address_1 #     
                                    </td>
                                    <td align="left" style="width: 90px;">
                                       #= Attributes.city #     
                                    </td>
                                    <td align="left" style="width: 80px;">
                                       #= Attributes.state #     
                                    </td>
                                    <td align="left" style="width: 90px;" >
                                       #= Attributes.zip #     
                                    </td>
                                  </tr>
                                </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetCarrierName">
                                </WebServiceSettings>
                            </telerik:RadComboBox>                           
                        </td>
                        <td valign="top" align="left">
                            <telerik:RadNumericTextBox ID="rntbAmount" NumberFormat-DecimalDigits="2" runat="server"
                                TabIndex="3" MaxLength="12" EnabledStyle-HorizontalAlign="Right" Width="120"
                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadNumericTextBox>
                            <asp:Label ID="lblAmountErr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            <br />
                            <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rntbAmount"
                                ErrorMessage="Please enter Amount" Display="Dynamic" ForeColor="Red" ValidationGroup="vgForwdPymt"></asp:RequiredFieldValidator>
                        </td>
                        <td valign="top" runat="server">
                            <telerik:RadButton ID="rbGetReceipts" runat="server" Text="Get Receipts" ValidationGroup="vgForwdPymt"
                                AutoPostBack="false" ToolTip="Get Receipts" TabIndex="4" OnClientClicked="rbGetReceipts_OnClientClicked">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <asp:Button ID="btnReceipts" runat="server" Style="display: none;" />
                </table>
                <table width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgUnknownReceipts" runat="server" CellSpacing="-1" GridLines="None"
                                GroupingSettings-CaseSensitive="false" AllowFilteringByColumn="false" AllowSorting="true"
                                Width="100%" AllowAutomaticInserts="false" AllowAutomaticDeletes="false" AllowAutomaticUpdates="False">
                                <ClientSettings Selecting-AllowRowSelect="true">
                                    <ClientEvents OnGridCreated="rgUnknownReceipts_OnGridCreated" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="pm_rec_id,document_num,ins_carr_name,pm_rec_bch_date"
                                    ClientDataKeyNames="pm_rec_id" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                    <CommandItemSettings AddNewRecordText="" ShowAddNewRecordButton="false" ShowCancelChangesButton="true"
                                        ShowSaveChangesButton="true" />
                                    <CommandItemTemplate>
                                        <table id="tblUnknownReceipts" runat="server" width="100%">
                                            <tr>
                                                <td style="width: 95%; white-space: nowrap;" align="right">
                                                    <asp:LinkButton ID="lnkClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td style="white-space: nowrap;" align="right">
                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td style="width: 20px" align="right">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridClientSelectColumn>
                                            <HeaderStyle Width="35px" HorizontalAlign="Center" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" />
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="false">
                                            <ItemTemplate>
                                                <asp:ImageButton ID="imgbtnAttach" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                    ToolTip="Attachment" Width="18px" Height="18px" TabIndex="5" />
                                            </ItemTemplate>
                                            <HeaderStyle Width="30px" VerticalAlign="Top" />
                                            <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn DataField="grp_name" FilterControlAltText="Filter grp_name  column"
                                            HeaderText="School" SortExpression="grp_name" UniqueName="grp_name" AllowFiltering="true"
                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="255px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="255px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="ins_carr_name" FilterControlAltText="Filter ins_carr_name  column"
                                            HeaderText="Carrier Name" SortExpression="ins_carr_name" UniqueName="ins_carr_name"
                                            FilterControlWidth="70%" AllowFiltering="true" CurrentFilterFunction="StartsWith"
                                            AutoPostBackOnFilter="true">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="290px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="290px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="amount" FilterControlAltText="Filter amount  column"
                                            FilterControlWidth="70%" AllowFiltering="true" CurrentFilterFunction="EqualTo"
                                            AutoPostBackOnFilter="true" HeaderText="Amount" SortExpression="amount" UniqueName="amount"
                                            DataFormatString="{0:n}">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="120px" />
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridTemplateColumn DataField="era_flag" FilterControlAltText="Filter era_flag column"
                                            HeaderText="ERA?" SortExpression="era_flag" UniqueName="era_flag" FilterControlWidth="35px"
                                            AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbEraFlag" runat="server" Width="30px" Checked='<%# IIF(Eval("era_flag")="Y","True","False") %>'
                                                    Enabled="false" />
                                            </ItemTemplate>
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbRecERA" runat="server" Width="50px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("era_flag").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbRecERA_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                    DropDownWidth="45px" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbRecERA" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbRecERA_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("era_flag", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("era_flag", args.get_item().get_value(), "EqualTo");

                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="70px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn DataField="payment_type" FilterControlAltText="Filter payment_type  column"
                                            HeaderText="Type" SortExpression="payment_type" UniqueName="payment_type">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbRecPaymentType" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("payment_type").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbRecPaymentType_OnClientSelectedIndexChanged"
                                                    DropDownWidth="80px" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                                        <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                                        <telerik:RadComboBoxItem runat="server" Text="LOCKBOX" Value="LOCKBOX" />
                                                        <telerik:RadComboBoxItem runat="server" Text="FORWARDED" Value="FORWARDED" />
                                                        <telerik:RadComboBoxItem runat="server" Text="RETURNED" Value="RETURNED" />
                                                        <telerik:RadComboBoxItem runat="server" Text="REFUND" Value="REFUND" />
                                                        <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                                        <telerik:RadComboBoxItem runat="server" Text="PATIENT" Value="PATIENT" />
                                                        <telerik:RadComboBoxItem runat="server" Text="DOCTOR" Value="DOCTOR" />
                                                        <telerik:RadComboBoxItem runat="server" Text="TRAINER" Value="TRAINER" />
                                                        <telerik:RadComboBoxItem runat="server" Text="HEALTH" Value="HEALTH" />
                                                        <telerik:RadComboBoxItem runat="server" Text="COUNSEL" Value="COUNSEL" />
                                                        <telerik:RadComboBoxItem runat="server" Text="SCHOOL" Value="SCHOOL" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbPaymentType" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbRecPaymentType_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("payment_type", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("payment_type", args.get_item().get_value(), "EqualTo");

                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="110px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="document_num" FilterControlAltText="Filter document_num  column"
                                            HeaderText="Doc Num" SortExpression="document_num" UniqueName="document_num"
                                            FilterControlWidth="70%" AllowFiltering="true" CurrentFilterFunction="StartsWith"
                                            AutoPostBackOnFilter="true">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="billing_memo" FilterControlAltText="Filter billing_memo  column"
                                            HeaderText="Memo" SortExpression="billing_memo" UniqueName="billing_memo" AllowFiltering="true"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="330px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="330px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num  column"
                                            FilterControlWidth="70%" HeaderText="Group Num" SortExpression="grp_num" UniqueName="grp_num"
                                            AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="ins_carr_address_1" FilterControlAltText="Filter ins_carr_address_1  column"
                                            AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                            FilterControlWidth="70%" HeaderText="Carrier Address 1" SortExpression="ins_carr_address_1"
                                            UniqueName="ins_carr_address_1">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="250px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="ins_carr_address_2" FilterControlAltText="Filter ins_carr_address_2  column"
                                            AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                            FilterControlWidth="70%" HeaderText="Carrier Address 2" SortExpression="ins_carr_address_2"
                                            UniqueName="ins_carr_address_2">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="170px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="ins_carr_city" FilterControlAltText="Filter ins_carr_city  column"
                                            AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                            FilterControlWidth="70%" HeaderText="Carrier City" SortExpression="ins_carr_city"
                                            UniqueName="ins_carr_city">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="140px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="ins_carr_state" FilterControlAltText="Filter ins_carr_state  column"
                                            AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                            FilterControlWidth="65%" HeaderText="Carrier State" SortExpression="ins_carr_state"
                                            UniqueName="ins_carr_state">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="80px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="ins_carr_zip" FilterControlAltText="Filter ins_carr_zip  column"
                                            AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                            FilterControlWidth="60%" HeaderText="Carrier Zip" SortExpression="ins_carr_zip"
                                            UniqueName="ins_carr_zip">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsUnkonwnReceipts" runat="server" ProviderName="System.Data.OracleClient">
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                    <tr align="center">
                        <td>
                            <telerik:RadButton ID="rbRequestForward" runat="server" Text="Request Forwarding"
                                ToolTip="Request Forwarding" OnClientClicking="rbRequestForward_OnClientClicking"
                                TabIndex="6">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Button ID="btnAttach" runat="server" Style="display: none" />
            </td>
        </tr>
    </table>
    <div>
        <uc:ucVWAttachments ID="ucVWAttachments" runat="server" />
    </div>
    <asp:HiddenField ID="hfAttchID" runat="server" />
    <asp:HiddenField ID="hfGrpID" runat="server" />
    </form>
</body>
</html>
