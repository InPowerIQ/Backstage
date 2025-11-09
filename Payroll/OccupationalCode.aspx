<%@ Page Language="VB" AutoEventWireup="false" CodeFile="OccupationalCode.aspx.vb"
    Inherits="Payroll_Occupational" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />    
</head>
<body>
    <form id="fmOccupationalCode" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmOccupationalCode" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpOccupationalCode" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramOccupationalCode" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgOccupCode">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgOccupCode" LoadingPanelID="ralpOccupationalCode" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbOccupationalCode" runat="server">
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
                function rgOccupCode_OnGridCreated(sender, args) {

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
                    if ($find("rgOccupCode").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgOccupCode").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgOccupCode_OnGridCreated($find("<%= rgOccupCode.ClientID%>"), ' ');

                }     
            </script>
        </telerik:RadScriptBlock>
        <table id="tblOccupational" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgOccupCode" AllowPaging="true" PageSize="14" runat="server"
                        DataSourceID="edsOccupationalCodes" AllowFilteringByColumn="false" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" Width="100%" AutoGenerateColumns="False"
                        GroupPanelPosition="Top" AllowSorting="true">
                        <ValidationSettings ValidationGroup="vgOccupational" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgOccupCode_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="edsOccupationalCodes"
                            InsertItemPageIndexAction="ShowItemOnCurrentPage" CommandItemDisplay="Top" DataKeyNames="MT_OCC_ID"
                            EditMode="InPlace" Width="100%" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Occupational Code" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblOccupational" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Occupational Code"  />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddOccupationalCode" runat="server" Text="Add  Occupational Code"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="70px;" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="63px;" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="20px;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditOccupationalCode" InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="OCC_CODE" FilterControlAltText="Filter OCC_CODE column"
                                    HeaderText="Occupation Code" SortExpression="OCC_CODE" UniqueName="OCC_CODE"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbOccupationCode" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            MaxLength="22" Style="text-transform: uppercase" Text='<%# Bind("OCC_CODE") %>'
                                            Width="70%" TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandOccupationCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvOccupationCode" runat="server" ControlToValidate="rtbOccupationCode"
                                            Display="Dynamic" ErrorMessage="Please enter Occupation Code" ForeColor="Red"
                                            ValidationGroup="vgOccupational"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblOccupationCode" runat="server" Text='<%# Eval("OCC_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AutoPostBackOnFilter="true" FilterControlWidth="90%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase" MaxLength="256" Text='<%# Bind("DESCRIPTION") %>'
                                            Width="82%" TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgOccupational"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the  Occupation Code? - {0}"
                                    ConfirmTextFields="OCC_CODE" FilterControlAltText="Filter delete Occupationalcolumn"
                                    UniqueName="DeleteOccupationalCode">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>                           
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsOccupationalCodes" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="OCCUPATIONAL_CODES" OrderBy="it.OCC_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
