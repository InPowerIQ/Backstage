<%@ Page Language="VB" AutoEventWireup="false" CodeFile="OrgUserPseudoName.aspx.vb"
    Inherits="PM_OrgUserPseudoName" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmOrgUserPsuedoName" runat="server">
    <telerik:RadScriptManager ID="rsmPsuedoUserName" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="ralpPsuedoName" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPsuedoName" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPsuedoName">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPsuedoName" LoadingPanelID="ralpPsuedoName" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbMiscCharges" runat="server">
            <script type="text/javascript" language="javascript">
                var browserWinHeight;

                function pageLoad(sender, args) {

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
                    rgPsuedo_OnGridCreated();

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgPsuedo_OnGridCreated(sender, args) {

                    var scrollArea = $find("<%= rgPsuedoName.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.7;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPsuedoName.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgPsuedoName.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgPsuedoName.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgPsuedoName.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgPsuedoName.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        if ($find("<%= rgPsuedoName.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgPsuedoName.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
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
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rcbUserName_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find(sender.get_id().replace("rcbUserName", "rtbPseudoName")).set_value("");
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblPsuedoName" runat="server" width="60%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPsuedoName" runat="server" DataSourceID="edsPsuedoName" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic" AllowAutomaticDeletes="True" AllowMultiColumnSorting="true"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                        AllowSorting="True">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgPsuedo_OnGridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="ORG_USR_PSEUDO_NAME_ID"
                            DataSourceID="edsPsuedoName" EditMode="InPlace" AllowMultiColumnSorting="true"
                            CommandItemDisplay="Top" AllowSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Pseudo Name" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkPseudoName" runat="server" Text="Add Pseudo Name" CommandName="InitInsert"
                                                SkinID="NoBold"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="PseudoNameEditCmdClmn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ORGANIZATION_USERS.USERNAME" DataType="System.String"
                                    FilterControlAltText="Filter ORGANIZATION_USERS.USERNAME column" HeaderText="User Name"
                                    SortExpression="ORGANIZATION_USERS.USERNAME" FilterControlWidth="80%" AllowSorting="true"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" UniqueName="ORGANIZATION_USERS.USERNAME">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbUserName" runat="server" Width="80%" DataSourceID="sdsOrganizationUsers"
                                            ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%# Bind("ORG_USR_ID") %>'
                                            EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                            OnClientDropDownClosed="rcbUserName_OnClientDropDownClosed" Filter="StartsWith"
                                            DataTextField="USERNAME" DataValueField="ORG_USR_ID" EmptyMessage="Select" DropDownWidth="350px"
                                            HighlightTemplatedItems="true" Style="text-transform: uppercase" TabIndex="1">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px">
                                                            <asp:Label ID="lblUserName" runat="server" Text="User Name"></asp:Label>
                                                        </td>
                                                        <td style="width: 150px">
                                                            <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 100px">
                                                            <asp:Label ID="lblUserName" runat="server" SkinID="NoBold" Text='<%# Eval("USERNAME") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 150px">
                                                            <asp:Label ID="lblNames" runat="server" SkinID="NoBold" Text='<%# Eval("name") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblGLStar" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvUserName" runat="server" ControlToValidate="rcbUserName"
                                            Display="Dynamic" InitialValue="" ErrorMessage="Please select User Name" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblUserNameE" runat="server" Text='<%# Eval("ORGANIZATION_USERS.USERNAME") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUserNameIT" runat="server" SkinID="NoBold" Text='<%# Eval("ORGANIZATION_USERS.USERNAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PSEUDO_NAME" FilterControlAltText="Filter PSEUDO_NAME column"
                                    HeaderText="Pseudo Name" SortExpression="PSEUDO_NAME" FilterControlWidth="80%"
                                    AllowSorting="true" AllowFiltering="true" AutoPostBackOnFilter="true" UniqueName="PSEUDO_NAME">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPseudoName" runat="server" Width="80%" MaxLength="60"
                                            AllowSorting="true" Text='<%# Bind("PSEUDO_NAME") %>' TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblPseudoName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvPseudoName" runat="server" ControlToValidate="rtbPseudoName"
                                            Display="Dynamic" ErrorMessage="Please enter Pseudo Name" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPseudoNameIt" runat="server" SkinID="NoBold" Text='<%# Eval("PSEUDO_NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="180px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="PseudoNameDelCmdClmn"
                                    ConfirmTextFormatString="Are you sure you want to delete this Pseudo Name for- {0}?"
                                    ConfirmTextFields="ORGANIZATION_USERS.USERNAME" FilterControlAltText="Filter DelCmdClmn column">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPsuedoName" runat="server" DefaultContainerName="PMAdminEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        OrderBy="it.ORGANIZATION_USERS.USERNAME" EntitySetName="ORG_USER_PSEUDO_NAMES"
                        Include="ORGANIZATION_USERS">
                    </asp:EntityDataSource>
                    <asp:SqlDataSource ID="sdsOrganizationUsers" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	                                        TRIM (ou.last_name) ||DECODE(ou.first_name, null, '', ', ') || TRIM(ou.first_name) || DECODE(ou.middle_initial, NULL , NULL, ' ' || TRIM(ou.middle_initial))           name 
                                             , ou.username
                                             ,ou.org_usr_id
                                        FROM	
	                                        organization_users	ou
                                        WHERE	
	                                        NOT EXISTS( SELECT 1 FROM org_user_pseudo_names  oupn  WHERE oupn.org_usr_id = ou.org_usr_id )
                                        ORDER BY
                                              ou.username "></asp:SqlDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
