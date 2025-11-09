<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ImmuAdminCode.aspx.vb" Inherits="PM_ImmuAdminCode" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmImmuAdminCode" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpImmuAdmin" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblImmuAdmin">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblImmuAdmin" LoadingPanelID="ralpImmuAdmin" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbSelectAdminCode" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";
            var gridCmdName = "";
            var editedProcCode = "";
            var dataCount = "";
            var lblDesc = "";

            function rcbImmu_OnClientItemRequesting(sender, args) {
                sender.trackChanges();
                if (editedProcCode == "")
                    args.get_context()["match"] = sender.get_text();
                else
                    args.get_context()["match"] = editedProcCode;

                args.get_context()["mode"] = gridCmdName;
            }

            function rcbImmu_OnClientSelectedIndexChanging(sender, args) {
                args.get_item().set_text(args.get_item().get_attributes().getAttribute("prc_code"));
            }

            function rcbImmu_OnClientSelectedIndexChanged(sender, args) {
                 lblDesc = document.getElementById(sender.get_id().replace("rcbImmuAdminCode", "lblEditDescription"));

                if (sender.get_text() != "" && sender.get_value() != "") {
                    lblDesc.innerHTML = args.get_item().get_attributes().getAttribute("description");
                }
                else  {
                    sender.set_text("");
                    sender.set_value("");
                    lblDesc.innerHTML = "";
                }
               
            }

            function rcbImmu_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {

                        if (editedProcCode != "") {
                            var item = sender.get_items().getItem(0);
                            if (item != null) {
                                item.select();
                            }
                            editedProcCode = "";
                        }

                        sender.commitChanges();
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                            return false;
                        }
                    }
                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Problem in getting carrier name. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }
            }

            function rgImmuAdminCode_OnCommand(sender, args) {
                gridCmdName = args.get_commandName();
                if (args.get_commandName()=="PerformInsert") {
                    if (dataCount == 0) {
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "Edit") {
                    editedProcCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PRC_CODE");
                }
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgImmuAdminCode")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }

            function rcbImmu_OnClientLoad(sender, args) {
                if (gridCmdName == "Edit")
                    sender.requestItems();
            }

            function rcbImmu_OnClientDropDownClosed(sender, args) {

                if (sender.get_selectedItem() != null) {
                    sender.findItemByValue(sender.get_selectedItem().get_value()).select();
                }
                if (sender.get_text() == "Select") {
                    lblDesc.innerHTML = "";
                }

            }

            function rcbImmu_OnClientDropDownClosing(sender, args) {
                dataCount = sender.get_items().get_count();
                if (sender.get_items().get_count() == 0 && sender.get_text() != "Select") {
                    lblDesc.innerHTML = "";
                    alert("Please select valid Immu Admin Code");
                    args.set_cancel(false);

                }
           
            
            }

            function rgImmuAdminCode_OnGridCreated(sender, args) {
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

                var decidedHt = browserWinHeight * 0.7;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }
                }
            }

            // Resize the grid while resizing the window.
            window.onresize = function () {
                rgImmuAdminCode_OnGridCreated($find("<%= rgImmuAdminCode.ClientID %>"), '');
            }
            
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblImmuAdmin" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgImmuAdminCode" runat="server" DataSourceID="EDSImmuAdminCode" Width="70%"
                        AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticInserts="true"
                        AllowAutomaticDeletes="true" AllowAutomaticUpdates="true" AllowFilteringByColumn="false">
                        <ValidationSettings ValidationGroup="vgImmuAdminCode" />
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <ClientEvents OnCommand="rgImmuAdminCode_OnCommand" OnGridCreated="rgImmuAdminCode_OnGridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_IMM_PRC_ID, PRC_CODE"  
                            AllowMultiColumnSorting="true" ClientDataKeyNames="PRC_CODE" EditMode="InPlace"
                            DataSourceID="EDSImmuAdminCode" CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add Immu Admin Code" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblCmdImmuAdminCode" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkImmuAdmin" runat="server" Text="Add Immu Admin Code"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="EditCmdClmn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PRC_CODE" FilterControlAltText="Filter PRC_CODE column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                    HeaderText="Admin Code" SortExpression="PRC_CODE" UniqueName="PRC_CODE">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbImmuAdminCode" runat="server" EnableLoadOnDemand="true"
                                            OnClientSelectedIndexChanging="rcbImmu_OnClientSelectedIndexChanging" Width="93%"
                                            Height="200px" OnClientDropDownOpening="rcbImmu_OnClientLoad"
                                            OnClientLoad="rcbImmu_OnClientLoad" EnableVirtualScrolling="true"
                                            DropDownWidth="300px" OnClientDropDownClosed="rcbImmu_OnClientDropDownClosed" OnClientDropDownClosing="rcbImmu_OnClientDropDownClosing"
                                            EmptyMessage="Select" OnClientItemsRequesting="rcbImmu_OnClientItemRequesting"
                                            OnClientItemsRequested="rcbImmu_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbImmu_OnClientSelectedIndexChanged"
                                            TabIndex="1" MaxLength="10" >
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 80px;">
                                                            <asp:Label ID="lblCode" runat="server" Text="Code">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 270px;">
                                                            <asp:Label ID="lblDescription" runat="server" Text="Description">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                                 #= Text #
                                                            </td>
                                                            <td align="left" >
                                                                 #= Attributes.description #     
                                                            </td>
                                                        </tr>
                                                     </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetImmuAdmin">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfAdminCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAdminCode" runat="server" ControlToValidate="rcbImmuAdminCode"
                                            Display="Dynamic" ErrorMessage="Please Select Admin Code" ForeColor="red" ValidationGroup="vgImmuAdminCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAdminCode" SkinID="NoBold" runat="server" Text='<%# Eval("PRC_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="23%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="23%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PROCEDURE_CODES_DESCRIPTION" FilterControlAltText="Filter PRC_CODE column"
                                    HeaderText="Description" AutoPostBackOnFilter="true" SortExpression="PROCEDURE_CODES_DESCRIPTION"
                                    UniqueName="PROCEDURE_CODES_DESCRIPTION" AllowSorting="false" AllowFiltering="false">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditDescription" runat="server"  SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" SkinID="NoBold" runat="server"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" width="200px"/>
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DelCmdClmn"
                                    ConfirmTextFormatString="Are you sure you want to delete this Immu Admin Code - {0}?"
                                    ConfirmTextFields="PRC_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="true" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="EDSImmuAdminCode" runat="server" ConnectionString="name=PMAdminEntities"
                        DefaultContainerName="PMAdminEntities" EnableDelete="True" EnableFlattening="False"
                        OrderBy="it.PRC_CODE" EnableInsert="True" EnableUpdate="True" EntitySetName="PM_IMMU_PROCEDURES">
                        <InsertParameters>
                            <asp:Parameter Name="PRC_CODE" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="PRC_CODE" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
