<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BulkAttachmentsOperation.aspx.vb"
    Inherits="Payroll_BulkAttachmentsOperation" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />    
</head>
<body>
    <form id="fmBulkAttach" runat="server" defaultbutton="hdnBtn">
    <telerik:RadScriptManager ID="rsmBulkAttach" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpBulkAttach" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramBulkAttach" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblBulkAttach">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblBulkAttach" LoadingPanelID="ralpBulkAttach" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock ID="rsbBulkAttach" runat="server">
            <script language="javascript" type="text/javascript">

                var CheckId = "";
                var UploadFileName = "";
                var browserWinHeight;

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function PreventBackspaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charcode || evt.keyCode;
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

                function pageLoad() {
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
                    browserWinHeight = (browserWinHeight - 260);

                    rgService_OnGridCreated($find("<%= rgService.ClientID %>"), '');
                    rgGroups_OnGridCreated($find("<%= rgGroups.ClientID %>"), '');
                }

                function Cobra_clicked(sender, Row, ServId, ServCode) {
                    CheckId = "";
                    if (sender.checked == true) {

                        var listbox = $find("<%= rlbServices.clientID %>");
                        var items = listbox.get_items();
                        listbox.trackChanges();

                        var Servitm = new Telerik.Web.UI.RadListBoxItem
                        Servitm.set_text(ServId);
                        Servitm.set_value(ServId);
                        items.add(Servitm);
                        listbox.commitChanges();

                    }
                    else {
                        if (sender.checked == false) {

                            var count = $find("rlbServices").get_items().get_count();
                            var items = $find("rlbServices").get_items();
                            var text;
                            var UnCheckItem;
                            var uclistbox = $find("<%= rlbServices.clientID %>");
                            uclistbox.trackChanges();
                            for (var Item = 0; Item < count; Item++) {
                                UnCheckItem = $find("rlbServices").getItem(Item);
                                text = $find("rlbServices").get_items().getItem(Item).get_text();
                                if (ServId == text) {
                                    items.remove(UnCheckItem);
                                    uclistbox.commitChanges();
                                    break;
                                }

                            }

                        }
                    }

                }



                function rcbServices_OnClientDropDownClosed(sender, args) {
                    var TotalCount = $find("rlbServices").get_items().get_count();
                    var TotalID;
                    var CheckId = "";
                    for (var Item = 0; Item < TotalCount; Item++) {
                        TotalID = $find("rlbServices").get_items().getItem(Item).get_text();
                        if ((CheckId != null) && (CheckId != "")) {
                            CheckId += ",";
                        }
                        CheckId += TotalID;

                    }


                    document.getElementById("<%= hfAdmServId.ClientID %>").value = CheckId;

                    if (TotalCount > 1) {
                        sender.set_text(TotalCount + " items checked");
                    }
                    else if (TotalCount == 1) {
                        sender.set_text(TotalCount + " item checked");
                    }
                    else if (TotalCount == 0) {
                        sender.set_text("");
                    }
                    document.getElementById("<%= btnAdmServ.ClientID %>").click();

                }

                function ServiceEmptyGrid() {
                    $find("<%= rgService.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgService.ClientID %>").get_masterTableView().dataBind();
                    rgService_OnGridCreated($find("<%= rgService.ClientID %>"), '');
                }

                function rgService_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgService.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.3;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgService.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgService.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgService.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgService.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgService.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }


                        if ($find("<%= rgService.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgService.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rbGetGroups_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfAdmServId.ClientID %>").value == "") {
                        alert("Please select one or more services to look for groups");
                        args.set_cancel(true);
                    }
                }

                function ruAttachment_OnClientFileUploaded(sender, args) {
                    UploadFileName = args.get_fileName();
                }

                function rbAttach_OnClientClicking(sender, args) {
                    if ($find("<%= rcbServices.ClientID %>").get_text() == "Select") {
                        alert("Please select one or more services");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgGroups.clientID%>").get_masterTableView().get_selectedItems() == 0) {
                        alert("Please select atleast one Group");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rcbAttachmentTyp.clientID %>").get_value() == "") {
                        alert("Please select Attachment type");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rtbCopyDescription.clientID %>").get_value() == "") {
                        alert("Please enter description");
                        args.set_cancel(true);
                    }
                    else if (UploadFileName == "") {
                        alert("Please select File");
                        args.set_cancel(true);
                    }

                }


                function rbAttach_OnClientClicked(sender, args) {
                    var GrpId = "";
                    var SelectGrpId = "";
                    var SelectCount = $find("<%= rgGroups.ClientID %>").get_masterTableView().get_selectedItems().length;

                    for (var Item = 0; Item < SelectCount; Item++) {
                        GrpId = $find("<%= rgGroups.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("grp_id")
                        if ((SelectGrpId != null) && (SelectGrpId != "")) {
                            SelectGrpId += "|";
                        }
                        SelectGrpId += GrpId;
                    }
                    document.getElementById("<%= hfSelectGrpId.ClientID %>").value = SelectGrpId;
                }


                function rcbAttachmentTyp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbAttchDesc.clientID %>").set_value($telerik.findElement(args.get_item().get_element(), "lblDesc").innerHTML);
                    }


                }

                function rcbDeleteAttchType_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbDeleteAttachDesc.clientID %>").set_value($telerik.findElement(args.get_item().get_element(), "lblDeleteDesc").innerHTML);
                    }


                }

                function ruAttachment_OnClientFileUploadFailed(sender, args) {
                    alert("Problem while uploading. Please contact Administrator");
                }

                function rgGroups_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgGroups.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.6;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgGroups.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgGroups.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgGroups.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgGroups.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgGroups.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }


                        if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgGroups.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgGetAttachment_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgGetAttachment.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.6;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgGetAttachment.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgGetAttachment.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgGetAttachment.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgGetAttachment.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgGetAttachment.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }


                        if ($find("<%= rgGetAttachment.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgGetAttachment.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }


                function rbGetAttach_OnClientClicking(sender, args) {
                    if ($find("<%= rcbServices.ClientID %>").get_text() == "Select") {
                        alert("Please select one or more services to look for attachments");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rcbDeleteAttchType.ClientID%>").get_value() == "") {
                        alert("Please select Attachment type");
                        args.set_cancel(true);

                    }
                    else if ($find("<%= rtbDeleteDesc.clientID%>").get_value() == "") {
                        alert("Please enter description");
                        args.set_cancel(true);
                    }
                }

                function rtsBulkAttach_OnClientTabSelected(sender, args) {
                    if (sender.findTabByText("Groups to Copy attachment to").get_selected()) {
                        rgGroups_OnGridCreated($find("<%= rgGroups.ClientID %>"), '');
                    }

                    if (sender.findTabByText("Delete Attachments").get_selected()) {
                        rgGetAttachment_OnGridCreated($find("<%= rgGetAttachment.ClientID %>"), '');
                    }
                }

                function ibViewAttachment_OnClientClick(att_id) {
                    document.getElementById("<%=hfAttId.ClientID %>").value = att_id;
                    document.getElementById("<%=btnViewAttach.ClientID %>").click();
                    return false;
                }

                function OnRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("btnViewAttach") >= 0))
                        args.set_enableAjax(false);
                }

                function rbDelete_OnClientClicked(sender, args) {
                    var AttID = "";
                    var SelectAttId = "";
                    var SelectAttCount = $find("<%= rgGetAttachment.ClientID %>").get_masterTableView().get_selectedItems().length;

                    for (var Item = 0; Item < SelectAttCount; Item++) {
                        AttID = $find("<%= rgGetAttachment.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("att_id")
                        if ((SelectAttId != null) && (SelectAttId != "")) {
                            SelectAttId += ",";
                        }
                        SelectAttId += AttID;
                    }
                    document.getElementById("<%= hfDeleteAttId.ClientID %>").value = SelectAttId;
                }


                function rbDelete_OnClientClicking(sender, args) {
                    if ($find("<%= rcbServices.ClientID %>").get_text() == "") {
                        alert("Please select one or more services to look for attachments");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rcbDeleteAttchType.ClientID%>").get_value() == "") {
                        alert("Please select Attachment type");
                        args.set_cancel(true);

                    }
                    else if ($find("<%= rtbDeleteDesc.clientID%>").get_value() == "") {
                        alert("Please enter description");
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rgGetAttachment.clientID%>").get_masterTableView().get_selectedItems() == 0) {
                        alert("Please select atleast one Attachment");
                        args.set_cancel(true);
                    }

                    else if (confirm("Delete operation cannot be reverted. Sure you want to delete selected attachments?")) {

                    }
                    else {
                        args.set_cancel(true);
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rbClearSelection_OnClientClicking(sender, args) {
                    var ComboChk = $find("<%= rcbServices.ClientID %>");
                    var count = $find("rlbServices").get_items().get_count();

                    for (var item = 0; item < count; item++) {
                        var ChkSelect = $telerik.findElement(ComboChk.findItemByValue($find("rlbServices").get_items().getItem(item).get_text()).get_element(), "cbSelect");
                        if (ChkSelect.checked == true) {
                            ChkSelect.checked = false
                        }
                    }

                    $find("rlbServices").trackChanges();
                    $find("rlbServices").get_items().clear();
                    $find("rlbServices").commitChanges();
                    document.getElementById("<%= hfAdmServId.ClientID %>").value = "";
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblBulkAttach" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td style="width: 100%">
                    <table width="100%">
                        <tr>
                            <td style="width: 40px">
                                <asp:Button ID="hdnBtn" runat="server" Style="display: none" />
                                <asp:Label ID="lblState" runat="server" Text="State"></asp:Label>
                            </td>
                            <td style="width: 80px">
                                <telerik:RadTextBox ID="rtbState" runat="server" Width="50px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 50px">
                                <asp:Label ID="lblService" runat="server" Text="Service"></asp:Label>
                            </td>
                            <td style="width: 190px">
                                <telerik:RadComboBox ID="rcbServices" runat="server" DropDownWidth="430px" EmptyMessage="Select"
                                    AutoPostBack="true" DataSourceID="sdsServices" HighlightTemplatedItems="true"
                                    Height="400px" DataTextField="adm_serv_code" OnClientDropDownClosed="rcbServices_OnClientDropDownClosed"
                                    DataValueField="adm_serv_id" EnableCheckAllItemsCheckBox="true" MarkFirstMatch="true"
                                    Width="150px">
                                    <HeaderTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td align="center" style="width: 150px;">
                                                    <asp:Label ID="lblService" runat="server" Text="Service"></asp:Label>
                                                </td>
                                                <td align="center" style="width: 250px;">
                                                    <asp:Label ID="lblHdrServCode" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td valign="top" align="left" style="width: 60px;">
                                                    <asp:CheckBox ID="cbSelect" runat="server" />
                                                </td>
                                                <td valign="top" align="left" style="width: 90px;">
                                                    <asp:Label ID="lblServCode" runat="server" SkinID="NoBold" Text='<%# Bind("adm_serv_code")  %>'></asp:Label>
                                                </td>
                                                <td valign="top" align="left" style="width: 250px;">
                                                    <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Text='<%# Bind("description")  %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:SqlDataSource ID="sdsServices" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT 
                                                                                          adm_serv_id 
                                                                                        , adm_serv_code 
                                                                                        , description
                                                                                FROM 
                                                                                            admin_services 
                                                                                ORDER BY
                                                                                            adm_serv_code"></asp:SqlDataSource>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbClearSelection" runat="server" Text="Clear Selection" AutoPostBack="true"
                                    OnClientClicking="rbClearSelection_OnClientClicking">
                                </telerik:RadButton>
                                <asp:Button ID="btnAdmServ" runat="server" Style="display: none" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgService" runat="server" Width="60%" AllowSorting="true">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnCommand="function(){}" OnGridCreated="rgService_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False">
                            <Columns>
                                <telerik:GridBoundColumn DataField="adm_serv_id" FilterControlAltText="Filter adm_serv_id column"
                                    DataType="System.Int32" HeaderText="ServID" ReadOnly="True" SortExpression="adm_serv_id"
                                    UniqueName="ServID" Visible="false">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="adm_serv_code" FilterControlAltText="Filter adm_serv_code column"
                                    HeaderText="Service" ReadOnly="True" SortExpression="adm_serv_code" UniqueName="Service">
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="15%" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="15%" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                    DataType="System.String" HeaderText="Description" ReadOnly="True" SortExpression="description"
                                    UniqueName="Description">
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="45%" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="45%" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsAdminService" runat="server" ProviderName="System.Data.OracleClient">
                    </asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsEmpty" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
                                                                                          adm_serv_id 
                                                                                        , adm_serv_code 
                                                                                        , description
                                                                                FROM 
                                                                                            admin_services 
                                                                                WHERE
                                                                                            adm_serv_id = :P_ADM_SERV_ID">
                        <SelectParameters>
                            <asp:Parameter Name="P_ADM_SERV_ID" DbType="Int32" DefaultValue="0" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsBulkAttach" runat="server" SelectedIndex="0" MultiPageID="rmpBulkAttach"
                        OnClientTabSelected="rtsBulkAttach_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab PageViewID="rpvCopyGroups" Text="Groups to Copy attachment to">
                            </telerik:RadTab>
                            <telerik:RadTab PageViewID="rpvDeleteAttachment" Text="Delete Attachments">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpBulkAttach" runat="server" SelectedIndex="0" Width="100%">
                        <telerik:RadPageView ID="rpvCopyGroups" runat="server" Width="100%">
                            <table width="80%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgGroups" runat="server" AllowMultiRowSelection="true" AllowSorting="true">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="rgGroups_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="grp_id" AllowMultiColumnSorting="true"
                                                ClientDataKeyNames="grp_id">
                                                <Columns>
                                                    <telerik:GridClientSelectColumn UniqueName="SelColumn">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                        HeaderText="Group Num" ReadOnly="True" SortExpression="grp_num" UniqueName="grp_num">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="25%" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="grp_name" FilterControlAltText="Filter grp_name column"
                                                        HeaderText="Name" SortExpression="grp_name" UniqueName="grp_name">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="45%" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="45%" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="state" FilterControlAltText="Filter state column"
                                                        HeaderText="State" SortExpression="state" UniqueName="state">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="grp_id" DataType="System.Int32" FilterControlAltText="Filter grp_id column"
                                                        HeaderText="grp_id" SortExpression="grp_id" UniqueName="grp_id" Visible="false">
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsGroups" runat="server" ProviderName="System.Data.OracleClient">
                                        </asp:SqlDataSource>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="right">
                                        <telerik:RadButton ID="rbGetGroups" runat="server" Text="Get Groups" AutoPostBack="true"
                                            OnClientClicking="rbGetGroups_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td style="width: 103px">
                                                    <asp:Label ID="lblAttachHdr" runat="server" Text="Attachment Type"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadComboBox ID="rcbAttachmentTyp" runat="server" Width="150px" MarkFirstMatch="true"
                                                        EmptyMessage="Select" DataSourceID="sdsAttachTyps" DataTextField="attTypCode"
                                                        HighlightTemplatedItems="true" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                        DataValueField="attTypId" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbAttachmentTyp_OnClientSelectedIndexChanged">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px">
                                                                        <asp:Label ID="lblHdrType" runat="server" Text="Type"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 300px">
                                                                        <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px">
                                                                        <asp:Label ID="lblType" runat="server" Text='<%# Eval("attTypCode") %>' SkinID="NoBold"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 300px">
                                                                        <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("Description") %>' SkinID="NoBold"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:SqlDataSource ID="sdsAttachTyps" runat="server" ProviderName="System.Data.OracleClient"
                                                        SelectCommand="SELECT
                                                                            at.att_typ_id  	attTypId
                                                                            ,at.att_typ_code  	attTypCode
                                                                            ,description        Description
                                                                FROM
                                                                            Attachment_types at
                                                                WHERE
	                                                                at.att_typ_id IN (SELECT vwb.att_typ_id FROM vw_bulk_attachment_types vwb)
                                                                ORDER BY
                                                                       at.att_typ_code"></asp:SqlDataSource>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbAttchDesc" runat="server" ReadOnly="true" Width="353px"
                                                        onkeydown="PreventBackspaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="3">
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px">
                                                                <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbCopyDescription" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    runat="server" Width="510px" Style="text-transform: uppercase">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td style="padding-left: 110px">
                                                    <telerik:RadAsyncUpload ID="ruAttachment" runat="server" OnClientFileUploaded="ruAttachment_OnClientFileUploaded"
                                                        OnClientFileUploadFailed="ruAttachment_OnClientFileUploadFailed" TabIndex="3"
                                                        MaxFileInputsCount="1" Style="background: none;">
                                                    </telerik:RadAsyncUpload>
                                                </td>
                                                <td>
                                                    <telerik:RadButton ID="rbAttach" runat="server" Text="Attach File" AutoPostBack="true"
                                                        OnClientClicking="rbAttach_OnClientClicking" OnClientClicked="rbAttach_OnClientClicked">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvDeleteAttachment" runat="server" Width="100%" Style="table-layout: fixed">
                            <table id="tblDelete" width="100%" runat="server" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td style="width: 205px; text-align: right">
                                                    <asp:Label ID="lblDeletehdr" runat="server" Text="Type"></asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadComboBox ID="rcbDeleteAttchType" runat="server" Width="150px" MarkFirstMatch="true"
                                                        EmptyMessage="Select" DataSourceID="sdsDeleteAttachType" DataTextField="attTypCode"
                                                        Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" DataValueField="attTypId"
                                                        HighlightTemplatedItems="true" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbDeleteAttchType_OnClientSelectedIndexChanged">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px">
                                                                        <asp:Label ID="lblDeleteType" runat="server" Text="Type"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 300px">
                                                                        <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px">
                                                                        <asp:Label ID="lblDeleteType" runat="server" Text='<%# Eval("attTypCode") %>' SkinID="NoBold"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 300px">
                                                                        <asp:Label ID="lblDeleteDesc" runat="server" Text='<%# Eval("Description") %>' SkinID="NoBold"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:SqlDataSource ID="sdsDeleteAttachType" runat="server" ProviderName="System.Data.OracleClient"
                                                        SelectCommand="SELECT
                                                                            at.att_typ_id  	attTypId
                                                                            ,at.att_typ_code  	attTypCode
                                                                            ,description        Description
                                                                FROM
                                                                            Attachment_types at
                                                                WHERE
	                                                                at.att_typ_id IN (SELECT vwb.att_typ_id FROM vw_bulk_attachment_types vwb)
                                                                ORDER BY
                                                                        at.att_typ_code   
                                                                  "></asp:SqlDataSource>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbDeleteAttachDesc" ReadOnly="true" runat="server" Width="330px"  onkeydown="PreventBackspaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td colspan="3">
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblDeleteDesc" runat="server" Text="Description (part or % for wildcard)"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbDeleteDesc" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Width="500px" Style="text-transform: uppercase">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgGetAttachment" runat="server" AllowMultiRowSelection="true"
                                            AllowSorting="true" Width="100%">
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="rgGetAttachment_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="att_id" ClientDataKeyNames="att_id"
                                                AllowMultiColumnSorting="true">
                                                <Columns>
                                                    <telerik:GridClientSelectColumn UniqueName="SelColumn">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="att_id" FilterControlAltText="Filter att_id column"
                                                        HeaderText="att_id" SortExpression="att_id" UniqueName="att_id" Visible="false">
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                        HeaderText="Group Num" ReadOnly="True" SortExpression="grp_num" UniqueName="grp_num">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                        HeaderText="Description" SortExpression="description" UniqueName="description">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn UniqueName="ViewAttach" HeaderText="View" AllowSorting="false">
                                                        <ItemTemplate>
                                                            <asp:ImageButton ID="ibViewAttachment" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                                                Width="18px" Height="18px" />
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="state" FilterControlAltText="Filter state column"
                                                        HeaderText="State" SortExpression="state" UniqueName="state">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="55px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="creation_date" FilterControlAltText="Filter creation_date column"
                                                        DataFormatString="{0:MM-dd-yyyy}" HeaderText="Att Dt" SortExpression="creation_date"
                                                        UniqueName="creation_date">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                                        HeaderText="Group Name" SortExpression="name" UniqueName="name">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="220px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="file_path" FilterControlAltText="Filter file_path column"
                                                        HeaderText="Path" SortExpression="file_path" UniqueName="file_path">
                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="260px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="260px" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:SqlDataSource ID="sdsGetAttach" runat="server" ProviderName="System.Data.OracleClient">
                                        </asp:SqlDataSource>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="right">
                                        <telerik:RadButton ID="rbGetAttach" runat="server" Text="Get Attachments" AutoPostBack="true"
                                            OnClientClicking="rbGetAttach_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" AutoPostBack="true"
                                            OnClientClicking="rbDelete_OnClientClicking" OnClientClicked="rbDelete_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfAdmServId" runat="server" />
                    <telerik:RadListBox ID="rlbServices" runat="server" Style="display: none">
                    </telerik:RadListBox>
                    <asp:HiddenField ID="hfSelectGrpId" runat="server" />
                    <asp:HiddenField ID="hfAttId" runat="server" />
                    <asp:Button ID="btnViewAttach" runat="server" Style="display: none" />
                    <asp:HiddenField ID="hfDeleteAttId" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
