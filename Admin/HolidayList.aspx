<%@ Page Language="VB" AutoEventWireup="false" CodeFile="HolidayList.aspx.vb" Inherits="Payroll_HolidayList" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmHolidayList" runat="server">
    <telerik:RadScriptManager ID="rsmHolidayList" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpHolidayList" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramHolidayList" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblHolidayList">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblHolidayList" LoadingPanelID="ralpHolidayList" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbSites" runat="server">
        <script language="javascript" type="text/javascript">

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

            function rgHolidayList_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 160;
                var decideHt = browserWinHeight - otherCtrlHt;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                }
                if ($find("rgHolidayList").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("rgHolidayList").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }

            }

            window.onresize = function () {
                rgHolidayList_OnGridCreated($find("<%= rgHolidayList.ClientID%>"), ' ');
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
          
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblHolidayList" width="100%" runat="server" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgHolidayList" runat="server" AllowPaging="True" DataSourceID="edsHolidayList"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="70%" AllowFilteringByColumn="false"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        AllowSorting="True" AutoGenerateColumns="False">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgHolidayList_OnGridCreated" />
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="HolidayList" />
                        <MasterTableView AllowPaging="False" DataSourceID="edsHolidayList" Width="100%" AllowMultiColumnSorting="True"
                            DataKeyNames="HOL_ID" CommandItemDisplay="Top" EditMode="InPlace" AllowAutomaticDeletes="true"
                            AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                            <CommandItemSettings AddNewRecordText="Add Holiday List" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Holiday List"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditHolidayList">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="HOL_DATE" FilterControlAltText="Filter HOL_DATE column"
                                    DataType="System.DateTime" AutoPostBackOnFilter="true" HeaderText="Date" SortExpression="HOL_DATE"
                                    UniqueName="HOL_DATE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpHolDate" DbSelectedDate='<%# Bind("HOL_DATE") %>' runat="server"
                                            onkeydown="PreventBackSpaceTemp(this, event);" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                                            DateInput-DateFormat="MM-dd-yyyy" Width="90%" DateInput-TabIndex="1">
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblrfvHolDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvHolDate" runat="server" ErrorMessage="Please enter Date"
                                            ValidationGroup="HolidayList" ForeColor="Red" Display="Dynamic" ControlToValidate="rdpHolDate"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblHolDate" runat="server" Text='<%# Eval("HOL_DATE", "{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="15%" HorizontalAlign="Center" Font-Bold="True" />
                                    <ItemStyle Width="15%" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    AutoPostBackOnFilter="true" HeaderText="Description" SortExpression="DESCRIPTION"
                                    UniqueName="DESCRIPTION" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MaxLength="60" Style="text-transform: uppercase;" Width="90%" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvHolDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ErrorMessage="Please enter Description"
                                            ValidationGroup="HolidayList" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbDesc"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="60%" Wrap="False" HorizontalAlign="Center" Font-Bold="True" />
                                    <ItemStyle HorizontalAlign="Left" Width="60%" Wrap="False" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteHolidayList" ConfirmTextFormatString="Are you sure you want to delete the Holiday : {0:MM-dd-yyyy} ?"
                                    ConfirmTextFields="HOL_DATE">
                                    <HeaderStyle Width="8%" />
                                    <ItemStyle Width="8%" Wrap="False" HorizontalAlign="Center" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsHolidayList" runat="server" ConnectionString="name=AdminFlexEntities"
            DefaultContainerName="AdminFlexEntities" EnableFlattening="False" EntitySetName="HOLIDAYS"
            EnableInsert="true" EnableDelete="true" EnableUpdate="true" OrderBy="it.HOL_DATE">
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
