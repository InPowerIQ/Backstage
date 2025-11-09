<%@ Page Language="VB" AutoEventWireup="false" CodeFile="HrReminderTypes.aspx.vb"
    Inherits="Admin_HrRemainderTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmHrReminderTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmHrReminderTypes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpHrReminderTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramHrReminderTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblHrReminderTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblHrReminderTypes" LoadingPanelID="ralpHrReminderTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbHrReminderTypes" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rgHrReminderTypes_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 135;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                window.onresize = function () {
                    rgHrReminderTypes_OnGridCreated($find("<%= rgHrReminderTypes.ClientID%>"), ' ');
                }
              
            </script>
        </telerik:RadScriptBlock>
        <table id="tblHrReminderTypes" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgHRReminderTypes" runat="server" DataSourceID="edsHrReminderTypes"
                        GroupPanelPosition="Top" Width="70%" AllowFilteringByColumn="False" AllowAutomaticDeletes="true"
                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowSorting="True">
                        <ValidationSettings ValidationGroup="ValHrReminderTypes" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgHrReminderTypes_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="HR_REMIND_ID" DataSourceID="edsHrReminderTypes"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add HR Reminder Type" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add HR Reminder Type" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add HR Reminder Type"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="90%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="95%">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditHrRemindCode"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="HR_REMIND_CODE" FilterControlAltText="Filter HR_REMIND_CODE column"
                                    HeaderText="Reminder Code" SortExpression="HR_REMIND_CODE" UniqueName="HR_REMIND_CODE"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbHrRemindCode" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Text='<%# Bind("HR_REMIND_CODE") %>' Width="80%" TabIndex="1" MaxLength="10"
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandHrRemindCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvHrRemindCode" runat="server" ControlToValidate="rtbHrRemindCode"
                                            Display="Dynamic" ErrorMessage="Please enter Reminder Code" ForeColor="Red"
                                            ValidationGroup="ValHrReminderTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblReminderCode" runat="server" Text='<%# Eval("HR_REMIND_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="90%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Text='<%# Bind("DESCRIPTION") %>' Width="90%" MaxLength="60" Style="text-transform: uppercase"
                                            TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManHrReminderTypes" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvRemindCode" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValHrReminderTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="260px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="260px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteHrReminderTypes"
                                    ConfirmTextFormatString="Are you sure you want to delete the HR Reminder Type - {0}?"
                                    ConfirmTextFields="HR_REMIND_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsHrReminderTypes" runat="server" DefaultContainerName="AdminPayrollHREntities"
                        EnableFlattening="False" EnableInsert="true" EnableDelete="true" EnableUpdate="true"
                        EntitySetName="HR_REMINDER_TYPES" OrderBy="it.HR_REMIND_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
