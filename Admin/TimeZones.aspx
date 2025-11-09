<%@ Page Language="VB" AutoEventWireup="false" CodeFile="TimeZones.aspx.vb" Inherits="Admin_Time_Zones" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmTimeZones" runat="server">
    <telerik:RadScriptManager ID="rsmTimeZones" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="ralpTimeZones" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramTimeZones" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblTimeZones">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTimeZones" LoadingPanelID="ralpTimeZones" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbTimeZones" runat="server">
            <script type="text/javascript" language="javascript">

                var browserWinHeight;

                //                Redirect To WelcomeScreen

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rgTimeZones_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgTimeZones.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.7;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgTimeZones.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgTimeZones.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgTimeZones.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgTimeZones.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgTimeZones.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        if ($find("<%= rgTimeZones.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgTimeZones.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }



                function pageLoad(sender, args) {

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
                    rgTimeZones_OnGridCreated();

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function rtbDbRelativeHours_OnKeyPress(sender, eventArgs) {
                    var k = eventArgs.get_keyCode()
                    if (!(k >= 48 && k <= 57)) {
                        eventArgs.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblTimeZones" runat="server" width="70%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgTimeZones" runat="server" DataSourceID="edsTimeZones" GroupPanelPosition="Top"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" ResolvedRenderMode="Classic"
                        AllowAutomaticUpdates="True" CellSpacing="-1" AllowFilteringByColumn="false"
                        AllowSorting="True">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgTimeZones_OnGridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="edsTimeZones" EditMode="InPlace"
                            DataKeyNames="WRK_TIME_ZONE_ID" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add Time Zone" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Time Zone"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkRptFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="TimeZonesEditCmdClmn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="WRK_TIME_ZONE_CODE" FilterControlAltText="Filter WRK_TIME_ZONE_CODE column"
                                    HeaderText="Wrk Time Zone Code" FilterControlWidth="80%" SortExpression="WRK_TIME_ZONE_CODE"
                                    AllowFiltering="true" UniqueName="WRK_TIME_ZONE_CODE" AllowSorting="true" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbWrkTimeZone" runat="server" Width="80%" MaxLength="10"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Text='<%# Bind("WRK_TIME_ZONE_CODE") %>' TabIndex="1" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfWrkTimeZoneCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvWrkTimeZoneCode" runat="server" ControlToValidate="rtbWrkTimeZone"
                                            Display="Dynamic" ErrorMessage="Please enter Wrk Time Zone " ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblWrkTimeZoneCode" runat="server" SkinID="NoBold" Text='<%# Eval("WRK_TIME_ZONE_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="25%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    AllowFiltering="true" FilterControlWidth="80%" AllowSorting="true" AutoPostBackOnFilter="true"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="80%" MaxLength="60"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Text='<%# Bind("DESCRIPTION") %>' TabIndex="2" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" SkinID="NoBold" runat="server" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="50%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DB_RELATIVE_HOURS" DataType="System.Int16"
                                    FilterControlAltText="Filter DB_RELATIVE_HOURS column" HeaderText="CST Relative Hours"
                                    FilterControlWidth="70%" AllowSorting="true" AllowFiltering="true" AutoPostBackOnFilter="true"
                                    SortExpression="DB_RELATIVE_HOURS" UniqueName="DB_RELATIVE_HOURS">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbDbRelativeHours" runat="server" Width="90%" MaxLength="3"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MinValue="-99" MaxValue="99" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0"
                                            TabIndex="3" Text='<%# Bind("DB_RELATIVE_HOURS") %>'>
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblDbRelativeHours" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvDB_RELATIVE_HOURS" runat="server" ControlToValidate="rntbDbRelativeHours"
                                            Display="Dynamic" ErrorMessage="Please enter CST Relative Hours" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDB_RELATIVE_HOURS" runat="server" SkinID="NoBold" Text='<%# Eval("DB_RELATIVE_HOURS") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="15%" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="TimeZonesDelCmdClmn"
                                    ConfirmTextFormatString="Are you sure you want to delete this Wrk Time Zone - {0}?"
                                    ConfirmTextFields="WRK_TIME_ZONE_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsTimeZones" runat="server" ConnectionString="name=AdminPayrollEntities"
                        OrderBy="it.WRK_TIME_ZONE_CODE" EnableDelete="true" EnableInsert="true" EnableUpdate="true"
                        DefaultContainerName="AdminPayrollEntities" EnableFlattening="False" EntitySetName="WORKSITE_TIMEZONES">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
