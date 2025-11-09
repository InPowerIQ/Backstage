<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UWProcedureCodes.aspx.vb"
    Inherits="Admin_UWProcdureCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="fmUWProcdureCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmUWProcdureCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUWProcdureCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramUWProcdureCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tbluwProcCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tbluwProcCodes" LoadingPanelID="ralpUWProcdureCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbUWProcdureCodes" runat="server">
            <script type="text/javascript" language="javascript">                
                function rcbUwProcCodes_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();

                }
                function rcbUwProcCodes_OnClientSelectedIndexChanging(sender, args) {
                    args.get_item().set_text(args.get_item().get_attributes().getAttribute("prc_code"));
                }

                function rgProcdureCodes_OnGridCreated(sender, args) {

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;

                    if (350 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (380 * 0.67) + "px";
                    }

                }

                function rcbUwProcCodes_OnClientSelectedIndexChanged(sender, args) {
                    var rcbUwProcCodes = $find(sender.get_id());
                    var senderID = sender.get_element().id;
                    rcbUwProcCodes.trackChanges();
                    var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                    comboItem.set_text(sender.get_selectedItem().get_attributes().getAttribute("prc_code"));
                    comboItem.set_value(sender.get_selectedItem().get_value());
                    comboItem.get_attributes().setAttribute("description", sender.get_selectedItem().get_attributes().getAttribute("description"));
                    comboItem.get_attributes().setAttribute("prc_code", sender.get_selectedItem().get_attributes().getAttribute("prc_code"));
                    document.getElementById("<%= hfPrcId.ClientID %>").value = sender.get_selectedItem().get_value();
                    document.getElementById(senderID.replace("rcbUwProcCodes", "lblInsUwDesc")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("description");
                }
                function rcbUwProcCodes_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tbluwProcCodes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgProcdureCodes" runat="server" DataSourceID="edsProcdureCodes"
                        AllowFilteringByColumn="false" AllowAutomaticDeletes="true" AllowAutomaticInserts="true"
                        AllowAutomaticUpdates="true" Width="70%">
                        <ValidationSettings ValidationGroup="vgProcCode" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgProcdureCodes_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="UW_PRC_CD_ID" DataSourceID="edsProcdureCodes"
                            CommandItemDisplay="Top" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Procedure Code" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Procedure Code"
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
                                <telerik:GridEditCommandColumn InsertText="Save" ButtonType="ImageButton" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PROCEDURE_CODES.PRC_CODE" FilterControlAltText="Filter PROCEDURE_CODES.PRC_CODE column"
                                    HeaderText="Code" SortExpression="PROCEDURE_CODES.PRC_CODE" UniqueName="PROCEDURE_CODES.PRC_CODE"
                                    FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbUwProcCodes" runat="server" OnClientSelectedIndexChanging="rcbUwProcCodes_OnClientSelectedIndexChanging"
                                            MarkFirstMatch="true" TabIndex="1" OnClientSelectedIndexChanged="rcbUwProcCodes_OnClientSelectedIndexChanged" DropDownWidth="480px"
                                            EnableLoadOnDemand="true" OnClientItemsRequesting="rcbUwProcCodes_OnClientItemsRequesting"
                                            HighlightTemplatedItems="true" AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true"
                                             Filter="StartsWith" OnClientKeyPressing="rcbUwProcCodes_OnClientKeyPressing">
                                            <WebServiceSettings Method="GetProcCodes" Path="UWProcedureCodes.aspx">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table width="450px">
                                                    <tr>
                                                        <td align="center" style="width: 100px">
                                                            <asp:Label ID="lblHdrProcCode" runat="server" Text="Code"></asp:Label>
                                                        </td>
                                                        <td align="center" style="width: 350px">
                                                            <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                            <table width="450px">
                                                        <tr>
                                                            <td align="left" style="width: 100px">
                                                               #= Text #
                                                            </td> 
                                                            <td align="left" style="width: 350px">
                                                                #= Attributes.description #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblProcCodeReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvProcCode" runat="server" ControlToValidate="rcbUwProcCodes"
                                            ErrorMessage="Please enter Procedure Code" Display="Dynamic" ValidationGroup="vgProcCode"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUWProcCode" runat="server" Text='<%# Eval("PROCEDURE_CODES.PRC_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="34%"
                                        Wrap="False" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="34%" Wrap="False" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PROCEDURE_CODES.DESCRIPTION" FilterControlAltText="Filter PROCEDURE_CODES.DESCRIPTION column"
                                    HeaderText="Description" SortExpression="PROCEDURE_CODES.DESCRIPTION" UniqueName="PROCEDURE_CODES.DESCRIPTION"
                                    FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblInsUwDesc" runat="server" Text='<%# Eval("PROCEDURE_CODES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblInsUwDesc" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUwDescription" runat="server" Text='<%# Eval("PROCEDURE_CODES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%"
                                        Wrap="False" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" Wrap="False" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteCommandColumn" ConfirmTextFormatString="Are you sure want to delete the Procedure Code - {0}?"
                                    ConfirmTextFields="PROCEDURE_CODES.PRC_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="False" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsProcdureCodes" runat="server" ConnectionString="name=AdminUnderWritingEntities"
                        DefaultContainerName="AdminUnderWritingEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="UW_PRC_CODES" Include="PROCEDURE_CODES"
                        OnInserting="edsProcdureCodes_CUDFunction" OnUpdating="edsProcdureCodes_CUDFunction">
                        <InsertParameters>
                            <asp:Parameter Name="PRC_ID" DbType="Int32" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="PRC_ID" DbType="Int32" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfPrcId" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
