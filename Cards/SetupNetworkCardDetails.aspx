<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupNetworkCardDetails.aspx.vb"
    Inherits="Cards_SetupNetworkCardDetails" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmSetupNetworkCardDetails" runat="server">
    <telerik:RadScriptManager ID="rsmSetupNetworkCardDetails" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpSetupNetworkCardDetails" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramSetupNetworkCardDetails" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblSetupNetworkCardDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblSetupNetworkCardDetails" LoadingPanelID="ralpSetupNetworkCardDetails" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbSetupNetworkCardDetails" runat="server">
        <script type="text/javascript">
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

            function rgNetworks_OnRowSelected(sender, args) {
                var PTY_ID = args.get_item()._dataItem.PTY_ID;
                var PTY_NUM = args.get_item()._dataItem.PTY_NUM;
                var NAME = args.get_item()._dataItem.NAME;
                $find("<%= rtbPtyNum.ClientID%>").set_value(PTY_NUM);
                $find("<%= rtbName.ClientID%>").set_value(NAME);
                document.getElementById("<%= hfPtyId.ClientID %>").value = PTY_ID;

                $find("<%= rgNetworkCardDetails.ClientID %>").get_masterTableView().rebind();
                $find("<%= rwNetworks.ClientID%>").close();
            }

            function rwNetworks_OnClientShow(sender, args) {
                rgNetworks_OnGridCreated($find("<%= rgNetworks.ClientID %>"), '');
                $find("<%= rwNetworks.ClientID %>").set_height(document.getElementById("<%= tblParties.ClientID %>").clientHeight + 100 + "px");
            }

            function rgNetworks_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = dataHeight + "px";
                    }
                }
            }

            function EmptyGrid() {
                var rgNetworks = $find("<%= rgNetworks.ClientID %>").get_masterTableView();
                rgNetworks.clearSelectedItems();
                rgNetworks.set_virtualItemCount(0);
                rgNetworks.set_dataSource(new Array());
                rgNetworks.dataBind();
                $find("<%= rgNetworks.ClientID %>").get_element().style.height = "100" + "px";
                rgNetworks_OnGridCreated($find("<%= rgNetworks.ClientID %>"), '');
                $find("<%= rwNetworks.ClientID %>").set_height(document.getElementById("<%= tblParties.ClientID %>").clientHeight + 100 + "px");
            }

            function rgNetworks_OnCommand(sender, args) {
                args.set_cancel(true);
                var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
                var txtPTY_NUM = $telerik.findElement(filterRow[0], "PTY_NUM");
                var txtNAME = $telerik.findElement(filterRow[0], "NAME");
                if (txtPTY_NUM.value == "" && txtNAME.value == "")
                    EmptyGrid();
                else
                    BindBatchGrid();
            }

            function BindBatchGrid() {
                var sortExpressions = $find("<%= rgNetworks.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpressions = $find("<%= rgNetworks.ClientID %>").get_masterTableView().get_filterExpressions();

                sortExpressionsAsSQL = sortExpressions.toString();
                filterExpressionsAsSQL = filterExpressions.toString();

                $find("<%= ralpSetupNetworkCardDetails.ClientID %>").show("<%= rgNetworks.ClientID %>");

                var masterTableView = $find("<%= rgNetworks.ClientID %>").get_masterTableView();
                wsCards.GetFindParties(sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetExportBatchSuccess, GetExportBatchFailure);
                return false;
            }

            function GetExportBatchSuccess(FindPartiesList) {
                var rgNetworks = $find("<%= rgNetworks.ClientID%>").get_masterTableView();
                if (FindPartiesList.length > 0) {
                    if (FindPartiesList[0].ErrMsg == "SUCCESS") {
                        rgNetworks.clearSelectedItems();
                        rgNetworks.set_virtualItemCount(FindPartiesList[0].RowCount);
                        rgNetworks.set_dataSource(FindPartiesList);
                        rgNetworks.dataBind();

                        //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                        var grid = $find("<%= rgNetworks.ClientID %>");
                        var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                        for (var i = 0; i < altRow.length; i++) {
                            altRow[i].style.background = "#E0E0E0";
                        }

                        if ($find("<%= rgNetworks.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {
                            var Height = $find("<%= rgNetworks.ClientID %>").get_masterTableView().get_element().clientHeight + 55;
                            $find("<%= rgNetworks.ClientID %>").get_element().style.height = Height + "px";
                            $find("<%= rgNetworks.ClientID %>").repaint();
                        }
                        else if ($find("<%= rgNetworks.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {
                            $find("<%= rgNetworks.ClientID %>").get_element().style.height = "400" + "px";
                            $find("<%= rgNetworks.ClientID %>").repaint();
                        }
                        else if ($find("<%= rgNetworks.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {
                            $find("<%= rgNetworks.ClientID %>").get_element().style.height = $find("<%= rgNetworks.ClientID %>").get_masterTableView().get_element().clientHeight + 70 + "px";
                            $find("<%= rgNetworks.ClientID %>").repaint();
                        }
                    }

                    else {
                        alert(FindPartiesList[0].ErrMsg);
                    }
                }
                else {
                    EmptyGrid();
                }
                $find("<%= rwNetworks.ClientID %>").set_height(document.getElementById("<%= tblParties.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rwNetworks.ClientID %>").set_width(document.getElementById("<%= rgNetworks.ClientID %>").clientWidth + 30 + "px");
                $find("<%= ralpSetupNetworkCardDetails.ClientID %>").hide("<%= rgNetworks.ClientID %>")
            }

            function GetExportBatchFailure() {
                alert("Problem in Parties. Please contact Administrator.");
            }

            function imgParties_OnClientClick(sender) {
                //To clear filter expression and filter text box        

                var grid = $find("<%= rgNetworks.ClientID %>");
                var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

                var txtPTY_NUM = $telerik.findElement(filterRow[0], "PTY_NUM")
                txtPTY_NUM.value = "";

                var txtNAME = $telerik.findElement(filterRow[0], "NAME")
                txtNAME.value = "";

                EmptyGrid();
                $find("<%= rwNetworks.ClientID %>").show();
                return false;
            }

            function AddNewRecordButton_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfPtyId.ClientID %>").value == "") {
                    alert("Please select Parties");
                    return false;
                }
            }

            function rgNetworkCardDetails_OnGridCreated(sender, args) {
                var decidedHt = 300;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 5 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }
            }

            function lnkInfo1Description_OnClientClick(sender, SelIndex) {
                $find("<%= rgNetworkCardDetails.ClientID %>").clearSelectedItems();
                $find("<%= rgNetworkCardDetails.ClientID %>").get_masterTableView().get_dataItems()[SelIndex].set_selected(true);
                $find("<%= rwShowDescription.ClientID %>").show();
                $find("<%= rwShowDescription.ClientID %>").set_title("Info 1 - Description");
                document.getElementById("rwShowDescription_C_lblDescription").innerHTML = sender.getAttribute('NetInfo1Desc')
                $find("<%= rwShowDescription.ClientID %>").set_height(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientHeight + 50);
                $find("<%= rwShowDescription.ClientID %>").set_width(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientWidth + 20);
                return false;
            }

            function lnkInfo2Description_OnClientClick(sender, SelIndex) {
                $find("<%= rgNetworkCardDetails.ClientID %>").clearSelectedItems();
                $find("<%= rgNetworkCardDetails.ClientID %>").get_masterTableView().get_dataItems()[SelIndex].set_selected(true);
                $find("<%= rwShowDescription.ClientID %>").show();
                $find("<%= rwShowDescription.ClientID %>").set_title("Info 2 - Description");
                document.getElementById("rwShowDescription_C_lblDescription").innerHTML = sender.getAttribute('NetInfo2Desc')
                $find("<%= rwShowDescription.ClientID %>").set_height(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientHeight + 50);
                $find("<%= rwShowDescription.ClientID %>").set_width(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientWidth + 20);
                return false;
            }

            function lnkInfo3Description_OnClientClick(sender, SelIndex) {
                $find("<%= rgNetworkCardDetails.ClientID %>").clearSelectedItems();
                $find("<%= rgNetworkCardDetails.ClientID %>").get_masterTableView().get_dataItems()[SelIndex].set_selected(true);
                $find("<%= rwShowDescription.ClientID %>").show();
                $find("<%= rwShowDescription.ClientID %>").set_title("Info 3 - Description");
                document.getElementById("rwShowDescription_C_lblDescription").innerHTML = sender.getAttribute('NetInfo3Desc')
                $find("<%= rwShowDescription.ClientID %>").set_height(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientHeight + 50);
                $find("<%= rwShowDescription.ClientID %>").set_width(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientWidth + 20);
                return false;
            }

            function lnkInfo4Description_OnClientClick(sender, SelIndex) {
                $find("<%= rgNetworkCardDetails.ClientID %>").clearSelectedItems();
                $find("<%= rgNetworkCardDetails.ClientID %>").get_masterTableView().get_dataItems()[SelIndex].set_selected(true);
                $find("<%= rwShowDescription.ClientID %>").show();
                $find("<%= rwShowDescription.ClientID %>").set_title("Info 4 - Description");
                document.getElementById("rwShowDescription_C_lblDescription").innerHTML = sender.getAttribute('NetInfo4Desc')
                $find("<%= rwShowDescription.ClientID %>").set_height(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientHeight + 50);
                $find("<%= rwShowDescription.ClientID %>").set_width(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientWidth + 20);
                return false;
            }

            function lnkInfo5Description_OnClientClick(sender, SelIndex) {
                $find("<%= rgNetworkCardDetails.ClientID %>").clearSelectedItems();
                $find("<%= rgNetworkCardDetails.ClientID %>").get_masterTableView().get_dataItems()[SelIndex].set_selected(true);
                $find("<%= rwShowDescription.ClientID %>").show();
                $find("<%= rwShowDescription.ClientID %>").set_title("Info 5 - Description");
                document.getElementById("rwShowDescription_C_lblDescription").innerHTML = sender.getAttribute('NetInfo5Desc')
                $find("<%= rwShowDescription.ClientID %>").set_height(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientHeight + 50);
                $find("<%= rwShowDescription.ClientID %>").set_width(document.getElementById("<%= tblDisplayDescription.ClientID %>").clientWidth + 20);
                return false;
            }

            function rbUpdate_OnClientClicking(sender, args) {
                if ($find("<%= rtbPtyNum.ClientID %>").get_value() == "") {
                    alert("Please enter Network.");
                    args.set_cancel(true);
                }
            }         

                
        </script>
    </telerik:RadScriptBlock>
    <table id="tblSetupNetworkCardDetails" runat="server" width="100%">
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td valign="top">
                                        <asp:ImageButton ID="imgParties" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                            Width="22px" Height="22px" ToolTip="Search Parties" OnClientClick=" return imgParties_OnClientClick(this);" />&nbsp;
                                    </td>
                                    <td>
                                        <table>
                                            <tr>
                                                <td>
                                                    <asp:HiddenField ID="hfPtyId" runat="server" />
                                                </td>
                                                <td style="padding-left: 15px">
                                                    <asp:Label ID="lblNetwork" runat="server" Text="Network"></asp:Label>
                                                </td>
                                                <td style="padding-left: 20px">
                                                    <telerik:RadTextBox ID="rtbPtyNum" runat="server" TabIndex="1" Width="120px" MaxLength="12"
                                                        Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="padding: 5px">
                                                    <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="420px" TabIndex="2"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td id="tdUpdateCancel" runat="server">
                                                    <telerik:RadButton ID="rbUpdate" Text="Update" runat="server" TabIndex="3" OnClientClicking="rbUpdate_OnClientClicking">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbCancel" Text="Cancel" runat="server" TabIndex="4">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgNetworkCardDetails" runat="server" DataSourceID="edsNetworkCardDetails"
                                            AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                            AllowSorting="true" AllowFilteringByColumn="false" ResolvedRenderMode="Classic"
                                            DataKeyNames="NET_CRD_DET_ID, PTY_ID">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnGridCreated="rgNetworkCardDetails_OnGridCreated" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="2" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgNetworkCardDetails" />
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="NET_CRD_DET_ID, PTY_ID"
                                                EditMode="EditForms" DataSourceID="edsNetworkCardDetails" AllowMultiColumnSorting="true"
                                                CommandItemDisplay="Top">
                                                <CommandItemTemplate>
                                                    <table id="tblCmd" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    OnClientClick="return AddNewRecordButton_OnClientClick(this);" ToolTip="Add Network Card Detail"
                                                                    CommandName="InitInsert" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="InitInsertButton" CommandName="InitInsert" runat="server" Text="Add Network Card Detail"
                                                                    SkinID="NoBold" OnClientClick="return AddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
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
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save" UpdateText="Update" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                        HeaderStyle-Width="50px">
                                                        <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="IMAGES.DESCRIPTION" FilterControlAltText="Filter IMAGES.DESCRIPTION column"
                                                        AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Image" SortExpression="IMAGES.DESCRIPTION"
                                                        UniqueName="IMAGES.DESCRIPTION" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblImages" runat="server" Text='<%# Eval("IMAGES.DESCRIPTION") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="240px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="240px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="NET_INFO_1" FilterControlAltText="Filter NET_INFO_1 column"
                                                        AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Info 1" SortExpression="NET_INFO_1"
                                                        UniqueName="NET_INFO_1" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInfo1" runat="server" Text='<%# Eval("NET_INFO_1") %>' SkinID="NoBold"
                                                                wrap="true"></asp:Label>
                                                            <asp:LinkButton ID="lnkInfo1Description" runat="server" Text='<%# Eval("NET_INFO_1") %>'
                                                                ForeColor="Blue" Font-Bold="false">
                                                            </asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="NET_INFO_2" FilterControlAltText="Filter NET_INFO_2 column"
                                                        AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Info 2" SortExpression="NET_INFO_2"
                                                        UniqueName="NET_INFO_2" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInfo2" runat="server" Text='<%# Eval("NET_INFO_2") %>' wrap="true"
                                                                SkinID="NoBold"></asp:Label>
                                                            <asp:LinkButton ID="lnkInfo2Description" runat="server" Text='<%# Eval("NET_INFO_2") %>'
                                                                ForeColor="Blue" Font-Bold="false">
                                                            </asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="NET_INFO_3" FilterControlAltText="Filter NET_INFO_3 column"
                                                        AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Info 3" SortExpression="NET_INFO_3"
                                                        UniqueName="NET_INFO_3" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInfo3" runat="server" Text='<%# Eval("NET_INFO_3") %>' SkinID="NoBold"
                                                                wrap="true"></asp:Label>
                                                            <asp:LinkButton ID="lnkInfo3Description" runat="server" Text='<%# Eval("NET_INFO_3") %>'
                                                                ForeColor="Blue" Font-Bold="false">
                                                            </asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="NET_INFO_4" FilterControlAltText="Filter NET_INFO_4 column"
                                                        AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Info 4" SortExpression="NET_INFO_4"
                                                        UniqueName="NET_INFO_4" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInfo4" runat="server" Text='<%# Eval("NET_INFO_4") %>' SkinID="NoBold"
                                                                wrap="true"></asp:Label>
                                                            <asp:LinkButton ID="lnkInfo4Description" runat="server" Text='<%# Eval("NET_INFO_4") %>'
                                                                ForeColor="Blue" Font-Bold="false">
                                                            </asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="NET_INFO_5" FilterControlAltText="Filter NET_INFO_5 column"
                                                        AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Info 5" SortExpression="NET_INFO_5"
                                                        UniqueName="NET_INFO_5" FilterControlWidth="70%">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInfo5" runat="server" Text='<%# Eval("NET_INFO_5") %>' SkinID="NoBold"
                                                                wrap="true"></asp:Label>
                                                            <asp:LinkButton ID="lnkInfo5Description" runat="server" Text='<%# Eval("NET_INFO_5") %>'
                                                                ForeColor="Blue" Font-Bold="false">
                                                            </asp:LinkButton>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteColumn"
                                                        ConfirmTextFormatString="Are you sure you want to delete this Image - {0}?" ConfirmTextFields="IMAGES.DESCRIPTION">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                                <EditFormSettings EditFormType="Template">
                                                    <FormTableItemStyle VerticalAlign="Top" />
                                                    <FormTableAlternatingItemStyle VerticalAlign="Top" Width="729px" />
                                                    <FormTemplate>
                                                        <table id="tblPainDetails" runat="server" cellpadding="2" cellspacing="0" border="0"
                                                            style="background-color: #CCFFCC">
                                                            <tr>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblImages" runat="server" Text="Image"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadComboBox ID="rcbImages" runat="server" Filter="StartsWith" HighlightTemplatedItems="true"
                                                                        DataValueField="IMG_ID" DataTextField="DESCRIPTION" MarkFirstMatch="true" DataSourceID="sdsImages"
                                                                        ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%# Bind("IMG_ID") %>' EmptyMessage="Select"
                                                                        AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing" DropDownWidth="450px"
                                                                        TabIndex="10" AutoPostBackOnFilter="true" Width="450px">
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblrfImages" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvImages" runat="server" ControlToValidate="rcbImages"
                                                                        ValidationGroup="vgNetworkCardDetails" Display="Dynamic" ErrorMessage="Please select Image"
                                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblInfo1" runat="server" Text="Info 1"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbInfo1" runat="server" MaxLength="4000" TabIndex="11" Width="800px"
                                                                        TextMode="MultiLine" Text='<%# Bind("NET_INFO_1") %>'>
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top">
                                                                    <asp:Label ID="lblInfo2" runat="server" Text="Info 2"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbInfo2" runat="server" MaxLength="4000" TabIndex="12" Width="800px"
                                                                        TextMode="MultiLine" Text='<%# Bind("NET_INFO_2") %>'>
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td>
                                                                    <asp:Label ID="lblInfo3" runat="server" Text="Info 3"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbInfo3" runat="server" MaxLength="4000" TabIndex="13" Width="800px"
                                                                        TextMode="MultiLine" Text='<%# Bind("NET_INFO_3") %>'>
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td>
                                                                    <asp:Label ID="lblInfo4" runat="server" Text="Info 4"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbInfo4" runat="server" MaxLength="4000" TabIndex="14" Width="800px"
                                                                        TextMode="MultiLine" Text='<%# Bind("NET_INFO_4") %>'>
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td>
                                                                    <asp:Label ID="lblInfo5" runat="server" Text="Info 5"></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadTextBox ID="rtbInfo5" runat="server" MaxLength="4000" TabIndex="15" Width="800px"
                                                                        TextMode="MultiLine" Text='<%# Bind("NET_INFO_5") %>'>
                                                                    </telerik:RadTextBox>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td align="center" colspan="6" style="width: 100%">
                                                                    <asp:ImageButton ID="btnInsert" runat="server" CommandName='<%# IIf((TypeOf(Container) is GridEditFormInsertItem), "PerformInsert", "Update")%>'
                                                                        ImageUrl="~/Picture/Update.gif" ToolTip="Save" TabIndex="16" CausesValidation="true"
                                                                        ValidationGroup="vgNetworkCardDetails" />&nbsp;
                                                                    <asp:ImageButton ID="btnCancel" runat="server" TabIndex="17" ImageUrl="~/Picture/Cancel.Gif"
                                                                        CommandName="Cancel" ToolTip="Cancel" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </FormTemplate>
                                                </EditFormSettings>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsNetworkCardDetails" runat="server" DefaultContainerName="CardEntities"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="NETWORK_CARD_DETAILS" EntityTypeFilter="NETWORK_CARD_DETAILS"
                                            OrderBy="it.IMAGES.DESCRIPTION" Include="IMAGES">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="hfPtyId" DbType="Int32" Name="PTY_ID" PropertyName="Value" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:ControlParameter ControlID="hfPtyId" DbType="Int32" Name="PTY_ID" PropertyName="Value" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                        <asp:SqlDataSource ID="sdsImages" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand="SELECT
                                                                description
                                                                , img_id
                                                          FROM
                                                              images img
                                                          ORDER BY
                                                                description
                                                          "></asp:SqlDataSource>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadWindow ID="rwNetworks" runat="server" AutoSize="True" Behaviors="Move,Close"
                    DestroyOnClose="true" Modal="True" Title="Find Parties" KeepInScreenBounds="true"
                    VisibleStatusbar="false" OnClientShow="rwNetworks_OnClientShow">
                    <ContentTemplate>
                        <table id="tblParties" runat="server">
                            <tr>
                                <td align="center">
                                    <telerik:RadGrid ID="rgNetworks" runat="server" AllowFilteringByColumn="True" GridLines="None"
                                        ResolvedRenderMode="Classic" AutoGenerateColumns="False" AllowMultiRowSelection="false"
                                        AllowPaging="true" Width="600px" AllowSorting="true" GroupPanelPosition="Top"
                                        PageSize="50" PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" />
                                            <ClientEvents OnGridCreated="rgNetworks_OnGridCreated" OnRowSelected="rgNetworks_OnRowSelected"
                                                OnCommand="rgNetworks_OnCommand" />
                                        </ClientSettings>
                                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="None"
                                            DataKeyNames="PTY_ID" TableLayout="Auto" Width="580px">
                                            <NoRecordsTemplate>
                                                <center>
                                                    No records to display.
                                                </center>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridClientSelectColumn HeaderStyle-Width="30px" ItemStyle-Width="30px" ItemStyle-HorizontalAlign="Center"
                                                    ItemStyle-Wrap="false">
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridBoundColumn DataField="PTY_ID" FilterControlAltText="Filter PTY_ID column"
                                                    HeaderText="Pty ID" SortExpression="PTY_ID" UniqueName="PTY_ID" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="StartsWith" Visible="false">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                    <ItemStyle Width="0px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="PTY_NUM" FilterControlAltText="Filter PTY_NUM column"
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Party Num"
                                                    SortExpression="PTY_NUM" UniqueName="PTY_NUM" FilterControlWidth="100px">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    <ItemStyle Width="100px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Name"
                                                    SortExpression="NAME" UniqueName="NAME" FilterControlWidth="200px">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                    <ItemStyle Width="200px" />
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                                <td>
                                    <asp:Button ID="btnFindParties" runat="server" Style="display: none;" />
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadWindow ID="rwShowDescription" runat="server" VisibleStatusbar="false"
                    KeepInScreenBounds="true" Behaviors="Close, Move" Modal="true">
                    <ContentTemplate>
                        <table id="tblDisplayDescription" runat="server" width="800px">
                            <tr>
                                <td id="Td1" runat="server" style="padding-left: 10px">
                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold"></asp:Label>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
