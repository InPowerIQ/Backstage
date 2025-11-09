<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NotesTypes.aspx.vb" Inherits="Admin_NotesTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="frmNotesTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmNotesTypes" runat="server">
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rbScriptblck" runat="server">
            <script language="javascript" type="text/javascript">
                function rgNotesTypes_GridCreated(sender, args) {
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
                    if ($find("rgNotesTypes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgNotesTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgNotesTypes_GridCreated($find("<%= rgNotesTypes.ClientID %>"), '');
                }

                function rcbNoteActionType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }

                }
                         
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpNotesTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampNotesTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblNotesTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblNotesTypes" LoadingPanelID="ralpNotesTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblNotesTypes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgNotesTypes" runat="server" DataSourceID="edsNoteTypes" AllowSorting="True"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        AllowFilteringByColumn="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="valNotesTypes" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgNotesTypes_GridCreated" />
                        </ClientSettings>
                        <MasterTableView DataSourceID="edsNoteTypes" AutoGenerateColumns="False" DataKeyNames="NOT_TYPE_ID"
                            AllowSorting="true" CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Notes Type"></CommandItemSettings>
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Notes Type" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" ToolTip="Add Alternate Key"
                                                Text="Add Notes Type" SkinID="NoBold"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                    UniqueName="EditCommandColumn">
                                    <HeaderStyle Width="7%" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="true" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="NOT_TYPE_CODE" FilterControlAltText="Filter NOT_TYPE_CODE column"
                                    HeaderText="Type" SortExpression="NOT_TYPE_CODE" UniqueName="NOT_TYPE_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbNoteType" runat="server" Style="text-transform: uppercase"
                                            Text='<%# Bind("NOT_TYPE_CODE") %>' Width="60%" MaxLength="10" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvNoteType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvNoteType" runat="server" ControlToValidate="rtbNoteType"
                                            Display="Dynamic" ErrorMessage="Please enter Note Type" ForeColor="Red" ValidationGroup="valNotesTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblNoteType" runat="server" Text='<%# Eval("NOT_TYPE_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="True" Width="20%" />
                                    <ItemStyle VerticalAlign="Top" Wrap="True" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase"
                                            Text='<%# Bind("DESCRIPTION") %>' Width="90%" MaxLength="60" TabIndex="2">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="True" Width="50%" />
                                    <ItemStyle VerticalAlign="Top" Wrap="True" Width="50%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NOT_ACTION_TYPE" FilterControlAltText="Filter NOT_ACTION_TYPE column"
                                    HeaderText="Action" SortExpression="NOT_ACTION_TYPE" UniqueName="NOT_ACTION_TYPE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbNoteActionType" EmptyMessage="Select" runat="server"
                                            SelectedValue='<%# Bind("NOT_ACTION_TYPE") %>' Width="50%" TabIndex="3" Filter="StartsWith"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbNoteActionType_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="None" Value="NONE" />
                                                <telerik:RadComboBoxItem runat="server" Text="Warning" Value="WARN" />
                                                <telerik:RadComboBoxItem runat="server" Text="Pend" Value="PEND" />
                                                <telerik:RadComboBoxItem runat="server" Text="Hold" Value="HOLD" />
                                                <telerik:RadComboBoxItem runat="server" Text="Priority" Value="PRIORITY" />
                                                <telerik:RadComboBoxItem runat="server" Text="Audit" Value="AUDIT" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvNoteActionType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvNoteActionType" runat="server" ControlToValidate="rcbNoteActionType"
                                            Display="Dynamic" ErrorMessage="Please select Action Type" ForeColor="Red" ValidationGroup="valNotesTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblNoteActionType" runat="server" Text='<%# IIf(Eval("NOT_ACTION_TYPE") = "NONE", "None", IIf(Eval("NOT_ACTION_TYPE") = "WARN", "Warning", IIf(Eval("NOT_ACTION_TYPE") = "PEND", "Pend", IIf(Eval("NOT_ACTION_TYPE") = "HOLD", "Hold", IIf(Eval("NOT_ACTION_TYPE") = "PRIORITY", "Priority", IIf(Eval("NOT_ACTION_TYPE") = "AUDIT", "Audit","")))))) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="True" Width="20%" />
                                    <ItemStyle VerticalAlign="Top" Wrap="True" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Type - {0}?"
                                    ConfirmTextFields="NOT_TYPE_CODE" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteCommandColumn">
                                    <HeaderStyle Width="5%" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
                <td>
                    <asp:EntityDataSource ID="edsNoteTypes" runat="server" DefaultContainerName="GeneralEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="NOTES_TYPES" OrderBy="it.NOT_TYPE_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
