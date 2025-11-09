<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PlaceOfService.aspx.vb"
    Inherits="Admin_TypeOfService" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPlaceOfService" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPlaceOfService" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPlaceOfService" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampPlaceOfService" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPlaceOfService">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPlaceOfService" LoadingPanelID="ralpPlaceOfService" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPlaceOfService" runat="server">
            <script language="javascript" type="text/javascript">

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

                function rgPlaceOfService_OnGridCreated(sender, args) {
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

                    window.onresize = function () {
                        rgPlaceOfService_OnGridCreated($find("<%= rgPlaceOfService.ClientID%>"), ' ');
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPlaceOfService" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPlaceOfService" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="False"
                        AllowSorting="True" CellSpacing="0" DataSourceID="edsPlaceOfService" GridLines="None"
                        Width="75%">
                        <ValidationSettings ValidationGroup="valPlaceOfService" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgPlaceOfService_OnGridCreated" />
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AllowSorting="True" AutoGenerateColumns="False" AllowAutomaticDeletes="True"
                            AllowAutomaticInserts="True" AllowAutomaticUpdates="True" DataKeyNames="POS_ID"
                            DataSourceID="edsPlaceOfService" CommandItemDisplay="Top" EditMode="InPlace"
                            AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add New Place Of Service" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add Place Of Service"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add New Place Of Service"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PlaceOfServiceEdit">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="POS_CODE" FilterControlAltText="Filter POS_CODE column"
                                    HeaderText="Code" SortExpression="POS_CODE" UniqueName="POS_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPOSCode" runat="server" Text='<%# Bind("POS_CODE") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase"
                                            MaxLength="10" Width="80%" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvTOSCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPOSCode" runat="server" ControlToValidate="rtbPOSCode"
                                            Display="Dynamic" ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="valPlaceOfService"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPOSCode" runat="server" Text='<%# Eval("POS_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" Style="text-transform: uppercase"
                                            Width="80%" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valPlaceOfService"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="PlaceOfServiceDelete" ConfirmTextFormatString="Are you sure you want to delete the Place of Service : {0:d} ?"
                                    ConfirmTextFields="POS_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="PlaceOfServiceEdit" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPlaceOfService" runat="server" DefaultContainerName="AdmClaimCodeEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PLACE_OF_SERVICES" OrderBy="it.POS_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
