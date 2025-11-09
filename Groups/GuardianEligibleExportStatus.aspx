<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GuardianEligibleExportStatus.aspx.vb"
    Inherits="Groups_GuardianEligibleExportStatus" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmGuardEligExpStatus" runat="server">
    <div>
        <telerik:RadScriptManager ID="rmsGuardEligExpStatus" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGuardEligExpStatus" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramGuardEligExpStatus" runat="server">
            <ClientEvents />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblGuardEligExpStatus">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGuardEligExpStatus" LoadingPanelID="ralpGuardEligExpStatus" />
                        <telerik:AjaxUpdatedControl ControlID="hfFile" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>            
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbExportStatus" runat="server">
            <script type="text/javascript" language="javascript">
                var alertFlag = "YES";
                var reportFile = "";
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

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                function rgGuardEligExpStatus_OnGridCreated(sender, args) {
                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    }
                    else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    }
                    else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = decidedHt * 0.17;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgGuardEligExpStatus.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgGuardEligExpStatus.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgGuardEligExpStatus.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgGuardEligExpStatus.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function cvGroupNum_ClientValidationFunction(sender, args) {
                    var rcbGroupNum = $find(sender.id.replace("cvGroupNum", "rcbGroupNum"));
                    if (rcbGroupNum.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbGroupNum_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var lblGrpName = document.getElementById(sender.get_id().replace("rcbGroupNum", "lblGrpName"));
                        var setGrpName = sender.get_selectedItem().get_attributes().getAttribute("name");
                        lblGrpName.innerHTML = setGrpName;
                    }
                    Page_ClientValidate('vgExportStatus');
                }

                function rcbGroupNum_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbGroupNum", "lblGrpName")).innerHTML = "";
                    }
                }

                function rcbGroupNum_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroupNum_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroupNum_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                sender.get_items().clear()
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rbGenerate_OnClientClicking(sender, args) {                    
                    $find("<%= ralpGuardEligExpStatus.ClientID%>").show("<%=tblGuardEligExpStatus.ClientID%>")
                    var rgGuardEligExpStatus = $find("<%= rgGuardEligExpStatus.ClientID %>");
                    rgGuardEligExpStatus.get_masterTableView().clearSelectedItems();
                    rgGuardEligExpStatus.get_masterTableView().selectItem(sender.get_element().getAttribute("RowIndex"));
                    var grpid = rgGuardEligExpStatus.get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id");
                    var status = rgGuardEligExpStatus.get_masterTableView().get_selectedItems()[0].getDataKeyValue("EXPORT_STATUS");
                    document.getElementById("<%= hfAttach.ClientID %>").value = grpid;
                    PageMethods.ViewAttach(grpid,status , ViewAttachSuccess, ViewAttachFailure);
                }

                function ViewAttachSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] != "") {
                            document.getElementById("<%= hfFile.ClientID%>").value = result.split("|")[1];
                            document.getElementById("<%= hfReport.ClientID%>").value = "Y";
                            $find("<%= rgGuardEligExpStatus.ClientID%>").get_masterTableView().rebind();
                        }
                        else {
                            alert(" NO FILE GENERATED");                            
                        }
                    }
                    else {
                        alert(result.split("|")[1]);                        
                    }
                    $find("<%= ralpGuardEligExpStatus.ClientID%>").hide("<%=tblGuardEligExpStatus.ClientID%>");
                }

                function ViewAttachFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpGuardEligExpStatus.ClientID%>").hide("<%=tblGuardEligExpStatus.ClientID%>")
                }

                function RedirectToReport() {
                    document.getElementById("<%= hfReport.ClientID%>").value = "N";
                    setTimeout(function () {
                        document.getElementById("<%= btnViewAttach.ClientID %>").click();
                    }, 1000);
                }

                function rbValidate_OnClientClicking(sender, args) {
                    $find("<%= ralpGuardEligExpStatus.ClientID%>").show("<%=tblGuardEligExpStatus.ClientID%>")
                    var rgGuardEligExpStatus = $find("<%= rgGuardEligExpStatus.ClientID %>");
                    rgGuardEligExpStatus.get_masterTableView().clearSelectedItems();
                    rgGuardEligExpStatus.get_masterTableView().selectItem(sender.get_element().getAttribute("RowIndex"));
                    PageMethods.GuardianValidation(rgGuardEligExpStatus.get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_id"), ValidateSuccess, ValidateFailure);
                }

                function ValidateSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] != "") {
                            document.getElementById("<%= hfFile.ClientID%>").value = result.split("|")[1];
                            document.getElementById("<%= btnViewAttach.ClientID %>").click();
                        }
                        else {
                            alert("NO VALIDATION ERRORS");
                        }
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpGuardEligExpStatus.ClientID%>").hide("<%=tblGuardEligExpStatus.ClientID%>")
                }

                function ValidateFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpGuardEligExpStatus.ClientID%>").hide("<%=tblGuardEligExpStatus.ClientID%>")
                }

                function onKeyPress(sender, args) {
                    var char = args.get_keyCharacter();
                    if (char == "0" || char == "1" || char == "2" || char == "3" || char == "4" || char == "5" || char == "6" || char == "7" || char == "8" || char == "9") {
                        // Acceptable Input
                    }
                    else {
                        args.set_cancel(true);
                    }
                }


            </script>
        </telerik:RadScriptBlock>
        <table id="tblGuardEligExpStatus" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>           
                    <telerik:RadGrid ID="rgGuardEligExpStatus" runat="server" CellSpacing="0" GridLines="None"
                        DataSourceID="sdsGuarExpStatus" AllowSorting="true" AutoGenerateColumns="false"
                        AllowFilteringByColumn="false" Width="100%">
                        <GroupingSettings CaseSensitive="false" />
                        <ValidationSettings ValidationGroup="vgExportStatus" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgGuardEligExpStatus_OnGridCreated" />
                            <Scrolling AllowScroll="false" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                            DataKeyNames="GUAR_ELIG_GRP_ID, grp_id" ClientDataKeyNames="grp_id, EXPORT_STATUS" DataSourceID="sdsGuarExpStatus"
                            AllowMultiColumnSorting="true">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Group" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkGuardGroup" runat="server" Text="Add Group" ToolTip="Add Group"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td  align="right" width="10px" valign ="top" style="white-space: nowrap; height: 12px">
                                             <asp:CheckBox ID="cbShowAll" runat="server" AutoPostBack="true" OnCheckedChanged="cbShowAll_OnCheckedChanged" />
                                        </td>                         
                                        <td align ="left" width="40px" style="white-space: nowrap;">
                                            <asp:Label ID="lblShowAll" runat="server" Text="Show All" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="right" runat="server" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkGuardGrpClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkGuardGrpShowHideFilter" runat="server" Text="Show Filter"
                                                CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="EditCommand">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="50px"
                                        Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                        Width="50px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn HeaderText="Group Num" DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                    SortExpression="GRP_NUM" UniqueName="GRP_NUM" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbGroupNum" runat="server" DropDownWidth="530" EnableLoadOnDemand="true"
                                            MarkFirstMatch="true" OnClientItemsRequested="rcbGroupNum_OnClientItemsRequested"
                                            AppendDataBoundItems="true" ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequesting="rcbGroupNum_OnClientItemsRequesting"
                                            OnClientDropDownClosed="rcbGroupNum_OnClientDropDownClosed" OnClientKeyPressing="rcbGroupNum_OnClientKeyPressing"
                                            OnClientSelectedIndexChanged="rcbGroupNum_OnClientSelectedIndexChanged" HighlightTemplatedItems="true"
                                            TabIndex="1" Filter="StartsWith">
                                            <HeaderTemplate>
                                                <table style="width: 505px">
                                                    <tr>
                                                        <td valign="top" style="width: 150px;" align="left">
                                                            <asp:Label ID="lblHdrGrpNum" runat="server" Width="100px" Text="Group Num"></asp:Label>
                                                        </td>
                                                        <td valign="top" align="left">
                                                            <asp:Label ID="lblHdrName" runat="server" Width="100px" Text="Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table style="width:505px">
                                                    <tr>
                                                        <td valign="top" align="left" style="width:150px">
                                                            #= Text #
                                                        </td>
                                                        <td valign="top" align="left">
                                                            #= Attributes.name #
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="GuardianEligibleExportStatus.aspx" Method="GetGroup">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblGrpNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:CustomValidator ID="cvGroupNum" runat="server" ControlToValidate="rcbGroupNum"
                                            Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select Group Num"
                                            ValidationGroup="vgExportStatus" Font-Size="12px" ForeColor="Red" ClientValidationFunction="cvGroupNum_ClientValidationFunction"></asp:CustomValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGroupNum" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_NUM")%>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGroupNum" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_NUM")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" />
                                    <ItemStyle Width="250px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                    HeaderText="Name" SortExpression="NAME" UniqueName="NAME">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGrpName" runat="server" SkinID="NoBold" Text='<%# Eval("NAME")%>'></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblGrpName" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrpName" runat="server" SkinID="NoBold" Text='<%# Eval("NAME")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="550px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="550px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Guardian Group Num" DataField="GUAR_GRP_NUM"
                                    UniqueName="GUAR_GRP_NUM" FilterControlAltText="Filter GUAR_GRP_NUM column" FilterControlWidth="70%"
                                    SortExpression="GUAR_GRP_NUM" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbguargrpnum" runat="server" Text='<%# Bind("GUAR_GRP_NUM")%>'
                                            ValidationGroup="check" MaxLength="8" Width="90%" TabIndex="2" Style="text-align: right"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this,event);"
                                            NumberFormat-DecimalDigits="0">
                                            <ClientEvents OnKeyPress="onKeyPress" />
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblguargrpnum" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvGuargrpnum" runat="server" ControlToValidate="rtbguargrpnum"
                                            Display="Dynamic" ErrorMessage="<br>Please enter Guardian Group Number" ForeColor="Red"
                                            ValidationGroup="vgExportStatus">
                                        </asp:RequiredFieldValidator>
                                        <asp:RegularExpressionValidator ID="revGuargrpnum" runat="server" ControlToValidate="rtbguargrpnum"
                                            ErrorMessage="Please enter only Number" ValidationExpression="^\d+$" ValidationGroup="check">
                                        </asp:RegularExpressionValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGuardianNum" runat="server" Text='<%# Bind("GUAR_GRP_NUM") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="false"
                                        Width="250px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="250px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Status" DataField="EXPORT_STATUS"
                                    UniqueName="EXPORT_STATUS" FilterControlAltText="Filter EXPORT_STATUS column"
                                    FilterControlWidth="70%" SortExpression="EXPORT_STATUS" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbStatus" runat="server" Width="140px" MarkFirstMatch="true"
                                            TabIndex="3" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                            Filter="StartsWith" SelectedValue='<%# Bind("EXPORT_STATUS") %>' DropDownWidth="200px"
                                            OnClientKeyPress="rcbStatus_OnClientKeyPress" AppendDataBoundItems="true" AutoPostBack="false"
                                            EnableLoadOnDemand="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="NOT_STARTED" Value="NOT_STARTED" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="TEST" Value="TEST" />
                                                <telerik:RadComboBoxItem runat="server" Text="TEST_SUBMITTED" Value="TEST_SUBMITTED"
                                                    Enabled="false" />
                                                <telerik:RadComboBoxItem runat="server" Text="PRODUCTION" Value="PRODUCTION" />
                                                <telerik:RadComboBoxItem runat="server" Text="TERMINATED" Value="TERMINATED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblExportStatus" runat="server" Text='<%# Bind("EXPORT_STATUS") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                        Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                </telerik:GridTemplateColumn>                                
                                <telerik:GridTemplateColumn UniqueName="ValidateButtonColumn" AllowFiltering="false">
                                    <ItemTemplate>
                                        <telerik:RadButton ID="rbValidate" runat="server" Text="Validate" AutoPostBack="false"
                                            OnClientClicking="rbValidate_OnClientClicking">
                                        </telerik:RadButton>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                        Width="150px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn UniqueName="ButtonColumn" AllowFiltering="false">
                                    <ItemTemplate>
                                        <telerik:RadButton ID="rbGenerate" runat="server" Text="Generate File" AutoPostBack="false"
                                            OnClientClicking="rbGenerate_OnClientClicking">
                                        </telerik:RadButton>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                        Width="150px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>                    
                    <asp:HiddenField ID="hfAttach" runat="server" />
                    <asp:HiddenField ID="hfFile" runat="server" />                    
                    <asp:SqlDataSource ID="sdsGuarExpStatus" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
                                             geg.guar_elig_grp_id    GUAR_ELIG_GRP_ID
	                                        ,g.grp_num               GRP_NUM
	                                        ,g.name                  NAME
                                            ,g.grp_id                grp_id
	                                        ,geg.guar_grp_num        GUAR_GRP_NUM
	                                        ,geg.export_status       EXPORT_STATUS
                                        FROM
	                                        guardian_eligible_groups geg
	                                        JOIN groups	g ON (g.grp_id = geg.grp_id)
                                        WHERE
                                            ( :P_SHOW_ALL = 'N' AND geg.export_status &lt;&gt; 'TERMINATED')
                                            OR
                                            ( :P_SHOW_ALL = 'Y' )
                                        ORDER BY
	                                        grp_num">
                        <SelectParameters>
                            <asp:Parameter  Name ="P_SHOW_ALL" DbType ="String" DefaultValue="N"/>                            
                        </SelectParameters>
                    </asp:SqlDataSource>                    
                </td>
            </tr>
        </table>
        <asp:Button ID="btnViewAttach" runat="server" Style="display: none" />
        <asp:HiddenField ID="hfReport" runat="server" Value="N"/>                
    </div>
    </form>
</body>
</html>
