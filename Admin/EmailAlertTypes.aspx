<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EmailAlertTypes.aspx.vb"
    Inherits="Admin_EmailAlertTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="frmAlertTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmAlertTypes" runat="server">
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rbScriptblck" runat="server">
            <script language="javascript" type="text/javascript">
                function rgAlertTypes_OnGridCreated(sender, args) {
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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (browserWinHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 5 + "px";
                    }
                    else {
                        scrollArea.style.height = (browserWinHeight - 155) + "px";
                    }
                    if ($find("rgAlertTypes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgAlertTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgAlertTypes_OnGridCreated($find("<%= rgAlertTypes.ClientID %>"), '');
                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpAlertTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampAlertTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAlertTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAlertTypes" LoadingPanelID="ralpAlertTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblAlertTypes" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAlertTypes" runat="server" CellSpacing="0" DataSourceID="edsAlertTypes"
                        Width="80%" GridLines="None" AllowAutomaticDeletes="True" AllowFilteringByColumn="false"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" EnableLinqExpressions="False"
                        AllowSorting="True">
                        <ValidationSettings ValidationGroup="valAlertTypes" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgAlertTypes_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                            DataKeyNames="ALR_TYP_ID" DataSourceID="edsAlertTypes" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Alert Type" />
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Alert Type" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Alert Type"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="70px">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 63px; white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                    InsertText="Save" UpdateText="Update">
                                    <HeaderStyle Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ALR_TYP_CODE" FilterControlAltText="Filter ALR_TYP_CODE column"
                                    HeaderText="Alert Type" SortExpression="ALR_TYP_CODE" UniqueName="ALR_TYP_CODE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAlertTypes" runat="server" Text='<%# Bind("ALR_TYP_CODE") %>'
                                            Width="60%" MaxLength="10" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvAlertTypes" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvAlretTypes" runat="server" ControlToValidate="rtbAlertTypes"
                                            Display="Dynamic" ErrorMessage="Please enter Alert Type" ForeColor="Red" ValidationGroup="valAlertTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAlertType" runat="server" SkinID="NoBold" Text='<%# Eval("ALR_TYP_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="30%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            Width="90%" MaxLength="60" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valAlertTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60%" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="60%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Alert Type - {0}?"
                                    ConfirmTextFields="ALR_TYP_CODE" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteCommandColumn">
                                    <HeaderStyle Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsAlertTypes" runat="server" DefaultContainerName="GeneralEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="EMAIL_ALERT_TYPES">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red" Text=""></asp:Label>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
