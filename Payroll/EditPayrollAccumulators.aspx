<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EditPayrollAccumulators.aspx.vb"
    Inherits="Payroll_EditPayrollAccumulators" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/Payroll/ucEditAccumulators.ascx" TagName="ucEditAccumulators"
    TagPrefix="uc" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />  
</head>
<body>
    <form id="frmEditPayrollAccumulators" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmEditPayrollAccumulators" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpEditPayrollAccumulators" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramEditPayrollAccumulators" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEditPayrollAccumulators">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEditPayrollAccumulators" LoadingPanelID="ralpEditPayrollAccumulators" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbEditPayrollAccumulators" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES";
                var SelectedIndex;
                var AllowRowSelect = "Y";
                var browserWinHeight;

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
                    browserWinHeight = (browserWinHeight - 300);
                }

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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });


                function rgEmployees_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgEmployees_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%= hfAccSaveChanges.ClientID%>").value == "yes") {
                            alert("Please Save or Cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function imgFindGroups_OnClientClick(sender) {
                    ucEditAccumulators();
                    return false;
                }

                function ucEditAccumulatorsReturn(GRP_ID, PAY_HDR_ID, PAY_TXN_ID) {
                    document.getElementById("<%= hfGRPID.ClientID %>").value = GRP_ID;
                    document.getElementById("<%= hfPAYHDRID.ClientID %>").value = PAY_HDR_ID;
                    document.getElementById("<%= hfPAYTXNID.ClientID %>").value = PAY_TXN_ID;
                    document.getElementById("<%= btnSelGroup.ClientID %>").click();
                }

                function rgEmployees_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.3;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgEmployees.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgEmployees.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgEmployees.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgEmployees.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgEmployees.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rgEmployees.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgEmployees.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                window.onresize = function () {
                    rgEmployees_OnGridCreated($find("<%= rgEmployees.ClientID%>"), ' ');
                    rgAccumulators_OnGridCreated($find("<%= rgAccumulators.ClientID%>"), ' ');
                    rgBuckets_OnGridCreated($find("<%= rgBuckets.ClientID%>"), ' ');
                    rgTransactions_OnGridCreated($find("<%= rgTransactions.ClientID%>"), ' ');
                }

                function rgAccumulators_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.3;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgAccumulators.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgAccumulators.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAccumulators.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgAccumulators.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAccumulators.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rgAccumulators.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgAccumulators.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgBuckets_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.3;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgBuckets.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgBuckets.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgBuckets.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgBuckets.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgBuckets.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rgBuckets.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgBuckets.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }


                function rgTransactions_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.3;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgTransactions.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgTransactions.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgTransactions.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgTransactions.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgTransactions.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rgTransactions.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgTransactions.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroup_ClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroup_OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                //item.select();
                            }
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfGRPID.ClientID %>").value = args.get_item().get_attributes().getAttribute("GRP_ID");
                        document.getElementById("<%= hfPAYHDRID.ClientID %>").value = args.get_item().get_attributes().getAttribute("PAY_HDR_ID");
                        document.getElementById("<%= hfPAYTXNID.ClientID %>").value = args.get_item().get_attributes().getAttribute("PAY_TXN_ID");
                        document.getElementById("<%= btnSelGroup.ClientID %>").click();
                    }
                }

                function rcbGroups_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfGRPID.ClientID %>").value = ""
                        document.getElementById("<%= hfPAYHDRID.ClientID %>").value = ""
                        document.getElementById("<%= hfPAYTXNID.ClientID %>").value = ""
                        document.getElementById("<%= btnSelGroup.ClientID %>").click();
                    }
                }

                function AddNewRecordButton_OnClientClick(sender, args) {
                    if ((document.getElementById("<%= hfGRPID.ClientID %>").value == "") || ($find("<%= rgEmployees.ClientID%>").get_masterTableView().get_dataItems().length == 0)) {
                        alert("Insert of Payroll Accum Txns must be in context of Payroll Accums, Payroll Details");
                        return false;
                    }
                }  
            </script>
        </telerik:RadScriptBlock>
        <table id="tblEditPayrollAccumulators" runat="server" width="100%">
            <tr>
                <td colspan="2">
                    <uc:ucEditAccumulators ID="EditPayrollAccumulators" runat="server" />
                </td>
            </tr>
            <tr>
                <td colspan="2">
                    <table width="100%">
                        <tr>
                            <td valign="middle">
                                <asp:ImageButton ID="imgFindGroups" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    Width="22px" Height="22px" ToolTip="Find" OnClientClick=" return imgFindGroups_OnClientClick(this);" />
                            </td>
                            <td>
                                <table>
                                    <tr>
                                        <td>
                                        </td>
                                        <td style="width: 170px; text-align: center;">
                                            <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                        </td>
                                        <td style="width: 170px; text-align: center;">
                                            <asp:Label ID="lblPayrollType" runat="server" Text="Payroll Type"></asp:Label>
                                        </td>
                                        <td style="width: 150px; text-align: center;">
                                            <asp:Label ID="lblPayrollDate" runat="server" Text="Payroll Date"></asp:Label>
                                        </td>
                                        <td style="width: 170px; text-align: center;">
                                            <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                        </td>
                                        <td style="width: 200px; text-align: center;">
                                            <asp:Label ID="lblGroupName" runat="server" Text="Group Name"></asp:Label>
                                        </td>
                                        <td style="width: 200px; text-align: center;">
                                            <asp:Label ID="lblGrpID" runat="server" Text="GrpID" Visible="false"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 22px;">
                                        </td>
                                        <td style="width: 170px; text-align: center;">
                                            <telerik:RadComboBox ID="rcbGroup" runat="server" Width="200px" MarkFirstMatch="true"
                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith"
                                                DropDownWidth="750px" AppendDataBoundItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                                OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbGroup_ClientItemsRequesting"
                                                OnClientItemsRequested="rcbGroup_OnClientItemsRequested" AutoPostBack="false"
                                                DataTextField="Grp_Num" EnableLoadOnDemand="true">
                                                <HeaderTemplate>
                                                    <table width="100%" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                        <tr>
                                                            <td align="left" style="width: 15%">
                                                                <asp:Label ID="lblLOVGroup" runat="server" Text="Group"></asp:Label>
                                                            </td>
                                                            <td style="width: 10%" align="center">
                                                                <asp:Label ID="lblLOVPayrollType" runat="server" Text="Payroll Type"></asp:Label>
                                                            </td>
                                                            <td style="width: 10%" align="center">
                                                                <asp:Label ID="lblLOVPayrollDate" runat="server" Text="Payroll Date"></asp:Label>
                                                            </td>
                                                            <td style="width: 10%" align="center">
                                                                <asp:Label ID="lblLOVCheckDate" runat="server" Text="Check Date"></asp:Label>
                                                            </td>
                                                            <td style="width: 9%" align="center">
                                                                <asp:Label ID="lblLOVStatus" runat="server" Text="Status"></asp:Label>
                                                            </td>
                                                            <td style="width: 18%" align="left">
                                                                <asp:Label ID="lblLOVGroupName" runat="server" Text="Group Name"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                          <table width="100%" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                               <tr>
                                                                   <td align="left" style="width: 15%;" valign="top">
                                                                           #= Attributes.Grp_Num #
                                                                    </td>                                                                   
                                                                    <td style="width: 10%" align="center" valign="top">
                                                                           #= Attributes.Payroll_Type #
                                                                    </td>                                                                    
                                                                    <td style="width: 10%" align="center" valign="top">
                                                                        #= Attributes.Payroll_Date #
                                                                    </td>                                                                    
                                                                    <td style="width: 10%" align="center" valign="top">
                                                                        #= Attributes.Check_Date #
                                                                    </td>                                                                   
                                                                    <td style="width: 9%" align="center" valign="top">
                                                                        #= Attributes.Status #
                                                                    </td>                                                                    
                                                                    <td style="width: 18%" align="left" valign="top">
                                                                        #= Attributes.Group_Name #
                                                                      </td>                                                                                                                                         
                                                                                                      
                                                           </tr>
                                                            </table>            
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="EditPayrollAccumulators.aspx" Method="GetGrp">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 170px; text-align: center;">
                                            <telerik:RadTextBox ID="rtbPayrollType" runat="server" Width="150px" ReadOnly="true"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 150px; text-align: center;">
                                            <telerik:RadTextBox ID="rtbPayrollDate" Style="text-align: center;" runat="server"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                Width="130px" ReadOnly="true">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 170px; text-align: center;">
                                            <telerik:RadTextBox ID="rtbStatus" runat="server" Width="150px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 200px; text-align: center;">
                                            <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="250px" ReadOnly="true"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 200px; text-align: center;">
                                            <telerik:RadTextBox ID="rtbGrpID" runat="server" Width="150px" Visible="false" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:HiddenField ID="hfGRPID" runat="server" />
                                            <asp:HiddenField ID="hfPAYHDRID" runat="server" />
                                            <asp:HiddenField ID="hfPAYTXNID" runat="server" />
                                            <asp:HiddenField ID="hfAccSaveChanges" runat="server" />
                                            <asp:Button ID="btnSelGroup" runat="server" Style="display: none;" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td colspan="2">
                    <table width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgEmployees" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                    AllowMultiRowSelection="True" AllowSorting="True" DataSourceID="edsEmployees"
                                    Width="100%">
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgEmployees_OnGridCreated" OnRowClick="rgEmployees_OnRowClick"
                                            OnRowSelecting="rgEmployees_OnRowSelecting" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="PAY_DET_ID, EMP_PAY_INFO_ID"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="Top" DataSourceID="edsEmployees">
                                        <CommandItemSettings AddNewRecordText="" RefreshText="" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblEmployees" runat="server" Text="Employees" />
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
                                            <telerik:GridTemplateColumn AndCurrentFilterFunction="StartsWith" DataField="LAST_NAME"
                                                AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlAltText="Filter LAST_NAME column"
                                                HeaderText="Last Name" SortExpression="LAST_NAME" UniqueName="LAST_NAME" CurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblLastName" runat="server" Text='<%# Eval("LAST_NAME") + " " + Eval("SUFFIX") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="10%" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                                                AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="First Name" SortExpression="FIRST_NAME"
                                                UniqueName="FIRST_NAME" AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblFirstName" runat="server" Text='<%# Eval("FIRST_NAME") + " " + Eval("MIDDLE_INITIAL") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="10%" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PAY_CHECK_NUMBER" DataType="System.Int16"
                                                AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlAltText="Filter PAY_CHECK_NUMBER column"
                                                HeaderText="Chk" SortExpression="PAY_CHECK_NUMBER" UniqueName="PAY_CHECK_NUMBER"
                                                CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblChk" runat="server" Text='<%# Eval("PAY_CHECK_NUMBER") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Font-Bold="True" />
                                                <ItemStyle Width="5%" HorizontalAlign="Right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="FILING_STATUS_TYPE" FilterControlAltText="Filter FILING_STATUS_TYPE column"
                                                HeaderText="Filing Status" SortExpression="FILING_STATUS_TYPE" UniqueName="FILING_STATUS_TYPE"
                                                AutoPostBackOnFilter="true" AllowFiltering="true" AndCurrentFilterFunction="StartsWith"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbFillingStatus" MaxLength="10" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("FILING_STATUS_TYPE").CurrentFilterValue %>'
                                                        Width="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="OnClientSelectedIndexChanged_TitleIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="W2" Value="W2" />
                                                            <telerik:RadComboBoxItem runat="server" Text="1099" Value="1099" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbFillingStatus" runat="server">
                                                        <script type="text/javascript">
                                                            function OnClientSelectedIndexChanged_TitleIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() != "All")
                                                                    tableView.filter("FILING_STATUS_TYPE", args.get_item().get_value(), "EqualTo");
                                                                else
                                                                    tableView.filter("FILING_STATUS_TYPE", args.get_item().get_value(), "NoFilter");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblFillingStatus" runat="server" Text='<%# Eval("FILING_STATUS_TYPE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Width="6%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="6%" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PAY_TYPE" FilterControlAltText="Filter PAY_TYPE column"
                                                AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Pay Type" SortExpression="PAY_TYPE"
                                                UniqueName="PAY_TYPE" AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbPayType" MaxLength="10" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PAY_TYPE").CurrentFilterValue %>'
                                                        Width="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="TitleIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="HOURLY" Value="HOURLY" />
                                                            <telerik:RadComboBoxItem runat="server" Text="SALARY" Value="SALARY" />
                                                            <telerik:RadComboBoxItem runat="server" Text="COMMISSION" Value="COMMISSION" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbPayType" runat="server">
                                                        <script type="text/javascript">
                                                            function TitleIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() != "All")
                                                                    tableView.filter("PAY_TYPE", args.get_item().get_value(), "EqualTo");
                                                                else
                                                                    tableView.filter("PAY_TYPE", args.get_item().get_value(), "NoFilter");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPayType" runat="server" Text='<%# Eval("PAY_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Width="11%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="11%" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn CurrentFilterFunction="StartsWith" DataField="FID_SSN"
                                                AutoPostBackOnFilter="true" AllowFiltering="true" FilterControlAltText="Filter FID_SSN column"
                                                HeaderText="SSN" SortExpression="FID_SSN" UniqueName="FID_SSN" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblSSN" runat="server" Text='<%# Eval("FID_SSN") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True" />
                                                <ItemStyle Width="10%" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsEmployees" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="PAYROLL_DETAILS" OrderBy="it.LAST_NAME, it.FIRST_NAME, it.PAY_CHECK_NUMBER">
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td width="50%" valign="top" style="table-layout: fixed;">
                    <table style="table-layout: fixed;" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgAccumulators" runat="server" DataSourceID="sdsAccumulators"
                                    AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <ClientEvents OnGridCreated="rgAccumulators_OnGridCreated" OnRowClick="rgEmployees_OnRowClick"
                                            OnRowSelecting="rgEmployees_OnRowSelecting" />
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="1"
                                            ScrollHeight="100px"></Scrolling>
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataSourceID="sdsAccumulators" DataKeyNames="PAY_ACC_ID"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                        <CommandItemSettings AddNewRecordText="" RefreshText="" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblAccumulators" runat="server" Text="Accumulators" />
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
                                            <telerik:GridBoundColumn DataField="client_deduction_id" HeaderText="client_deduction_id"
                                                SortExpression="client_deduction_id" FilterControlAltText="Filter client_deduction_id column"
                                                UniqueName="client_deduction_id" Visible="false" AndCurrentFilterFunction="StartsWith"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle Width="50px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="client_earning_id" HeaderText="client_earning_id"
                                                SortExpression="client_earning_id" FilterControlAltText="Filter client_earning_id column"
                                                UniqueName="client_earning_id" Visible="false" AndCurrentFilterFunction="StartsWith"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle Width="50px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="cli_pay_time_id" HeaderText="cli_pay_time_id"
                                                SortExpression="cli_pay_time_id" FilterControlAltText="Filter cli_pay_time_id  column"
                                                UniqueName="cli_pay_time_id" Visible="false" AndCurrentFilterFunction="StartsWith"
                                                CurrentFilterFunction="StartsWith">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle Width="50px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="cli_mch_hdr_id" HeaderText="cli_mch_hdr_id" SortExpression="cli_mch_hdr_id"
                                                FilterControlAltText="Filter cli_mch_hdr_id column" UniqueName="cli_mch_hdr_id"
                                                AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith" Visible="false">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle Width="50px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="cli_wrk_comp_id" HeaderText="cli_wrk_comp_id"
                                                SortExpression="cli_wrk_comp_id" FilterControlAltText="Filter cli_wrk_comp_id column"
                                                UniqueName="cli_wrk_comp_id" Visible="false" AndCurrentFilterFunction="StartsWith"
                                                CurrentFilterFunction="StartsWith">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle Width="50px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="tax_id" HeaderText="tax_id" SortExpression="tax_id"
                                                FilterControlAltText="Filter tax_id  column" UniqueName="tax_id" Visible="false"
                                                AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle Width="50px" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="L_CODE" HeaderText="Code" SortExpression="L_CODE"
                                                AutoPostBackOnFilter="true" FilterControlAltText="Filter L_CODE column" UniqueName="L_CODE"
                                                AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ACCUM_FOR" HeaderText="Accum For" SortExpression="ACCUM_FOR"
                                                MaxLength="10" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter ACCUM_FOR column"
                                                AutoPostBackOnFilter="true" UniqueName="ACCUM_FOR" AndCurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="L_CONTEXT" HeaderText="Context" SortExpression="L_CONTEXT"
                                                AutoPostBackOnFilter="true" FilterControlAltText="Filter L_CONTEXT column" UniqueName="L_CONTEXT"
                                                AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsAccumulators" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                                    accum_for
                                                       ,EMP_PAY_INFO_ID
                                                       ,PAY_ACC_ID                                                       
	                                                    , CASE 
		                                                    WHEN pa.client_deduction_id IS NOT NULL THEN
			                                                    ( SELECT client_deduction_desc
			                                                      FROM client_deductions_view
			                                                      WHERE client_deduction_id = pa.client_deduction_id )
		                                                    WHEN pa.client_earning_id IS NOT NULL THEN
                             	                                 ( SELECT client_earning_desc
                             	                                  FROM client_earnings_view 
                             	                                  WHERE client_earning_id = pa.client_earning_id )
		                                                    WHEN pa.cli_pay_time_id IS NOT NULL THEN
			                                                    ( SELECT client_pay_time_desc
                                                                 FROM client_pay_time_codes_view
                                                                 WHERE cli_pay_time_id = pa.cli_pay_time_id AND cli_shift_id = 0 )
		                                                    WHEN pa.cli_mch_hdr_id IS NOT NULL THEN
			                                                    ( SELECT description  
			                                                    FROM client_match_view  
			                                                    WHERE cli_mch_hdr_id = pa.cli_mch_hdr_id )
		                                                    WHEN pa.cli_wrk_comp_id IS NOT NULL THEN
                             	                                ( SELECT description  
                             	                                FROM CLIENT_WORK_COMP_CLASS_VIEW
                             	                                WHERE cli_wrk_comp_id = pa.cli_wrk_comp_id )
		                                                    WHEN pa.tax_id IS NOT NULL THEN
              			                                         ( SELECT payroll_pkg.get_accum_tax_name(pa.tax_id) FROM DUAL )
		                                                    END  L_CODE
	                                                    , CASE
		                                                    WHEN pa.client_deduction_id IS NOT NULL THEN 'DEDUCTION'
		                                                    WHEN pa.client_earning_id IS NOT NULL THEN 'EARNING'
                                                            WHEN pa.cli_pay_time_id IS NOT NULL THEN 'HOURS'
                                                            WHEN pa.cli_mch_hdr_id IS NOT NULL THEN 'MATCH'
                                                            WHEN pa.cli_wrk_comp_id IS NOT NULL THEN 'WORKCOMP'
                                                            WHEN pa.tax_id IS NOT NULL THEN 'TAX'
	                                                    END  L_CONTEXT
                                                    FROM
	                                                    payroll_accums pa
                                                    WHERE
                                                        pa.emp_pay_info_id = :P_EMP_PAY_INFO_ID
                                                    ORDER BY
	                                                      tax_id
	                                                    , client_deduction_id
	                                                    , cli_pay_time_id
	                                                    , client_earning_id
	                                                    , cli_wrk_comp_id
	                                                    , cli_mch_hdr_id">
                                    <SelectParameters>
                                        <asp:Parameter Name="P_EMP_PAY_INFO_ID" DbType="String" DefaultValue="0" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
                <td width="50%" style="table-layout: fixed;">
                    <table style="table-layout: fixed" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgBuckets" runat="server" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                    AllowSorting="true" DataSourceID="edsBuckets" Width="100%">
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgBuckets_OnGridCreated" OnRowSelecting="rgEmployees_OnRowSelecting"
                                            OnRowClick="rgEmployees_OnRowClick" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" ScrollHeight="100px"
                                            FrozenColumnsCount="1"></Scrolling>
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataSourceID="edsBuckets" DataKeyNames="PAY_ACC_BUC_ID"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                        <CommandItemSettings AddNewRecordText="" RefreshText="" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:Label ID="lblBuckets" runat="server" Text="Buckets" />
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
                                            <telerik:GridTemplateColumn DataField="BUCKET_YEAR" DataType="System.Int16" FilterControlAltText="Filter BUCKET_YEAR column"
                                                HeaderText="Year" SortExpression="BUCKET_YEAR" UniqueName="BUCKET_YEAR" AndCurrentFilterFunction="EqualTo"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="50%" AutoPostBackOnFilter="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblBucketYear" runat="server" Text='<%# Eval("BUCKET_YEAR") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="BUCKET_TYPE" FilterControlAltText="Filter BUCKET_TYPE column"
                                                HeaderText="Type" SortExpression="BUCKET_TYPE" UniqueName="BUCKET_TYPE" AndCurrentFilterFunction="StartsWith"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="50%" AutoPostBackOnFilter="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblBucketType" runat="server" Text='<%# Eval("BUCKET_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                                <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                                HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" AndCurrentFilterFunction="EqualTo"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="50%" AutoPostBackOnFilter="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAmount" runat="server" Text='<%# String.Format("{0:n2}",Eval("AMOUNT")) %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="SUBJECT_WAGES" DataType="System.Decimal" FilterControlAltText="Filter SUBJECT_WAGES column"
                                                HeaderText="Sub. wages" SortExpression="SUBJECT_WAGES" UniqueName="SUBJECT_WAGES"
                                                AutoPostBackOnFilter="true" AndCurrentFilterFunction="EqualTo" CurrentFilterFunction="EqualTo"
                                                FilterControlWidth="50%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblSubjectWages" runat="server" Text='<%# String.Format("{0:n2}",Eval("SUBJECT_WAGES")) %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="right" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="UNITS" DataType="System.Decimal" FilterControlAltText="Filter UNITS column"
                                                HeaderText="Units" SortExpression="UNITS" UniqueName="UNITS" AndCurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="50%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblUnits" runat="server" Text='<%# String.Format("{0:n2}",Eval("UNITS")) %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle Width="100px" HorizontalAlign="right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROSS_WAGES" DataType="System.Decimal" FilterControlAltText="Filter GROSS_WAGES column"
                                                HeaderText="Gross Wages" SortExpression="GROSS_WAGES" UniqueName="GROSS_WAGES"
                                                AutoPostBackOnFilter="true" AndCurrentFilterFunction="EqualTo" CurrentFilterFunction="EqualTo"
                                                FilterControlWidth="50%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGrossWages" runat="server" Text='<%# String.Format("{0:n2}",Eval("GROSS_WAGES")) %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle Width="150px" HorizontalAlign="right" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="BUCKET_NUMBER" DataType="System.Int16" FilterControlAltText="Filter BUCKET_NUMBER column"
                                                HeaderText="Num" SortExpression="BUCKET_NUMBER" UniqueName="BUCKET_NUMBER" AndCurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="50%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblBucketNumber" runat="server" Text='<%# Eval("BUCKET_NUMBER") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle Width="70px" HorizontalAlign="right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsBuckets" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                                    EnableFlattening="False" EntitySetName="PAYROLL_ACCUM_BUCKETS" OrderBy="it.BUCKET_YEAR DESC,it.BUCKET_TYPE,it.BUCKET_NUMBER">
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td width="50%" style="table-layout: fixed;">
                    <table style="table-layout: fixed;" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgTransactions" runat="server" DataSourceID="edsTransactions"
                                    AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%"
                                    AllowAutomaticInserts="true">
                                    <ValidationSettings ValidationGroup="valTransactions" />
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <ClientEvents OnGridCreated="rgTransactions_OnGridCreated" />
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="1"
                                            ScrollHeight="100px"></Scrolling>
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="PAY_ACC_TXN_ID" DataSourceID="edsTransactions"
                                        CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                                        <CommandItemSettings AddNewRecordText="Add Transaction" RefreshText="" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Transaction" OnClientClick="return AddNewRecordButton_OnClientClick(this);"
                                                            CommandName="InitInsert" />
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkAddTransactions" runat="server" Text="Add Transaction" CommandName="InitInsert"
                                                            ToolTip="Add Transaction" OnClientClick="return AddNewRecordButton_OnClientClick(this);"
                                                            SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="70px" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                            CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="63px" style="white-space: nowrap">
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
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter TXN_TYPE column"
                                                UniqueName="TxntypeEditcmdcolumn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="TXN_TYPE" FilterControlAltText="Filter TXN_TYPE column"
                                                HeaderText="Txn Type" SortExpression="TXN_TYPE" UniqueName="TXN_TYPE" CurrentFilterFunction="StartsWith"
                                                ReadOnly="true" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowFiltering="false">
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblTxnType" runat="server" Text='<%# Bind("TXN_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblETxnType" runat="server" Text='<%# Bind("TXN_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblITxnType" runat="server" Text='<%# Eval("TXN_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="CHECK_DATE" DataType="System.DateTime" FilterControlAltText="Filter CHECK_DATE column"
                                                AutoPostBackOnFilter="true" HeaderText="Check Date" SortExpression="CHECK_DATE"
                                                UniqueName="CHECK_DATE" AndCurrentFilterFunction="EqualTo" CurrentFilterFunction="EqualTo"
                                                ReadOnly="true" FilterControlWidth="70%" AllowFiltering="false">
                                                <InsertItemTemplate>
                                                    <asp:Label ID="lblCheckDate" runat="server" Text='<%# Eval("CHECK_DATE", "{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCheckDate" runat="server" Text='<%# Eval("CHECK_DATE", "{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                                HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" AndCurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbAmount" runat="server" NumberFormat-DecimalDigits="2"
                                                        TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Text='<%# Bind("AMOUNT") %>' MaxLength="12" Width="90%" NumberFormat-GroupSeparator=""
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblMandAmount" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="rntbAmount"
                                                        Display="Dynamic" ErrorMessage="Please enter Amount" ForeColor="Red" ValidationGroup="valTransactions"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAmount" runat="server" Text='<%# String.Format("{0:n2}",Eval("AMOUNT")) %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                                <ItemStyle Width="140px" HorizontalAlign="right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="UNITS" DataType="System.Decimal" FilterControlAltText="Filter UNITS column"
                                                HeaderText="Units" SortExpression="UNITS" UniqueName="UNITS" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" AndCurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbUnits" runat="server" NumberFormat-DecimalDigits="2"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        TabIndex="2" Text='<%# Bind("UNITS") %>' MaxLength="9" Width="90%" NumberFormat-GroupSeparator=""
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblMandUnits" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvUnits" runat="server" ControlToValidate="rntbUnits"
                                                        Display="Dynamic" ErrorMessage="Please enter Units" ForeColor="Red" ValidationGroup="valTransactions"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblUnits" runat="server" Text='<%# String.Format("{0:n2}",Eval("UNITS")) %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                                <ItemStyle Width="140px" HorizontalAlign="right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="SUBJECT_WAGES" DataType="System.Decimal" FilterControlAltText="Filter SUBJECT_WAGES column"
                                                HeaderText="Subject Wages" SortExpression="SUBJECT_WAGES" UniqueName="SUBJECT_WAGES"
                                                AutoPostBackOnFilter="true" AndCurrentFilterFunction="EqualTo" CurrentFilterFunction="EqualTo"
                                                FilterControlWidth="70%">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbSubjectWages" runat="server" NumberFormat-DecimalDigits="2"
                                                        TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Text='<%# Bind("SUBJECT_WAGES") %>' MaxLength="12" Width="90%" NumberFormat-GroupSeparator=""
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblMandSubjectWages" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvSubjectWages" runat="server" ControlToValidate="rntbSubjectWages"
                                                        Display="Dynamic" ErrorMessage="Please enter Subject Wages" ForeColor="Red" ValidationGroup="valTransactions"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblSubjectWages" runat="server" Text='<%# String.Format("{0:n2}",Eval("SUBJECT_WAGES")) %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                <ItemStyle Width="200px" HorizontalAlign="right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROSS_WAGES" DataType="System.Decimal" FilterControlAltText="Filter GROSS_WAGES column"
                                                HeaderText="Gross Wages" SortExpression="GROSS_WAGES" UniqueName="GROSS_WAGES"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                                FilterControlWidth="70%">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbGrossWages" runat="server" NumberFormat-DecimalDigits="2"
                                                        TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Text='<%# Bind("GROSS_WAGES") %>' MaxLength="12" Width="90%" NumberFormat-GroupSeparator=""
                                                        Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblMandGrossWages" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvGrossWages" runat="server" ControlToValidate="rntbGrossWages"
                                                        Display="Dynamic" ErrorMessage="Please enter Gross Wages" ForeColor="Red" ValidationGroup="valTransactions"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGrossWages" runat="server" Text='<%# String.Format("{0:n2}",Eval("GROSS_WAGES")) %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                <ItemStyle Width="200px" HorizontalAlign="right" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                                HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbActiveFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbActiveFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbEditActive" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbActiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbActiveFlag" runat="server" TabIndex="5" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>' />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbActiveFlag" Checked="true" TabIndex="5" runat="server" />
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbActiveFlag" runat="server" TabIndex="5" Enabled="false" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                                        SkinID="NoBold" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="COMMENTS" FilterControlAltText="Filter COMMENTS column"
                                                AutoPostBackOnFilter="true" HeaderText="Comments" SortExpression="COMMENTS" UniqueName="COMMENTS"
                                                AndCurrentFilterFunction="StartsWith" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbComments" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" Text='<%# Bind("COMMENTS") %>'
                                                        TextMode="MultiLine" TabIndex="6" Width="95%" MaxLength="240">
                                                    </telerik:RadTextBox>
                                                     <asp:Label ID="lblMandComment" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                      <br />
                                                    <asp:RequiredFieldValidator ID="rfvComment" runat="server" ControlToValidate="rtbComments"
                                                        Display="Dynamic" ErrorMessage="Please enter Comments" ForeColor="Red" ValidationGroup="valTransactions"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblComments" runat="server" Text='<%# Eval("COMMENTS") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsTransactions" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="PAYROLL_ACCUM_TXNS" OrderBy="it.CHECK_DATE DESC">
                                    <InsertParameters>
                                        <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                                    </InsertParameters>
                                    <UpdateParameters>
                                        <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                                    </UpdateParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
                <td width="50%" style="table-layout: fixed;">
                    <table style="table-layout: fixed" width="100%">
                        <tr>
                            <td>
                                <asp:Label ID="lblClosingBalance" runat="server" Text="Closing Balance" />
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadDataForm ID="rdfClosingBalance" runat="server" DataSourceID="edsClosingBalance"
                                    ResolvedRenderMode="Classic" DataKeyNames="PAY_ACC_TXN_HISTORY_ID" Width="100%">
                                    <EmptyDataTemplate>
                                        <table width="100px">
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lbledAmount" runat="server" Text="Amount">
                                                    </asp:Label>&nbsp;
                                                </td>
                                                <td>
                                                    <telerik:RadNumericTextBox ID="rntbedAmount" runat="server" NumberFormat-DecimalDigits="2"
                                                        Value="0.00" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ReadOnly="true" Width="200px" NumberFormat-GroupSeparator="" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lbledUnits" runat="server" Text="Units">
                                                    </asp:Label>&nbsp;
                                                </td>
                                                <td>
                                                    <telerik:RadNumericTextBox ID="rntbedUnits" runat="server" NumberFormat-DecimalDigits="2"
                                                        Value="0.00" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ReadOnly="true" Width="200px" NumberFormat-GroupSeparator="" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lbledGross" runat="server" Text="Gross">
                                                    </asp:Label>&nbsp;
                                                </td>
                                                <td>
                                                    <telerik:RadNumericTextBox ID="rntbedGross" runat="server" NumberFormat-DecimalDigits="2"
                                                        Value="0.00" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ReadOnly="true" Width="200px" NumberFormat-GroupSeparator="" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lbledSubject" runat="server" Text="Subject">
                                                    </asp:Label>&nbsp;
                                                </td>
                                                <td>
                                                    <telerik:RadNumericTextBox ID="rntbedSubject" runat="server" NumberFormat-DecimalDigits="2"
                                                        Value="0.00" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        ReadOnly="true" Width="200px" NumberFormat-GroupSeparator="" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </EmptyDataTemplate>
                                    <ItemTemplate>
                                        <table width="100px">
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblAmount" runat="server" Text="Amount">
                                                    </asp:Label>&nbsp;
                                                </td>
                                                <td>
                                                    <telerik:RadNumericTextBox ID="rntbAmount" runat="server" NumberFormat-DecimalDigits="2"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="12" Text='<%# Eval("CLOSING_BAL_AMOUNT") %>' ReadOnly="true" Width="200px"
                                                        NumberFormat-GroupSeparator="" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblUnits" runat="server" Text="Units">
                                                    </asp:Label>&nbsp;
                                                </td>
                                                <td>
                                                    <telerik:RadNumericTextBox ID="rntbUnits" runat="server" NumberFormat-DecimalDigits="2"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="12" Text='<%# Eval("CLOSING_BAL_UNITS") %>' ReadOnly="true" Width="200px"
                                                        NumberFormat-GroupSeparator="" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblGross" runat="server" Text="Gross">
                                                    </asp:Label>&nbsp;
                                                </td>
                                                <td>
                                                    <telerik:RadNumericTextBox ID="rntbGross" runat="server" NumberFormat-DecimalDigits="2"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="12" Text='<%# Eval("CLOSING_BAL_GROSS_WAGES") %>' ReadOnly="true"
                                                        Width="200px" NumberFormat-GroupSeparator="" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblSubject" runat="server" Text="Subject">
                                                    </asp:Label>
                                                    &nbsp;
                                                </td>
                                                <td>
                                                    <telerik:RadNumericTextBox ID="rntbSubject" runat="server" NumberFormat-DecimalDigits="2"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="12" Text='<%# Eval("CLOSING_BAL_SUBJECT_WAGES") %>' ReadOnly="true"
                                                        Width="200px" NumberFormat-GroupSeparator="" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadDataForm>
                                <asp:EntityDataSource ID="edsClosingBalance" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="PAY_ACCUM_TXN_HISTORY">
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
