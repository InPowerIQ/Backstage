<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ConditionCodes.aspx.vb"
    Inherits="Admin_ConditionCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCndCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCdnCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCndCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampCndCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tb1CondCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tb1CondCodes" LoadingPanelID="ralpCndCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCondCodes" runat="server">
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

                function rgCondCodes_OnGridCreated(sender, args) {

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
                        rgCondCodes_OnGridCreated($find("<%= rgCondCodes.ClientID%>"), ' ');
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

               
            </script>
        </telerik:RadScriptBlock>
        <table id="tb1CondCodes" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCondCodes" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                        DataSourceID="edsConditionCodes" GridLines="None" Width="60%">
                        <ValidationSettings ValidationGroup="vgConditionCodes" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgCondCodes_OnGridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="COND_ID"
                            DataSourceID="edsConditionCodes" AllowMultiColumnSorting="True" EditMode="InPlace">
                            <NoRecordsTemplate>
                                <div align="center">
                                    No records to display.
                                </div>
                            </NoRecordsTemplate>
                            <CommandItemSettings AddNewRecordText="Add Condition Code" RefreshText="" />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <CommandItemTemplate>
                                <table id="tblConditionCode" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add Condition Code"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkConditionCode" runat="server" Text="Add Condition Code" CommandName="InitInsert"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkConCodeClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkConCodeShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ConditionCodesEdit"
                                    InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" Width="50px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="COND_CODE" FilterControlAltText="Filter COND_CODE column"
                                    HeaderText="Code" SortExpression="COND_CODE" AutoPostBackOnFilter="true" UniqueName="COND_CODE"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCndCodes" runat="server" Text='<%# Bind("COND_CODE") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="76%" MaxLength="10" Style="text-transform: uppercase"
                                            TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvCdCodes" runat="server" ControlToValidate="rtbCndCodes"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgConditionCodes" ErrorMessage="Please enter Code"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCndCodes" runat="server" Text='<%# Eval("COND_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" Wrap="false" />
                                    <ItemStyle Width="20%" Wrap="false" VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" AutoPostBackOnFilter="true"
                                    UniqueName="DESCRIPTION" FilterControlWidth="90%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCndDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="96%" MaxLength="60" Style="text-transform: uppercase"
                                            TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvCdDesc" runat="server" ControlToValidate="rtbCndDesc"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgConditionCodes" ErrorMessage="Please enter Description"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" />
                                    <ItemStyle VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                    UniqueName="CondCodesDelete" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Condition Code - {0}?"
                                    ConfirmTextFields="COND_CODE">
                                    <HeaderStyle HorizontalAlign="Center" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="ConditionCodesEdit" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsConditionCodes" runat="server" DefaultContainerName="AdmClaimCodeEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="CONDITION_CODES" OnInserting="edsConditionCodes_Inserting" OnUpdating="edsConditionCodes_Updating"
                        OrderBy="it.COND_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
