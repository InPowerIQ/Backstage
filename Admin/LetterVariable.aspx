<%@ Page Language="VB" AutoEventWireup="false" CodeFile="LetterVariable.aspx.vb"
    Inherits="Admin_LetterVariable" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmLetterVariable" runat="server">
    <telerik:RadScriptManager ID="rsmLetterVariable" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpLetterVariable" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramLetterVariable" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblLetterVariable">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblLetterVariable" LoadingPanelID="ralpLetterVariable" />
                        <telerik:AjaxUpdatedControl ControlID="tblFind" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgFindLetterContext">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblFind" LoadingPanelID="ralpLetterVariable" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbLetterVariable" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rgLetterVariables_OnGridCreated(sender, args) {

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
                    var otherCtrlHt = 300;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgLetterVariables").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgLetterVariables").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgLetterVariables_OnGridCreated($find("<%= rgLetterVariables.ClientID%>"), ' ');
                }

                function imgbtnFind_OnClientClick() {
                    $find("<%= rwFindLetterContext.ClientID %>").show();
                    $find("<%=rgFindLetterContext.ClientID %>").clearSelectedItems();
                    return false;
                }

                function rgFindLetterContext_OnRowSelected(sender, args) {
                    $find("<%= rwFindLetterContext.ClientID %>").close();
                    document.getElementById("<%= hfLetterid.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("LET_CON_ID");
                    document.getElementById("<%= btnLetterVariable.ClientID %>").click();
                }

                function imgAddRecord_OnClientClick(sender) {
                    if ($find("<%= rgLetterContext.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select the Letter Context");
                        return false;
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table width="100%" id="tblLetterVariable" runat="server" style="table-layout: fixed;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td width="50px" valign="top" align="center">
                                <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    Height="18px" Width="18px" OnClientClick="return imgbtnFind_OnClientClick(this)"
                                    ToolTip="Enter value for Find" />
                            </td>
                            <td>
                                <telerik:RadGrid ID="rgLetterContext" runat="server" DataSourceID="edsLetterContext"
                                    Width="575px" GridLines="None">
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="LET_CON_ID" DataSourceID="edsLetterContext">
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="LET_CON_CODE" HeaderText="Context" UniqueName="LET_CON_CODE">
                                                <HeaderStyle HorizontalAlign="Center" Width="120px" Font-Bold="true" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" Width="120px" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="DESCRIPTION" HeaderText="Description" UniqueName="DESCRIPTION">
                                                <HeaderStyle HorizontalAlign="Center" Width="260px" Font-Bold="true" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Left" Width="260px" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsLetterContext" runat="server" DefaultContainerName="AdmClaimsEntities"
                                    EnableFlattening="False" EntitySetName="LETTER_CONTEXTS">
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="70%">
                        <tr>
                            <td>
                                <asp:Label ID="lblletterVariableRefs" runat="server" Text="Letter Variable Refs"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgLetterVariables" runat="server" AllowAutomaticDeletes="True"
                                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="True"
                                    DataSourceID="edsLetterVariables" GridLines="None" Width="630px">
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgLetterVariables_OnGridCreated" />
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                    </ClientSettings>
                                    <ValidationSettings ValidationGroup="valLetterVariables" />
                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                        DataKeyNames="LET_VAR_ID" DataSourceID="edsLetterVariables" EditMode="InPlace">
                                        <CommandItemSettings AddNewRecordText="Add Letter Variable" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Letter Variable" OnClientClick=" return imgAddRecord_OnClientClick(this);"
                                                            CommandName="InitInsert" />
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Letter Variable" CommandName="InitInsert"
                                                            OnClientClick=" return imgAddRecord_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="70px" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="63px" style="white-space: nowrap">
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
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditLetterVariableRefs"
                                                InsertText="Save">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="DISPLAY_ORDER" FilterControlAltText="Filter DISPLAY_ORDER column"
                                                HeaderText="Display Order" SortExpression="DISPLAY_ORDER" UniqueName="DISPLAY_ORDER"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbDisplayOrder" runat="server" Text='<%# Bind("DISPLAY_ORDER") %>'
                                                        TabIndex="1" Width="85%" MaxLength="4" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0"
                                                        Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvDispOrder" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvDispOrder" runat="server" ErrorMessage="Please enter Display Order"
                                                        ValidationGroup="valLetterVariables" ForeColor="Red" Display="Dynamic" ControlToValidate="rntbDisplayOrder"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDisplayOrder" runat="server" Text='<%# Eval("DISPLAY_ORDER") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="LET_VAR_NAME" FilterControlAltText="Filter LET_VAR_NAME column"
                                                HeaderText="Variables" SortExpression="LET_VAR_NAME" UniqueName="LET_VAR_NAME"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbLetVarName" runat="server" MaxLength="30" Text='<%# Bind("LET_VAR_NAME") %>'
                                                        TabIndex="2" Width="90%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfvLetVarName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvVarName" runat="server" ErrorMessage="Please enter Variables"
                                                        ValidationGroup="valLetterVariables" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbLetVarName"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblLetVarName" runat="server" Text='<%# Eval("LET_VAR_NAME") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Letter Variable - {0} ?"
                                                ConfirmTextFields="LET_VAR_NAME" UniqueName="DeleteLetterVariableRefs">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsLetterVariables" runat="server" DefaultContainerName="AdmClaimsEntities"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="LETTER_VARIABLE_REFS" OrderBy="it.DISPLAY_ORDER">
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="rgLetterContext" DbType="Int32" Name="LET_CON_ID"
                                            PropertyName="SelectedValue" />
                                    </InsertParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfLetterid" runat="server" Value="0" />
                    <asp:Button ID="btnLetterVariable" runat="server" Style="display: none" />
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwFindLetterContext" runat="server" Behaviors="Close, Move"
            Modal="true" Title="Context" VisibleStatusbar="false" AutoSize="true" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblFind" runat="server">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgFindLetterContext" runat="server" DataSourceID="edsFindLetterContext"
                                AllowFilteringByColumn="true" AutoGenerateColumns="false" AllowSorting="true"
                                GridLines="None" Width="600px">
                                <ClientSettings>
                                    <Selecting AllowRowSelect="True" />
                                    <ClientEvents OnRowSelected="rgFindLetterContext_OnRowSelected" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="LET_CON_ID" DataKeyNames="LET_CON_ID"
                                    DataSourceID="edsFindLetterContext" AllowMultiColumnSorting="true">
                                    <Columns>
                                        <telerik:GridClientSelectColumn Text="Sel?">
                                            <HeaderStyle Width="10%" HorizontalAlign="Center" VerticalAlign="Top" />
                                            <ItemStyle Width="10%" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridBoundColumn DataField="LET_CON_CODE" FilterControlAltText="Filter LET_CON_CODE column"
                                            AutoPostBackOnFilter="true" HeaderText="Let Con Code" SortExpression="LET_CON_CODE"
                                            UniqueName="LET_CON_CODE" FilterControlWidth="70%">
                                            <HeaderStyle HorizontalAlign="Center" Width="30%" Font-Bold="true" VerticalAlign="Top" />
                                            <ItemStyle HorizontalAlign="Left" Width="30%" VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                            AutoPostBackOnFilter="true" HeaderText="Description" SortExpression="DESCRIPTION"
                                            FilterControlWidth="70%" UniqueName="DESCRIPTION">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60%" Font-Bold="true" />
                                            <ItemStyle HorizontalAlign="Left" Width="60%" VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:EntityDataSource ID="edsFindLetterContext" runat="server" DefaultContainerName="AdmClaimsEntities"
                                EnableFlattening="False" EntitySetName="LETTER_CONTEXTS">
                            </asp:EntityDataSource>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
