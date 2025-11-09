<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdjustmentComments.aspx.vb"
    Inherits="Admin_AdjustmentComments" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmAdjcomments" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpAdjustmentComments" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramAdjustmentComments" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAdjustmentComments">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAdjustmentComments" LoadingPanelID="ralpAdjustmentComments" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbSites" runat="server">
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


            function rgAdjustmentComments_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 165;
                var decideHt = browserWinHeight - otherCtrlHt;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                }
                if ($find("rgAdjustmentComments").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("rgAdjustmentComments").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            window.onresize = function () {
                rgAdjustmentComments_OnGridCreated($find("<%= rgAdjustmentComments.ClientID%>"), ' ');
            }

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
            
                
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblAdjustmentComments" width="100%" runat="server" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAdjustmentComments" runat="server" DataSourceID="edsAdjustmentComments"
                        AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="false"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True">
                        <ValidationSettings ValidationGroup="AdjustmentComments" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgAdjustmentComments_OnGridCreated" />
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="edsAdjustmentComments"
                            DataKeyNames="ADJ_COM_ID" CommandItemDisplay="Top" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Adjustment Comments" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add Adjustment Comment"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAdjustment" runat="server" Text="Add Adjustment Comment" CommandName="InitInsert"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                Visible="true">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditAdjustmentComments">
                                    <HeaderStyle Width="6%" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle Width="6%" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ADJ_COM_CD" FilterControlAltText="Filter ADJ_COM_CD column" AutoPostBackOnFilter="true"
                                    HeaderText="Code" SortExpression="ADJ_COM_CD" UniqueName="ADJ_COM_CD" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAdjComCode" runat="server" Text='<%# Bind("ADJ_COM_CD") %>'
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase;" Width="80%" TabIndex="1" MaxLength="10">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvAdjComCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvAdjComCode" runat="server" ErrorMessage="Please enter Code"
                                            ForeColor="Red" Display="Dynamic" ControlToValidate="rtbAdjComCode" ValidationGroup="AdjustmentComments"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAdjComCode" runat="server" Text='<%# Eval("ADJ_COM_CD") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="15%" HorizontalAlign="Center" Font-Bold="True" />
                                    <ItemStyle Width="15%" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION" AutoPostBackOnFilter="true"
                                    FilterControlWidth="90%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" TextMode="MultiLine" Text='<%# Bind("DESCRIPTION") %>'
                                            onkeydown="PreventBackSpaceTemp(this, event);" Width="90%" TabIndex="2" MaxLength="255">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ErrorMessage="Please enter Description"
                                            ForeColor="Red" Display="Dynamic" ControlToValidate="rtbDesc" ValidationGroup="AdjustmentComments"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblrfvDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="70%" HorizontalAlign="Center" Font-Bold="True" />
                                    <ItemStyle Width="70%" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteAdjustmentComments" ConfirmTextFormatString="Are you sure you want to delete the Adjustment Comment : {0} ?"
                                    ConfirmTextFields="ADJ_COM_CD">
                                    <HeaderStyle Width="5%" />
                                    <ItemStyle Width="5%" HorizontalAlign="Center" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsAdjustmentComments" runat="server" EnableInsert="true"
                        EnableDelete="true" EnableUpdate="true" DefaultContainerName="ClaimCodesEntities" OrderBy="it.ADJ_COM_CD"
                        EnableFlattening="False" EntitySetName="ADJUSTMENT_COMMENTS">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
