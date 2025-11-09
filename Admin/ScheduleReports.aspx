<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ScheduleReports.aspx.vb"
    Inherits="Admin_ScheduleReports" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmScheduleReports" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmScheduleReports" runat="server">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpScheduleReports" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramScheduleReports" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblScheduleReports">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblScheduleReports" LoadingPanelID="ralpScheduleReports" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbScheduleReports" runat="server">
                <script type="text/javascript" language="javascript">

                    var rgScrollPos;
                    var browserWinHeight;
                    var AllowRowSelect = "Y";
                    var SelectedIndex;

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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
                        browserWinHeight = (browserWinHeight - 250);
                        rgScheduleReports_GridCreated($find("<%= rgScheduleReports.ClientID %>"), '');
                        rgAlloeFrq_OnGridCreated($find("<%= rgAlloeFrq.ClientID %>"), '');
                    }

                    function rgScheduleReports_GridCreated(sender, args) {
                        var scrollArea = $find("<%= rgScheduleReports.ClientID %>").GridDataDiv;
                        var provdecidedHt = browserWinHeight * 0.75;
                        scrollArea.scrollTop = rgScrollPos;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgScheduleReports.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }

                            else {
                                scrollArea.style.height = provdecidedHt + "px";
                            }
                        }
                        scrollArea.scrollTop = rgScrollPos;
                    }

                    function rcbFrequency_OnClientSelectedIndexChanged(sender, eventArgs) {
                        var rcbFrequency = sender.get_id();
                        var senderID = sender.get_element().id;
                        var lblDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML
                        document.getElementById(senderID.replace("rcbFrequency", "lblAlloFrqDesc")).innerHTML = lblDesc;
                    }

                    function AlloeFrqAddNewRcrdBn_OnClientClick(sender) {
                        if ($find("<%=rgScheduleReports.clientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Schedule Report");
                            return false;
                        }
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }

                    function lnkAlloeFrqCmdItmTxt_OnClientClick(sender) {
                        if ($find("<%=rgScheduleReports.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Schedule Report");
                            return false;
                        }
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }

                    function rgAlloeFrq_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgAlloeFrq.ClientID %>").GridDataDiv;
                        var provdecidedHt = browserWinHeight * 0.5;

                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgAlloeFrq.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }

                            else {
                                scrollArea.style.height = provdecidedHt + "px";
                            }
                        }
                    }

                    function rgScheduleReports_OnScroll(sender, args) {
                        rgScrollPos = args.scrollTop;
                    }

                    function rgScheduleReports_OnRowClick(sender, args) {
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }
                    }

                    function rgScheduleReports_OnRowSelecting(sender, args) {
                        if (AllowRowSelect == "Y") {
                            if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                                alert("Please save or cancel the Changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                args.set_cancel(true);
                                AllowRowSelect = "N";
                                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                }
                                AllowRowSelect = "Y"
                            }
                        }
                    }

                    function SchRepNewRcrdBn_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }


                    function SchRepCmdItmTxt_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }

                    function rgScheduleReports_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("VgScheduleReports")) {
                                return false;
                            }
                        }
                        if (args.get_commandName() == "Edit") {
                            if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rgAlloeFrq_OnScroll(sender, args) {
                        rgScrollPos = args.scrollTop;
                    }

                    function rgAlloeFrq_OnRowClick(sender, args) {
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }
                    }

                    function rgAlloeFrq_OnRowSelecting(sender, args) {
                        if (AllowRowSelect == "Y") {
                            if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                                alert("Please save or cancel the Changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                args.set_cancel(true);
                                AllowRowSelect = "N";
                                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                }
                                AllowRowSelect = "Y"
                            }
                        }
                    }

                    function rcbServer_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_text());
                            }
                        }
                    }

                    function rcbFrequency_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_text());
                            }
                        }
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function cbSecureEmail_onkeydown(sender, args) {
                        if (args.keyCode == 13) {
                            if (args.preventDefault)
                                args.preventDefault();
                        }
                        return false;
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblScheduleReports" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgScheduleReports" runat="server" DataSourceID="edsScheduleReports"
                            GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                            AllowFilteringByColumn="false" AllowSorting="True" HeaderStyle-Font-Bold="true"
                            Width="99%">
                            <ValidationSettings ValidationGroup="VgScheduleReports"></ValidationSettings>
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnGridCreated="rgScheduleReports_GridCreated" OnScroll="rgScheduleReports_OnScroll"
                                    OnCommand="rgScheduleReports_OnCommand" OnRowClick="rgScheduleReports_OnRowClick"
                                    OnRowSelecting="rgScheduleReports_OnRowSelecting" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="REPORT_ID" DataSourceID="edsScheduleReports"
                                EditMode="InPlace" CommandItemDisplay="Top" AllowMultiColumnSorting="true" Width="100%">
                                <CommandItemSettings AddNewRecordText="Add Schedule Report" />
                                <CommandItemTemplate>
                                    <table id="tblScheduleReportsItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 1%">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Schedule Report" CommandName="InitInsert" OnClientClick="return SchRepNewRcrdBn_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap; width: 5%;">
                                                <asp:LinkButton ID="lnkScheduleReportsCmdItmTxt" CommandName="InitInsert" runat="server"
                                                    OnClientClick="return SchRepCmdItmTxt_OnClientClick(this);" Text="Add Schedule Report"
                                                    SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="97%">
                                                <asp:LinkButton ID="lnkScheduleReportsClearFilter" runat="server" Text="Clear Filter"
                                                    CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap">
                                                <asp:LinkButton ID="lnkScheduleReportsShowFilter" runat="server" Text="Show Filter"
                                                    CommandName="ShowFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="5%" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn FilterControlAltText="Filter SchReptEditCommandColumn column"
                                        UniqueName="SchReptEditCommandColumn" ButtonType="ImageButton">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="4%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="4%" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="REPORT_CODE" FilterControlAltText="Filter REPORT_CODE column"
                                        HeaderText="Type" SortExpression="REPORT_CODE" UniqueName="REPORT_CODE" CurrentFilterFunction="StartsWith"
                                        FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbType" runat="server" MaxLength="20" Width="90%" TabIndex="1"
                                                Style="text-transform: uppercase" Text='<%# Bind("REPORT_CODE") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvType" runat="server" ControlToValidate="rtbType"
                                                ErrorMessage="Please enter Type" ForeColor="Red" Display="Dynamic" ValidationGroup="VgScheduleReports"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRptCode" runat="server" SkinID="NoBold" Text='<%# Eval("REPORT_CODE") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="11%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="11%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="SECURE_EMAIL_FLAG" FilterControlAltText="Filter SECURE_EMAIL_FLAG column"
                                        HeaderText="Secure Email?" SortExpression="SECURE_EMAIL_FLAG" UniqueName="SECURE_EMAIL_FLAG"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="65%">
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="cbSecureEmail" runat="server" TabIndex="2" Checked='<%# IIF(Eval("SECURE_EMAIL_FLAG")="Y","True","False") %>'
                                                onkeydown="cbSecureEmail_onkeydown(this,event);" />
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="cbSecureEmail" runat="server" TabIndex="2" onkeydown="cbSecureEmail_onkeydown(this,event);"/>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbSecureEmail" runat="server" Checked='<%# IIf(Eval("SECURE_EMAIL_FLAG") = "Y", "True", "False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbSecureEmail" runat="server" Width="100%" Filter="StartsWith" MarkFirstMatch="true"
                                                SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("SECURE_EMAIL_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbSecureEmail_OnClientSelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbSecureEmail" runat="server">
                                                <script type="text/javascript">
                                                    function rcbSecureEmail_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("SECURE_EMAIL_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("SECURE_EMAIL_FLAG", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="5%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="REPORT_NAME" FilterControlAltText="Filter REPORT_NAME column"
                                        HeaderText="RDF Name" SortExpression="REPORT_NAME" UniqueName="REPORT_NAME" FilterControlWidth="85%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbRdfName" runat="server" MaxLength="60" Width="90%" TabIndex="3"
                                                Style="text-transform: uppercase" Text='<%# Bind("REPORT_NAME") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfRdfName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvRdfName" runat="server" ControlToValidate="rtbRdfName"
                                                ErrorMessage="Please enter RDF Name" ForeColor="Red" Display="Dynamic" ValidationGroup="VgScheduleReports"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRdfName" runat="server" SkinID="NoBold" Text='<%# Eval("REPORT_NAME") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="16%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="16%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TRDX_REPORT_NAME" FilterControlAltText="Filter TRDX_REPORT_NAME column"
                                        HeaderText="TRDX Name" SortExpression="TRDX_REPORT_NAME" UniqueName="TRDX_REPORT_NAME" FilterControlWidth="85%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbTrdxName" runat="server" MaxLength="60" Width="90%" TabIndex="4"
                                                Text='<%# Bind("TRDX_REPORT_NAME") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfTrdxName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvTrdxName" runat="server" ControlToValidate="rtbTrdxName"
                                                ErrorMessage="Please enter TRDX Name" ForeColor="Red" Display="Dynamic" ValidationGroup="VgScheduleReports"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTrdxName" runat="server" SkinID="NoBold" Text='<%# Eval("TRDX_REPORT_NAME") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="12%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="12%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CALLING_TYPE" FilterControlAltText="Filter CALLING_TYPE column"
                                        HeaderText="Calling Type" SortExpression="CALLING_TYPE" UniqueName="CALLING_TYPE" FilterControlWidth="60%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbCallingType" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                AppendDataBoundItems="true" Width="85%" DropDownWidth="65px" SelectedValue='<%# Bind("CALLING_TYPE") %>'
                                                EmptyMessage="select" TabIndex="5" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="RDF" Value="RDF" />
                                                    <telerik:RadComboBoxItem runat="server" Text="TRDX" Value="TRDX" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfCallingType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvCallingType" runat="server" ControlToValidate="rcbCallingType"
                                                ErrorMessage="Please select Calling Type" ForeColor="Red" Display="Dynamic" ValidationGroup="VgScheduleReports"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCallingType" runat="server" SkinID="NoBold" Text='<%# Eval("CALLING_TYPE") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="7%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="7%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Allow PDF?" UniqueName="ALLOW_PDF_FLAG" DataField="ALLOW_PDF_FLAG"
                                        AutoPostBackOnFilter="true" SortExpression="ALLOW_PDF_FLAG" CurrentFilterFunction="StartsWith" FilterControlWidth="65%"
                                        FilterControlAltText="Filter ALLOW_PDF_FLAG column">
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbPdf" runat="server" Enabled="false" Checked='<%# IIf(Eval("ALLOW_PDF_FLAG") = "Y", "True", "False") %>' />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="cbPdf" runat="server" TabIndex="6" onkeydown="cbSecureEmail_onkeydown(this,event);"/>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="cbPdf" runat="server" TabIndex="6" Checked='<%# IIf(Eval("ALLOW_PDF_FLAG") = "Y", "True", "False") %>' 
                                                onkeydown="cbSecureEmail_onkeydown(this,event);"/>
                                        </EditItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbAllowPdf" runat="server" Width="100%" Filter="StartsWith" MarkFirstMatch="true"
                                                SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ALLOW_PDF_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbAllowPdf_OnClientSelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbAllowPdf" runat="server">
                                                <script type="text/javascript">
                                                    function rcbAllowPdf_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("ALLOW_PDF_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("ALLOW_PDF_FLAG", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <HeaderStyle Width="5%" Font-Bold="true" HorizontalAlign="Center" Wrap="True" />
                                        <ItemStyle Width="5%" HorizontalAlign="center" VerticalAlign="top" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Allow EXCEL?" UniqueName="ALLOW_EXCEL_FLAG" DataField="ALLOW_EXCEL_FLAG" AutoPostBackOnFilter="true"
                                        SortExpression="ALLOW_EXCEL_FLAG" CurrentFilterFunction="StartsWith" FilterControlWidth="65%"
                                        FilterControlAltText="Filter ALLOW_EXCEL_FLAG column">
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbExcel" runat="server" Enabled="false" Checked='<%# IIf(Eval("ALLOW_EXCEL_FLAG") = "Y", "True", "False") %>' />
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="cbExcel" runat="server" TabIndex="7" onkeydown="cbSecureEmail_onkeydown(this,event);"/>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="cbExcel" runat="server" TabIndex="7" Checked='<%# IIf(Eval("ALLOW_EXCEL_FLAG") = "Y", "True", "False") %>' 
                                                onkeydown="cbSecureEmail_onkeydown(this,event);"/>
                                        </EditItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbAllowExcel" runat="server" Width="100%" Filter="StartsWith" MarkFirstMatch="true"
                                                SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ALLOW_EXCEL_FLAG").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbAllowExcel_OnClientSelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbAllowExcel" runat="server">
                                                <script type="text/javascript">
                                                    function rcbAllowExcel_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("ALLOW_EXCEL_FLAG", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("ALLOW_EXCEL_FLAG", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <HeaderStyle Width="5%" Font-Bold="true" HorizontalAlign="Center" Wrap="True" />
                                        <ItemStyle Width="5%" HorizontalAlign="center" VerticalAlign="top" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="REPORT_SERVERS.REP_SERVER_NAME" DataType="System.string"
                                        FilterControlAltText="Filter REPORT_SERVERS.REP_SERVER_NAME column" HeaderText="Server"
                                        SortExpression="REPORT_SERVERS.REP_SERVER_NAME" UniqueName="REPORT_SERVERS.REP_SERVER_NAME"
                                        FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbServer" runat="server" DataSourceID="edsReportServers"
                                                DataTextField="REP_SERVER_NAME" DataValueField="REP_SVR_ID" MarkFirstMatch="true"
                                                HighlightTemplatedItems="true" AppendDataBoundItems="true" Width="90%" DropDownWidth="460px"
                                                EmptyMessage="select" AllowCustomText="true" SelectedValue='<%# Bind("REP_SVR_ID") %>'
                                                TabIndex="8" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                OnClientKeyPressing="rcbServer_OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" width="200px">
                                                                <asp:Label ID="lblRepServerNameHdr" runat="server" Text="Rep Server Name"></asp:Label>
                                                            </td>
                                                            <td align="left" width="200px">
                                                                <asp:Label ID="lblHostNameHdr" runat="server" Text="Host Name"></asp:Label>
                                                            </td>
                                                            <td align="left" width="80px">
                                                                <asp:Label ID="lblActiveHdr" runat="server" Text="Active"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" width="200px">
                                                                <asp:Label ID="lblRepServerName" runat="server" Text='<%# Eval("REP_SERVER_NAME") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="left" width="200px">
                                                                <asp:Label ID="lblHostName" runat="server" Text='<%# Eval("REP_HOSTNAME") %>' SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td align="left" width="80px">
                                                                <asp:Label ID="lblActive" runat="server" Text='<%# Eval("ACTIVE_FLAG") %>' SkinID="NoBold"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfServer" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvServer" runat="server" ControlToValidate="rcbServer"
                                                ErrorMessage="Please select Server" ForeColor="Red" ValidationGroup="VgScheduleReports"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRepServer" runat="server" Text='<%# Eval("REPORT_SERVERS.REP_SERVER_NAME") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" Wrap="True" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="9%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="FAILURE_EMAIL_TO" FilterControlAltText="Filter FAILURE_EMAIL_TO column"
                                        HeaderText="Failure Email To" SortExpression="FAILURE_EMAIL_TO" UniqueName="FAILURE_EMAIL_TO"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbFailEmailTo" runat="server" MaxLength="60" Width="90%"
                                                TabIndex="9" Style="text-transform: uppercase" Text='<%# Bind("FAILURE_EMAIL_TO") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblFailEmailTo" runat="server" SkinID="NoBold" Text='<%# Eval("FAILURE_EMAIL_TO") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="13%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="13%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="FAILURE_MESSAGE" FilterControlAltText="Filter FAILURE_MESSAGE column"
                                        HeaderText="Failure Message" SortExpression="FAILURE_MESSAGE" UniqueName="FAILURE_MESSAGE"
                                        CurrentFilterFunction="StartsWith" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <asp:TextBox ID="tbFailureMessage" runat="server" MaxLength="256" Width="95%"
                                                TextMode="MultiLine" TabIndex="10" Style="text-transform: uppercase" Text='<%# Bind("FAILURE_MESSAGE") %>'></asp:TextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblFailureMessage" runat="server" SkinID="NoBold" Text='<%# Eval("FAILURE_MESSAGE") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="18%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="18%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn FilterControlAltText="Filter column column" UniqueName="SchReptDelCommandColumn"
                                        ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Type - {0}?"
                                        ConfirmTextFields="REPORT_CODE">
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="3%" />
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="3%" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsScheduleReports" runat="server" ConnectionString="name=AdminScheduleEntities"
                            DefaultContainerName="AdminScheduleEntities" EnableDelete="True" EnableFlattening="False"
                            EnableInsert="True" EnableUpdate="True" EntitySetName="SCHEDULED_REPORTS" Include="REPORT_SERVERS"
                            OrderBy="it.REPORT_CODE">
                            <InsertParameters>
                                <asp:Parameter Name="SECURE_EMAIL_FLAG" DbType="String" />
                                <asp:Parameter Name="CALLING_TYPE" DbType="String" />
                                <asp:Parameter Name="ALLOW_PDF_FLAG" DbType="String" />
                                <asp:Parameter Name="ALLOW_EXCEL_FLAG" DbType="String" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:Parameter Name="SECURE_EMAIL_FLAG" DbType="String" />
                                <asp:Parameter Name="CALLING_TYPE" DbType="String" />
                                <asp:Parameter Name="ALLOW_PDF_FLAG" DbType="String" />
                                <asp:Parameter Name="ALLOW_EXCEL_FLAG" DbType="String" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:EntityDataSource ID="edsReportServers" runat="server" ConnectionString="name=AdminScheduleEntities"
                            DefaultContainerName="AdminScheduleEntities" EnableDelete="True" EnableFlattening="False"
                            EnableInsert="True" EnableUpdate="True" EntitySetName="REPORT_SERVERS" OrderBy="it.REP_SERVER_NAME">
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgAlloeFrq" runat="server" DataSourceID="edsSchRepAllowFreq"
                            GridLines="None" Width="50%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="true">
                            <ValidationSettings ValidationGroup="vgAllowedFreq" />
                            <ClientSettings>
                                <ClientEvents OnGridCreated="rgAlloeFrq_OnGridCreated" OnScroll="rgAlloeFrq_OnScroll" OnRowClick="rgAlloeFrq_OnRowClick" OnRowSelecting="rgAlloeFrq_OnRowSelecting" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="131px" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="REP_ALL_FRQ_ID"
                                AllowMultiColumnSorting="true" DataSourceID="edsSchRepAllowFreq" EditMode="InPlace">
                                <CommandItemSettings AddNewRecordText="Add Allowed Frequency" />
                                <CommandItemTemplate>
                                    <table id="tblAlloeFrqItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 1%">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Allowed Frequency" CommandName="InitInsert" OnClientClick="return AlloeFrqAddNewRcrdBn_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap; width: 5%;">
                                                <asp:LinkButton ID="lnkAlloeFrqCmdItmTxt" OnClientClick="return lnkAlloeFrqCmdItmTxt_OnClientClick(this);"
                                                    CommandName="InitInsert" runat="server" Text="Add Allowed Frequency" SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="97%">
                                                <asp:LinkButton ID="lnkAlloeFrqClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap">
                                                <asp:LinkButton ID="lnkAlloeFrqShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="5%" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter AllowFrqEditCommandColumn column"
                                        UniqueName="AllowFrqEditCommandColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="5%" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="SCH_RPT_FREQUENCIES.FREQUENCY" DataType="System.string"
                                        FilterControlAltText="Filter SCH_RPT_FREQUENCIES.FREQUENCY column" HeaderText="Frequency"
                                        SortExpression="SCH_RPT_FREQUENCIES.FREQUENCY" UniqueName="SCH_RPT_FREQUENCIES.FREQUENCY"
                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbFrequency" runat="server" DataSourceID="edsFrequency"
                                                DataTextField="FREQUENCY" DataValueField="SCH_RPT_FRQ_ID" EmptyMessage="select"
                                                SelectedValue='<%# Bind("SCH_RPT_FRQ_ID") %>' Filter="StartsWith" AppendDataBoundItems="true"
                                                Width="170px" DropDownWidth="350px" TabIndex="1" MarkFirstMatch="true" AllowCustomText="true"
                                                HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbFrequency_OnClientSelectedIndexChanged"
                                                ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbFrequency_OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 175px">
                                                                <asp:Label ID="lblFrqHdr" runat="server" Text="Frequency"></asp:Label>
                                                            </td>
                                                            <td style="width: 175px">
                                                                <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 150px; text-align: left;">
                                                                <asp:Label ID="lblFrq" runat="server" Text='<%# Eval("FREQUENCY") %>' SkinID="NoBold"
                                                                    Width="150px"></asp:Label>
                                                            </td>
                                                            <td style="width: 150px; text-align: left;">
                                                                <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"
                                                                    Width="150px"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblFrq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvFrq" runat="server" ControlToValidate="rcbFrequency"
                                                ErrorMessage="Please select Frequency" ForeColor="Red" ValidationGroup="vgAllowedFreq"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAlloFrq" runat="server" Text='<%# Eval("SCH_RPT_FREQUENCIES.FREQUENCY") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="25%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn FilterControlAltText="Filter SCH_RPT_FREQUENCIES.DESCRIPTION column"
                                        DataField="SCH_RPT_FREQUENCIES.DESCRIPTION" HeaderText="Description" SortExpression="SCH_RPT_FREQUENCIES.DESCRIPTION"
                                        UniqueName="Description" DataType="System.String" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblAlloFrqDesc" runat="server" Text='<%# Eval("SCH_RPT_FREQUENCIES.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblAlloFrqDesc" runat="server" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblAlloFequDescription" runat="server" Text='<%# Eval("SCH_RPT_FREQUENCIES.DESCRIPTION") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                        ConfirmTextFormatString="Are you sure you want to delete the Frequency - {0}?"
                                        UniqueName="AllowFrqDelCmdClmn" ConfirmTextFields="SCH_RPT_FREQUENCIES.FREQUENCY">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsSchRepAllowFreq" runat="server" ConnectionString="name=AdminScheduleEntities"
                            DefaultContainerName="AdminScheduleEntities" EnableDelete="True" EnableFlattening="False"
                            EnableInsert="True" EnableUpdate="True" EntitySetName="SCH_REP_ALLOWED_FREQUENCIES"
                            Include="SCH_RPT_FREQUENCIES,SCHEDULED_REPORTS">
                            <InsertParameters>
                                <asp:ControlParameter ControlID="rgScheduleReports" DbType="Int32" Name="REPORT_ID"
                                    PropertyName="SelectedValue" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:ControlParameter ControlID="rgScheduleReports" DbType="Int32" Name="REPORT_ID"
                                    PropertyName="SelectedValue" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:EntityDataSource ID="edsFrequency" runat="server" ConnectionString="name=AdminScheduleEntities"
                            DefaultContainerName="AdminScheduleEntities" EnableDelete="True" EnableFlattening="False"
                            EnableInsert="True" EnableUpdate="True" EntitySetName="SCH_RPT_FREQUENCIES" OrderBy="it.FREQUENCY">
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfRowSelect" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
