<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PlanFundingTypes.aspx.vb"
    Inherits="Admin_PlanFundingTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPlFunTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPlanFundingTypes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPlFunTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampPlFunTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgPlanFundingTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgPlanFundingTypes" LoadingPanelID="ralpPlFunTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPlFunTypes" runat="server">
            <script language="javascript" type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                function rgPlanFundingTypes_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }

                    var otherCtrlHt = 155;
                    var DecidedHt = browserWinHeight - otherCtrlHt;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (DecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = DecidedHt + "px";
                    }

                    if ($find("<%= rgPlanFundingTypes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgPlanFundingTypes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgPlanFundingTypes_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgPlFunTy")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }
               
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPlFunTypes" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPlanFundingTypes" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" DataSourceID="edsPlanFundingTypes"
                        GridLines="None" AllowFilteringByColumn="false" AllowSorting="True" Width="950PX">
                        <ValidationSettings ValidationGroup="vgPlFunTy" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgPlanFundingTypes_OnGridCreated" OnCommand="rgPlanFundingTypes_OnCommand" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PLN_FND_ID"
                            DataSourceID="edsPlanFundingTypes" EditMode="InPlace" AllowMultiColumnSorting="True">
                            <NoRecordsTemplate>
                                <div style="text-align: center">
                                    No records to display
                                </div>
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Plan Funding Type" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Plan Funding Type"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PlanFundingTypesEdit"
                                    InsertText="Save">
                                    <HeaderStyle Wrap="false" Width="50px" />
                                    <ItemStyle Width="50px" Wrap="false" VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PLN_FND_TYP_CODE" FilterControlAltText="Filter PLN_FND_TYP_CODE column"
                                    HeaderText="Code" SortExpression="PLN_FND_TYP_CODE" UniqueName="PLN_FND_TYP_CODE"
                                    FilterControlWidth="72%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPlFunCode" runat="server" Width="85%" Text='<%# Bind("PLN_FND_TYP_CODE") %>'
                                            MaxLength="10" Style="text-transform: uppercase" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvPlFunTyCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPlFunTyCode" runat="server" ControlToValidate="rtbPlFunCode"
                                            ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgPlFunTy"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPlFunCode" runat="server" Text='<%# Eval("PLN_FND_TYP_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                        Width="100px" />
                                    <ItemStyle Wrap="false" VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="85%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPlFunDescription" runat="server" Width="94%" Text='<%# Bind("DESCRIPTION") %>'
                                            MaxLength="60" Style="text-transform: uppercase" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvPlFunTyDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPlFunTyDescription" runat="server" ErrorMessage="Please enter Description"
                                            ForeColor="Red" ControlToValidate="rtbPlFunDescription" ValidationGroup="vgPlFunTy"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPlFunDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                        Width="220px" />
                                    <ItemStyle Wrap="false" VerticalAlign="Top" HorizontalAlign="Left" Width="220px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                                    HeaderText="Created By" SortExpression="CREATED_BY" UniqueName="CREATED_BY" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblPlFunCreated_By" runat="server" Text='<%# Eval("CREATED_BY") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                        Width="150px" />
                                    <ItemStyle Wrap="false" VerticalAlign="Top" HorizontalAlign="Left" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CREATION_DATE" FilterControlAltText="Filter CREATION_DATE column"
                                    HeaderText="Creation Date" SortExpression="CREATION_DATE" UniqueName="CREATION_DATE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblPlFunCreationDate" runat="server" Text='<%# Eval("CREATION_DATE", "{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                        Width="90px" />
                                    <ItemStyle Wrap="false" VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LAST_UPDATED_BY" FilterControlAltText="Filter LAST_UPDATED_BY column"
                                    HeaderText="Last Updated By" SortExpression="LAST_UPDATED_BY" UniqueName="LAST_UPDATED_BY"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblPlFunLastUpdateBy" runat="server" Text='<%# Eval("LAST_UPDATED_BY") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                        Width="150px" />
                                    <ItemStyle Wrap="false" VerticalAlign="Top" HorizontalAlign="Left" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LAST_UPDATE_DATE" FilterControlAltText="Filter LAST_UPDATE_DATE column"
                                    HeaderText="Last Update Date " SortExpression="LAST_UPDATE_DATE" UniqueName="LAST_UPDATE_DATE"
                                    FilterControlWidth="75%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblPlFunLASTUPDATEDATE" runat="server" Text='<%# Eval("LAST_UPDATE_DATE", "{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                        Width="110px" />
                                    <ItemStyle Wrap="false" VerticalAlign="Top" HorizontalAlign="Center" Width="110px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="PlanDeleteColumn" ConfirmTextFormatString="Are you sure you want to delete this Plan Funding Type - {0}?"
                                    ConfirmTextFields="PLN_FND_TYP_CODE">
                                    <HeaderStyle Width="30px" Wrap="True" HorizontalAlign="Center" />
                                    <ItemStyle Width="30px" Wrap="True" VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:EntityDataSource ID="edsPlanFundingTypes" runat="server" DefaultContainerName="AdmGeneralEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PLAN_FUNDING_TYPES" OnInserting="edsPlanFundingTypes_CUDFunction"
                        OnUpdating="edsPlanFundingTypes_CUDFunction" OrderBy="it.PLN_FND_TYP_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
