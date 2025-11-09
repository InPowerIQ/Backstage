<%@ Page Language="VB" AutoEventWireup="false" CodeFile="IneligibleCodes.aspx.vb"
    Inherits="Admin_IneligibleCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmIneligibleCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmIneligibleCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpIneligibleCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramIneligibleCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblIneligibleCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblIneligibleCodes" LoadingPanelID="ralpIneligibleCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbIneligibleCodes" runat="server">
            <script language="javascript" type="text/javascript">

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

                function rgIneligibleCodes_OnGridCreated(sender, args) {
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
                    var scrollArea = $find("<%= rgIneligibleCodes.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.7;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgIneligibleCodes.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgIneligibleCodes.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgIneligibleCodes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgIneligibleCodes.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgIneligibleCodes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        if ($find("<%= rgIneligibleCodes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgIneligibleCodes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                }


                function rcbEDIReasonCode_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        $find(sender.get_id().replace("rcbEDIReasonCode", "rtbEDIReasonDesc")).set_value($telerik.findElement(eventArgs.get_item().get_element(), "lblReason").innerHTML);
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());

                        }
                    }
                }

                function lnkViewMessage_OnClientClick(sender) {
                    var Message = sender.getAttribute('Message');
                    $find("<%= rwShowMessage.ClientID %>").show();
                    document.getElementById("rwShowMessage_C_rtbMessage").innerHTML = sender.getAttribute('Message');
                    $find("<%= rwShowMessage.ClientID %>").set_height(document.getElementById("<%= tblDisplayMessage.ClientID %>").clientHeight + 50);
                    $find("<%= rwShowMessage.ClientID %>").set_width(document.getElementById("<%= tblDisplayMessage.ClientID %>").clientWidth + 20);
                    return false;
                }


                function lnkViewIneMessage_OnClientClick(sender) {
                    var Message = sender.getAttribute('IneMessage');
                    $find("<%= rwShowINEMessage.ClientID %>").show();
                    document.getElementById("rwShowINEMessage_C_rtbINEMessage").innerHTML = sender.getAttribute('IneMessage');
                    $find("<%= rwShowINEMessage.ClientID %>").set_height(document.getElementById("<%= tblINEDisplayMessage.ClientID %>").clientHeight + 50);
                    $find("<%= rwShowINEMessage.ClientID %>").set_width(document.getElementById("<%= tblINEDisplayMessage.ClientID %>").clientWidth + 20);
                    return false;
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

            </script>
        </telerik:RadScriptBlock>
        <table id="tblIneligibleCodes" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgIneligibleCodes" runat="server" CellSpacing="0" DataSourceID="edsIneligibleCodes"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="100%" AllowSorting="true" AllowFilteringByColumn="false">
                        <ValidationSettings ValidationGroup="vgIneligible" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" FrozenColumnsCount="2" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgIneligibleCodes_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="INE_ID" DataSourceID="edsIneligibleCodes"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Ineligible Codes" />
                            <CommandItemTemplate>
                                <table id="tblCommandtemplate" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Ineligible Code" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Ineligible Code"
                                                ForeColor="White" CommandName="InitInsert"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="INE_CODE" FilterControlAltText="Filter INE_CODE column"
                                    HeaderText="Code" SortExpression="INE_CODE" UniqueName="INE_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCode" runat="server" Text='<%# Bind("INE_CODE") %>' MaxLength="10"
                                            TabIndex="1" Width="85%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCodeImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                            ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgIneligible"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCode" runat="server" Text='<%# Eval("INE_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="True"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INE_COMMENT" FilterControlAltText="Filter INE_COMMENT column"
                                    HeaderText="Comment" SortExpression="INE_COMMENT" UniqueName="INE_COMMENT" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbComment" runat="server" Text='<%# Bind("INE_COMMENT") %>'
                                            TabIndex="2" TextMode="MultiLine" Width="90%" MaxLength="2000" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCommentimportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvComment" runat="server" ControlToValidate="rtbComment"
                                            ErrorMessage="Please enter Comment" ForeColor="Red" ValidationGroup="vgIneligible"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <itemtemplate>
                                        <asp:Label ID="lblComment" runat="server" Text='<%# Bind("INE_COMMENT") %>'
                                            SkinID="NoBold"></asp:Label>
                                        <asp:LinkButton ID="lnkComment" runat="server" Font-Bold="true" ForeColor="Blue" Text="..." CommandArgument='<%# Bind("INE_COMMENT") %>'
                                            Visible="false" OnClientClick="return lnkViewIneMessage_OnClientClick(this);" ></asp:LinkButton>
                                    </itemtemplate>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="True"
                                        Width="500px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="500px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PRIMARY_PATIENT_RESP_FLAG" FilterControlAltText="Filter PRIMARY_PATIENT_RESP_FLAG column"
                                    HeaderText="Primary Patient Resp?" SortExpression="PRIMARY_PATIENT_RESP_FLAG"
                                    AutoPostBackOnFilter="true" UniqueName="PRIMARY_PATIENT_RESP_FLAG" FilterControlWidth="70%"
                                    CurrentFilterFunction="EqualTo">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbPrimaryPatientResp" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRIMARY_PATIENT_RESP_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbPrimaryPatientResp_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbPrimaryPatientResp" runat="server">
                                            <script type="text/javascript">
                                                function rcbPrimaryPatientResp_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("PRIMARY_PATIENT_RESP_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("PRIMARY_PATIENT_RESP_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbPrimaryResp" runat="server" Checked='<%# IIF(Eval("PRIMARY_PATIENT_RESP_FLAG")="Y","True","False") %>'
                                            TabIndex="3" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbPrimaryResp" runat="server" Checked="true" TabIndex="3" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbPrimaryResp" runat="server" Checked='<%# IIF(Eval("PRIMARY_PATIENT_RESP_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="True"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="OTHER_CARR_PATIENT_RESP_FLAG" FilterControlAltText="Filter OTHER_CARR_PATIENT_RESP_FLAG column"
                                    HeaderText="Other Carr Patient Resp?" SortExpression="OTHER_CARR_PATIENT_RESP_FLAG"
                                    FilterControlWidth="70%" UniqueName="OTHER_CARR_PATIENT_RESP_FLAG" CurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbOtherCarrPatientResp" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("OTHER_CARR_PATIENT_RESP_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbOtherCarrPatientResp_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbOtherCarrPatientResp" runat="server">
                                            <script type="text/javascript">
                                                function rcbOtherCarrPatientResp_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("OTHER_CARR_PATIENT_RESP_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("OTHER_CARR_PATIENT_RESP_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbOtherPatient" runat="server" Checked='<%# IIF(Eval("OTHER_CARR_PATIENT_RESP_FLAG")="Y","True","False") %>'
                                            TabIndex="4" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbOtherPatient" runat="server" Checked="true" TabIndex="4" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbOtherPatient" runat="server" Checked='<%# IIF(Eval("OTHER_CARR_PATIENT_RESP_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SEND_EOB_FLAG" FilterControlAltText="Filter SEND_EOB_FLAG column"
                                    HeaderText="Send EOB?" SortExpression="SEND_EOB_FLAG" UniqueName="SEND_EOB_FLAG"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSendEOB" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SEND_EOB_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbSendEOB_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbSendEOB" runat="server">
                                            <script type="text/javascript">
                                                function rcbSendEOB_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("SEND_EOB_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("SEND_EOB_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbSendEob" runat="server" Checked='<%# IIF(Eval("SEND_EOB_FLAG")="Y","True","False") %>'
                                            TabIndex="5" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbSendEob" runat="server" Checked="true" TabIndex="5" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbSendEob" runat="server" Checked='<%# IIF(Eval("SEND_EOB_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="True"
                                        Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EDI_REASON_CODES.EDI_REASON_CODE" FilterControlAltText="Filter EDI_REASON_CODES.EDI_REASON_CODE Column"
                                    HeaderText="EDI Reason" SortExpression="EDI_REASON_CODES.EDI_REASON_CODE" UniqueName="EDI_REASON_CODES.EDI_REASON_CODE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbEDIReasonCode" runat="server" DataSourceID="edsEDIReasonCodes"
                                            DataTextField="EDI_REASON_CODE" DataValueField="EDI_REASON_ID" HighlightTemplatedItems="true"
                                            Width="90px" DropDownWidth="600%" AppendDataBoundItems="true" MarkFirstMatch="true"
                                            TabIndex="6" EmptyMessage="select" AllowCustomText="true" SelectedValue='<%# Bind("EDI_REASON_ID") %>'
                                            OnClientSelectedIndexChanged="rcbEDIReasonCode_OnClientSelectedIndexChanged"
                                            AutoPostBack="false" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <HeaderTemplate>
                                                <table width="600px">
                                                    <tr>
                                                        <td align="left" width="150px">
                                                            <asp:Label ID="lblEDIReasonCodeHdr" runat="server" Text="EDI Reason Code"></asp:Label>
                                                        </td>
                                                        <td align="left" width="450px">
                                                            <asp:Label ID="lblEDIReasonHdr" runat="server" Text="EDI Reason"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table width="600px">
                                                    <tr>
                                                        <td align="left" width="150px">
                                                            <asp:Label ID="lblReasonCode" runat="server" Text='<%# Eval("EDI_REASON_CODE") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td align="left" width="450px">
                                                            <asp:Label ID="lblReason" runat="server" Text='<%# Eval("EDI_REASON") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblManEDIReason" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvEDIReason" runat="server" ControlToValidate="rcbEDIReasonCode"
                                            ErrorMessage="Please select EDI Reason" ForeColor="Red" ValidationGroup="vgIneligible"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEDIReasonCode" runat="server" Text='<%# Eval("EDI_REASON_CODES.EDI_REASON_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="True"
                                        Width="130px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EDI_REASON_CODES.EDI_REASON" FilterControlAltText="Filter EDI_REASON_CODES.EDI_REASON Column"
                                    HeaderText="EDI Reason Description" SortExpression="EDI_REASON_CODES.EDI_REASON"
                                    UniqueName="EDI_REASON_CODES.EDI_REASON" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEDIReasonDesc" runat="server" Text='<%# Eval("EDI_REASON_CODES.EDI_REASON") %>'
                                            TextMode="MultiLine" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" Width="90%">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbEDIReasonDesc" runat="server" TextMode="MultiLine" ReadOnly="true"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Width="90%">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEDIReasonDesc" runat="server" Text='<%# Eval("EDI_REASON_CODES.EDI_REASON") %>'
                                            SkinID="NoBold"></asp:Label>
                                        <asp:LinkButton ID="lnkEDIReasonDesc" ForeColor="Blue" runat="server" Text="..."
                                            CommandArgument='<%# Eval("EDI_REASON_CODES.EDI_REASON") %>' Visible="false"
                                            OnClientClick="return lnkViewMessage_OnClientClick(this);" Font-Bold="true"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="400px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="400px" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteCommandcolumn" ConfirmTextFields="INE_CODE" ConfirmTextFormatString="Are you sure you want to delete this Ineligible Code - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsIneligibleCodes" runat="server" DefaultContainerName="ClaimCodesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="INELIGIBLE_CODES" Include="EDI_REASON_CODES" OrderBy="it.INE_CODE">
                        <InsertParameters>
                            <asp:Parameter DbType="String" Name="PRIMARY_PATIENT_RESP_FLAG" />
                            <asp:Parameter DbType="String" Name="OTHER_CARR_PATIENT_RESP_FLAG" />
                            <asp:Parameter DbType="String" Name="SEND_EOB_FLAG" />
                            <asp:Parameter DbType="String" Name="CONSIDER_DUP_CHECK_FLAG" DefaultValue="Y" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter DbType="String" Name="PRIMARY_PATIENT_RESP_FLAG" />
                            <asp:Parameter DbType="String" Name="OTHER_CARR_PATIENT_RESP_FLAG" />
                            <asp:Parameter DbType="String" Name="SEND_EOB_FLAG" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsEDIReasonCodes" runat="server" DefaultContainerName="ClaimCodesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="EDI_REASON_CODES" OrderBy="it.EDI_REASON_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td width="800px">
                    <telerik:RadWindow ID="rwShowMessage" runat="server" VisibleStatusbar="false" Title="Message"
                        KeepInScreenBounds="true" Behaviors="Close, Move" Modal="true" Width="800px">
                        <ContentTemplate>
                            <table id="tblDisplayMessage" runat="server" width="800px">
                                <tr>
                                    <td>
                                        <telerik:RadTextBox ID="rtbMessage" runat="server" TextMode="MultiLine" ReadOnly="true"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Width="800px" Height="100px">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwShowINEMessage" runat="server" VisibleStatusbar="false"
                        Title="Message" KeepInScreenBounds="true" Behaviors="Close, Move" AutoSize="true"
                        Modal="true" AutoSizeBehaviors="Width, Height">
                        <ContentTemplate>
                            <table id="tblINEDisplayMessage" runat="server" width="800px">
                                <tr>
                                    <td>
                                        <telerik:RadTextBox ID="rtbINEMessage" runat="server" TextMode="MultiLine" ReadOnly="true"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Width="800px" Height="100px">
                                        </telerik:RadTextBox>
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
