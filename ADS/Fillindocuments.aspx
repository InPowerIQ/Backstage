<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Fillindocuments.aspx.vb"
    Inherits="ADS_Fill_in_documents" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="FrmFillindocument" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmFillindocument" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpFillinDocs" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramFillinDocs" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblFillinDocs">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblFillinDocs" LoadingPanelID="ralpFillinDocs" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbAdministerImmunization" runat="server">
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

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function Combo_DropDownClosing(sender, args) {
                    var inputElement = sender.get_inputDomElement();
                    if (inputElement.setSelectionRange)
                        inputElement.setSelectionRange(0, 0);
                    else {
                        var textRange = inputElement.createTextRange();
                        textRange.moveEnd('sentence', -100000);
                        textRange.moveStart("character", 0);
                        textRange.moveEnd("character", 0);
                        textRange.select();
                    }
                }


                function rgFill_OnGridCreated(sender, args) {
                    var FillscrollArea = $find("<%= rgFillindocs.ClientID %>").GridDataDiv;
                    if (FillscrollArea != null) {
                        var dataHeight = $find("<%= rgFillindocs.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (360 > dataHeight) {
                            FillscrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            FillscrollArea.style.height = (360 * 1.2) + "px";
                        }
                    }
                    if ($find("rgFillindocs").get_masterTableView().get_selectedItems().length > 0) {
                        FillscrollArea.scrollTop = $find("rgFillindocs").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgFill_OnGridCreated($find("<%= rgFillindocs.ClientID %>"), '');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function rcbFillindocs_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblFillinDocs" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgFillindocs" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        DataSourceID="edsFillinDocs" Width="95%" AllowAutomaticUpdates="True" GroupPanelPosition="Top"
                        AllowFilteringByColumn="false" AllowSorting="true">
                        <ValidationSettings ValidationGroup="VgFillin" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgFill_OnGridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                            Width="100%" DataKeyNames="FILL_IN_DOC_ID" DataSourceID="edsFillinDocs" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Fill-In Docs" />
                            <CommandItemTemplate>
                                <table id="tbldocs" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Fill-In Docs" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddfillindocs" runat="server" Text="Add Fill-In Docs" CommandName="InitInsert"
                                                SkinID="NoBold" ToolTip="Add Fill-In Docs"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="92%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                Visible="true">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                    CancelText="Cancel" UniqueName="EditCommandColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn HeaderText="Doc Type" DataField="FILL_IN_DOC_TYPE" UniqueName="FILL_IN_DOC_TYPE"
                                    FilterControlWidth="80%" SortExpression="FILL_IN_DOC_TYPE" AutoPostBackOnFilter="true"
                                    FilterControlAltText="Filter FILL_IN_DOC_TYPE column" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblDocType" runat="server" Text='<%# Bind("FILL_IN_DOC_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbFillindocs" runat="server" Width="90%" DataValueField="FILL_IN_DOC_ID"
                                            DataTextField="FILL_IN_DOC_TYPE" MarkFirstMatch="true" TabIndex="1" EnableLoadOnDemand="true"
                                            SelectedValue='<%# Bind("FILL_IN_DOC_TYPE") %>' EmptyMessage="Select" Filter="StartsWith"
                                            AppendDataBoundItems="true" OnClientDropDownClosing="Combo_DropDownClosing" OnClientKeyPressing="rcbFillindocs_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="MED_HIST" Value="MED_HIST" />
                                                <telerik:RadComboBoxItem Text="COMPLIANCE" Value="COMPLIANCE" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblManDoc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvDoc" runat="server" ControlToValidate="rcbFillindocs"
                                            Display="Dynamic" ErrorMessage="Please select Doc Type" ForeColor="Red" ValidationGroup="VgFillin"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="20%"
                                        Wrap="True" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Description" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="70%" SortExpression="DESCRIPTION" AutoPostBackOnFilter="true"
                                    FilterControlAltText="Filter DESCRIPTION column" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDocType" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" Width="80%" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManDocType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:Label ID="lblErrorTyp" runat="server" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvDocType" runat="server" ControlToValidate="rtbDocType"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="VgFillin"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="40%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="40%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Screen Name" DataField="SCREEN_NAME" UniqueName="SCREEN_NAME"
                                    FilterControlWidth="70%" SortExpression="SCREEN_NAME" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlAltText="Filter SCREEN_NAME column">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbScreenName" runat="server" Text='<%# Bind("SCREEN_NAME") %>'
                                            TabIndex="3" Width="80%" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManScreenName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:Label ID="lblErrorMsg" runat="server" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvSports" runat="server" ControlToValidate="rtbScreenName"
                                            Display="Dynamic" ErrorMessage="Please enter Screen Name" ForeColor="Red" ValidationGroup="VgFillin"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSports" runat="server" Text='<%# Bind("SCREEN_NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="40%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="40%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                    ConfirmTextFormatString="Are you sure you want to delete this Description - {0}?"
                                    UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFields="DESCRIPTION">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="7%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="7%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
                <td align="left">
                    <asp:EntityDataSource ID="edsFillinDocs" runat="server" DefaultContainerName="ADSTrainingCatDocOrderEntities"
                        EnableDelete="True" EnableFlattening="False" OrderBy="it.FILL_IN_DOC_TYPE" EnableInsert="True"
                        EnableUpdate="True" EntitySetName="FILL_IN_DOCS">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
