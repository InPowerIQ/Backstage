<%@ Page Language="VB" AutoEventWireup="false" CodeFile="TypeOfService.aspx.vb" Inherits="Admin_TypeOfService" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmTypeofService" runat="server">
    <telerik:RadScriptManager ID="rsmPlanTypes" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpTOS" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampTOS" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgTOS">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgTOS" LoadingPanelID="ralpTOS" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbTOS" runat="server">
        <script language="javascript" type="text/javascript">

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

            function rgTOS_OnGridCreated(sender, args) {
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
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                }

            }
            window.onresize = function () {
                rgTOS_OnGridCreated($find("<%= rgTOS.ClientID%>"), ' ');
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }          
           
        </script>
    </telerik:RadScriptBlock>
    <table id="tblTOS" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadGrid ID="rgTOS" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                    AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                    Width="60%" CellSpacing="0" DataSourceID="edsTypeOfServices" GridLines="None">
                    <ValidationSettings ValidationGroup="valTOS" />
                    <ClientSettings>
                        <ClientEvents OnGridCreated="rgTOS_OnGridCreated" />
                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        <Selecting AllowRowSelect="true" />
                    </ClientSettings>
                    <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                        DataKeyNames="TOS_ID" DataSourceID="edsTypeOfServices" EditMode="InPlace">
                        <CommandItemSettings AddNewRecordText="Add Type Of Service" RefreshText="" />
                        <RowIndicatorColumn Visible="False">
                        </RowIndicatorColumn>
                        <ExpandCollapseColumn Created="True">
                        </ExpandCollapseColumn>
                        <CommandItemTemplate>
                            <table width="100%" runat="server" id="tblCmdItemTemplate">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" ToolTip="Add Type Of Service" />
                                    </td>
                                    <td style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkAddButton" runat="server" Text="Add Type Of Service" CommandName="InitInsert"
                                            SkinID="NoBold"></asp:LinkButton>
                                    </td>
                                    <td align="right" width="70px" style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" width="63px" style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap;" width="20px">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="TOSEdit" InsertText="Save"
                                UpdateText="Update">
                                <HeaderStyle HorizontalAlign="Center" Width="50px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="TOS_CODE" FilterControlAltText="Filter TOS_CODE column"
                                HeaderText="Code" SortExpression="TOS_CODE" UniqueName="TOS_CODE" FilterControlWidth="70%"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbCode" runat="server" MaxLength="10" ValidationGroup="valTOS"
                                        Style="text-transform: uppercase" Text='<%#Bind("TOS_CODE") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                        Width="75%" TabIndex="1">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                        ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="valTOS" Display="Dynamic"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblCode" runat="server" Text='<%# Eval("TOS_CODE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="True" Width="20%" />
                                <ItemStyle Wrap="True" VerticalAlign="Top" Width="20%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                FilterControlWidth="90%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" ValidationGroup="valTOS"
                                        Style="text-transform: uppercase" Text='<%#Bind("DESCRIPTION") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                        Width="96%" TabIndex="2">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrDesc" runat="server" ForeColor="Red" Text="*" SkinID="NoBold"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDescription"
                                        ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valTOS"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                <ItemStyle VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                UniqueName="TOSDeletecolumn" ConfirmTextFields="TOS_CODE" ConfirmTextFormatString="Are you sure you want to delete this Type of Service - {0}?">
                                <HeaderStyle HorizontalAlign="Center" Width="40px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="40px" />
                            </telerik:GridButtonColumn>
                        </Columns>
                        <EditFormSettings>
                            <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="TOSEdit">
                            </EditColumn>
                        </EditFormSettings>
                        <ItemStyle Wrap="False" />
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsTypeOfServices" runat="server" DefaultContainerName="AdmClaimCodeEntities"
                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                    EntitySetName="TYPE_OF_SERVICES" OrderBy="it.TOS_CODE">
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
