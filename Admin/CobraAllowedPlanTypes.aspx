<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraAllowedPlanTypes.aspx.vb"
    Inherits="Admin_CobraAllowedPlanTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCbrPlnTyp" runat="server">
        <telerik:RadScriptManager ID="rsmCbrPlnTyp" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCbrPlnTyp" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampCbrPlnTyp" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tb1CbrPlnTyp">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tb1CbrPlnTyp" LoadingPanelID="ralpCbrPlnTyp" />
                        <telerik:AjaxUpdatedControl ControlID="lblCobraErrMsg" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rcbPlanType">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rcbPlanType" LoadingPanelID="ralpCbrPlnTyp" />
                        <telerik:AjaxUpdatedControl ControlID="lblCobraErrMsg" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCobraPlnTyp" runat="server">
            <script language="javascript" type="text/javascript">
            function rcbPlanType_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("valCobraPlanType")) {
                        var l_childControl = args.get_tableView().get_insertItem().cells[0].firstChild;
                        if (l_childControl != undefined) {
                            var lblErrMsgID = l_childControl.id.replace("PerformInsertButton", "lblCobraErrMsg");
                            document.getElementById(lblErrMsgID).innerHTML = "";
                        }
                    }
                }
                else if (args.get_commandName() == "Update") {
                    if (!Page_ClientValidate("valCobraPlanType")) {
                        var l_childControl = args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild;
                        if (l_childControl != undefined) {
                            var lblErrMsgID = l_childControl.id.replace("UpdateButton", "lblCobraErrMsg");
                            document.getElementById(lblErrMsgID).innerHTML = "";
                        }
                    }
                }
            }

            // function rcbCobraPlanTypes_OnCommand(sender, args) {
            //    if (args.get_commandName() == "PerformInsert") {
            //        if (!Page_ClientValidate("valCobraPlanType")) {
            //            var l_childControl = args.get_tableView().get_insertItem().cells[0].firstChild;
            //            if (l_childControl != undefined) {
            //                var lblErrMsgID = l_childControl.id.replace("PerformInsertButton", "lblCobraErrMsg");
            //                document.getElementById(lblErrMsgID).innerHTML = "";
            //            }
            //        }
            //    }
            //    else if (args.get_commandName() == "Update") {
            //        if (!Page_ClientValidate("valCobraPlanType")) {
            //            var l_childControl = args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild;
            //            if (l_childControl != undefined) {
            //                var lblErrMsgID = l_childControl.id.replace("UpdateButton", "lblCobraErrMsg");
            //                document.getElementById(lblErrMsgID).innerHTML = "";
            //            }
            //        }
            //    }
            //}

             function rcbPlanType_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tb1CbrPlnTyp" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgCbrPlnTyp" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="True" AllowFilteringByColumn="False" AllowSorting="True"
                            CellSpacing="0" DataSourceID="edsCobraAllowedPlanTypes" GridLines="None">
                            <ValidationSettings ValidationGroup="valCobraPlanType" />
                            <ClientSettings>
                                <Scrolling AllowScroll="True" UseStaticHeaders=" True" />
                                <ClientEvents OnCommand="rcbPlanType_OnCommand" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" DataSourceID="edsCobraAllowedPlanTypes"
                                DataKeyNames="CBR_PLN_ID" CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="True">
                                <CommandItemSettings AddNewRecordText="Add New COBRA Allowed Plan Types" />
                                <RowIndicatorColumn Visible="False">
                                </RowIndicatorColumn>
                                <ExpandCollapseColumn Created="True">
                                </ExpandCollapseColumn>
                                <CommandItemTemplate>
                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Enroll and Term Event" CommandName="InitInsert" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Cobra Allowed Plan Type"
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
                                    <telerik:GridEditCommandColumn UniqueName="EditCommandColumn" ButtonType="ImageButton">
                                        <HeaderStyle Width="50px" VerticalAlign="Top" />
                                        <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="PLAN_TYPES.PLN_TYP_CODE" FilterControlAltText="Filter PLAN_TYPES.PLN_TYP_CODE column"
                                        FilterControlWidth="40%" HeaderText="Plan Type" SortExpression="PLAN_TYPES.PLN_TYP_CODE"
                                        ItemStyle-Wrap="false" UniqueName="PLAN_TYPES.PLN_TYP_CODE" AllowFiltering="true"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbPlanType" runat="server" DataSourceID="edsPlanTypes"
                                                DataTextField="PLN_TYP_CODE" DataValueField="PLN_TYP_ID" HighlightTemplatedItems="true"
                                                SelectedValue='<%# Bind("PLN_TYP_ID") %>' AutoPostBack="true" OnSelectedIndexChanged="rcbPlanType_SelectedIndexChanged"
                                                EmptyMessage="Select" Width="152px" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                Filter="StartsWith" OnClientKeyPressing="rcbPlanType_OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 150px;">
                                                                <asp:Label ID="lblCbrPlnCode" runat="server" Text='<%# Eval("PLN_TYP_CODE")  %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblCobraErrMsg" runat="server" Text="" ForeColor="Red" ></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvCbrPlnTyp" runat="server" ControlToValidate="rcbPlanType"
                                                ErrorMessage="Please select Plan Type" ForeColor="Red" ValidationGroup="valCobraPlanType"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPlnTypCode" runat="server" Text='<%# Eval("PLAN_TYPES.PLN_TYP_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false"  Width="250px" />
                                        <ItemStyle Wrap="false" VerticalAlign="Top" Height="10px"  Width="250px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PLAN_TYPES1.PLN_TYP_CODE" FilterControlAltText="Filter PLAN_TYPES1.PLN_TYP_CODE column"
                                        FilterControlWidth="40%" HeaderText="Cobra Plan Type" SortExpression="PLAN_TYPES1.PLN_TYP_CODE"
                                        ItemStyle-Wrap="false" UniqueName="PLAN_TYPES1.PLN_TYP_CODE" AllowFiltering="true"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbCobraPlanTypes" runat="server" DataSourceID="edsPlanTypes"
                                                DataTextField="PLN_TYP_CODE" DataValueField="PLN_TYP_ID" HighlightTemplatedItems="true"
                                                SelectedValue='<%# Bind("CBR_PLN_TYP_ID") %>' AutoPostBack="true"
                                                EmptyMessage="Select" Width="152px" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                Filter="StartsWith" OnClientKeyPressing="rcbPlanType_OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblAllowedCode" runat="server" Text="Cobra Code"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 150px;">
                                                                <asp:Label ID="lblAllowedCbrPlnCode" runat="server" Text='<%# Eval("PLN_TYP_CODE")  %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblCobraPlanTyprsErrMsg" runat="server" Text="" ForeColor="Red" ></asp:Label>
                                           <%-- <asp:RequiredFieldValidator ID="rfvCobraPlanType" runat="server" ControlToValidate="rcbCobraPlanTypes"
                                                ErrorMessage="Please select Plan Type" ForeColor="Red" ValidationGroup="valCobraPlanType"></asp:RequiredFieldValidator>--%>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCobraPlnTypCodes" runat="server" Text='<%# Eval("PLAN_TYPES1.PLN_TYP_CODE") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="250px" />
                                        <ItemStyle Wrap="false" VerticalAlign="Top" Height="10px" Width="250px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PLAN_TYPES.DESCRIPTION" FilterControlAltText="Filter PLAN_TYPES.DESCRIPTION column"
                                        FilterControlWidth="80%" HeaderText="Description" SortExpression="PLAN_TYPES.DESCRIPTION"
                                        AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                        UniqueName="PLAN_TYPES.DESCRIPTION">
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblCbPlnDesc" runat="server" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblCbPlnDesc" runat="server" SkinID="NoBold" Text='<%# Eval("PLAN_TYPES.DESCRIPTION")  %>'></asp:Label>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCbrPlnDesc" runat="server" Text='<%# Eval("PLAN_TYPES.DESCRIPTION")  %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn FilterControlAltText="Filter column column" UniqueName="DeleteCommandColumn"
                                        ButtonType="ImageButton" CommandName="Delete">
                                        <HeaderStyle Width="40px" />
                                        <ItemStyle Width="40px" HorizontalAlign="Center" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                                <EditFormSettings>
                                    <EditColumn UniqueName="EditCommandColumn" FilterControlAltText="Filter EditCommandColumn column">
                                    </EditColumn>
                                </EditFormSettings>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsPlanTypes" runat="server" DefaultContainerName="GeneralEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="PLAN_TYPES" OrderBy="it.PLN_TYP_CODE">
                        </asp:EntityDataSource>
                        <asp:EntityDataSource ID="edsCobraAllowedPlanTypes" runat="server" DefaultContainerName="GeneralEntities"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True" OrderBy="it.PLAN_TYPES1.PLN_TYP_CODE"
                            EntitySetName="COBRA_ALLOWED_PLAN_TYPES" Include="PLAN_TYPES,PLAN_TYPES1">
                            <UpdateParameters>
                                 <asp:Parameter Name="CBR_PLN_TYP_ID" DbType="Int32" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                    </td>
                </tr>
                <tr align="center">
                    <td>
                        <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red" Text="">
                        </asp:Label>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
