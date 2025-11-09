<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CarrierPaymentSetup.aspx.vb"
    Inherits="Admin_CarrierPaymentSetup" %>

    <%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCarrierPayment" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCarrierPayment" runat="server" EnablePageMethods="true">
         <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbConInTypes" runat="server">
            <script language="javascript" type="text/javascript">
                var alertFlag = "YES";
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

                function imgHotKeys_OnMouseOver(sender, args) {                    
                    var radToolTip = $find("ucHotKeys" + "_rtHotKey");
                    radToolTip.show();
                    $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);                    
                    ShowHideHotKeys('N', 'N', 'Y', 'N', 'N', 'N', 'N');                    
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rcbGrpNum_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGrpNum_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        var rtbName = $find(sender.get_id().replace("rcbGrpNum", "rtbName"));
                        rtbName.set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%=hfGrpID.ClientID%>").value = sender.get_value();
                        $find(sender.get_id().replace("rcbGrpNum", "rcbPartyNum")).clearItems();
                    }
                    else {
                        document.getElementById("<%=hfGrpID.ClientID%>").value = 0;
                    }
                }

                function rcbGrpNum_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%=hfGrpID.ClientID%>").value = 0;
                        $find(sender.get_id().replace("rcbGrpNum", "rtbName")).set_value("");
                        $find(sender.get_id().replace("rcbGrpNum", "rcbPartyNum")).set_value("");
                        $find(sender.get_id().replace("rcbGrpNum", "rcbPartyNum")).set_text("");
                        $find(sender.get_id().replace("rcbGrpNum", "rcbPartyNum")).clearItems();
                        $find(sender.get_id().replace("rcbGrpNum", "rcbPartyNum")).clearSelection();                        
                        return false;
                    }
                }

               function rcbGrpNum_OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                // item.select();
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

                function rcbPartyNum_OnClientSelectedIndexChanged(sender, eventArgs) {
                    document.getElementById("<%= hfPayInfoPtyId.ClientID %>").value = sender.get_value();
                }

                function rcbPartyNum_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grpid"] = document.getElementById("<%=hfGrpID.ClientID%>").value;
                    if ($find(sender.get_id().replace("rcbPartyNum", "rcbGrpNum")).get_value() == "") {
                        alert("Please select Group");
                        sender.hideDropDown();
                        args.set_cancel(true);
                    }
                   
                }

                function rgCarrierPayment_OnGridCreated(sender, args) {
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


                    var scrollArea = $find("<%= rgCarrierPayment.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight - 210;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgCarrierPayment.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                    }
                    if ($find("rgCarrierPayment").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgCarrierPayment").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgCarrierPayment_OnGridCreated($find("<%= rgCarrierPayment.ClientID %>"), '');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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
                function rcbGrpNum_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode=="13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                            return false;
                        }
                    }
                }

               
                function rcbPartyNum_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }
                function rcbGLNum_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }
                function rcbBankAcc_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }
                function rcbPayableAmt_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }
                function rcbPaymentType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rbGetRecord_OnClientClicking(sender, args) {                    
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                    var rgCarrierPayment = $find("<%=rgCarrierPayment.ClientID %>");
                    var filterRow = $telerik.$(rgCarrierPayment.get_element()).find(".rgFilterRow");
                    var group = $telerik.findElement(filterRow[0], "GROUPS.GRP_NUM");
                    var name = $telerik.findElement(filterRow[0], "NAME");
                    var pty_num = $telerik.findElement(filterRow[0], "PARTIES.PTY_NUM");
                    var gl_account = $telerik.findElement(filterRow[0], "GL_ACCOUNT");
                    var BankCode = $telerik.findElement(filterRow[0], "BNK_ACC_CODE");
                    var Eff_Date = $telerik.findElement(filterRow[0], "EFFECTIVE_DATE");
                    var Term_Date = $telerik.findElement(filterRow[0], "TERMINATION_DATE");
                    var Process_Type = $telerik.findElement(filterRow[0], "PAYMENT_PROCESS_TYPE");
                    if (group.value == "" && name.value == "" && pty_num.value == "" && gl_account.value == "" && BankCode.value == "" && Eff_Date.value == "" && Term_Date.value == "" && Process_Type.value == "") {
                        alert("Please enter any one filter criteria");
                        args.set_cancel(true);
                    }
                    else {
                        sender.click();
                    }                    
                }

                function gridKeyDown(evt) {
                    if (evt.keyCode == 119) {
                        evt.preventDefault();
                        document.activeElement.blur();
                        setTimeout(function () { rbGetRecord.click(); }, 50);
                    }
                    if (evt.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            if ($find("<%=rgCarrierPayment.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                                document.getElementById("<%= rbF4Option.ClientID %>").click();
                                evt.preventDefault();
                            }
                        }
                    }
                }

                function rgCarrierPayment_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("valCarrierPayments")) {
                            args.set_cancel(true);
                        }
                    }     
                    if (args.get_commandName() == "Edit" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }                     
                    }
                }              

                function chkShowAll_onclick(sender) {                    
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "Yes") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }                                     
                }              

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpCarrierPayment" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampCarrierPayment" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCarrier">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCarrier" LoadingPanelID="ralpCarrierPayment" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblCarrier" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
            <table runat="server" width="100%" style="table-layout: fixed;">
            <tr>                
                <td>
                    <telerik:RadButton ID ="rbGetRecord" runat ="server" Text ="Get Record (F8)" OnClientClicking ="rbGetRecord_OnClientClicking" UseSubmitBehavior="false"></telerik:RadButton>

                </td>
            </tr>
        </table>
        <table runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCarrierPayment" runat="server" DataSourceID="edsCarrierPayments"
                        Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        AllowFilteringByColumn="true" AllowSorting="True" AllowPaging="True" GroupPanelPosition="Top"
                        PageSize="20" ResolvedRenderMode="Classic" OnkeyDown="gridKeyDown(event);">
                        <ValidationSettings ValidationGroup="valCarrierPayments" />
                        <ClientSettings EnablePostBackOnRowClick="false">
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="3" />
                            <ClientEvents OnGridCreated="rgCarrierPayment_OnGridCreated" OnCommand ="rgCarrierPayment_OnCommand"/>
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="CAR_PAY_ID,CARRIER_PTY_ID, GRP_ID, INT_ACC_ID, BNK_ACC_ID"
                            CurrentResetPageIndexAction="SetPageIndexToFirst" CommandItemDisplay="Top" EditMode="InPlace"
                            AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Carrier Payment Setup"></CommandItemSettings>
                            <CommandItemTemplate>
                                <table id="tb1CarPayTemplate" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Carrier Payment Setup" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Carrier Payment Setup" ></asp:LinkButton>
                                        </td>
                                        <td width="20px">
                                            <asp:CheckBox ID="chkShowAll" runat="server" AutoPostBack="false" 
                                                            onclick="return chkShowAll_onclick(this);" />
                                         </td>
                                         <td align="left" width="60px" style="white-space: nowrap;">
                                             <asp:Label ID="lblShowAll" runat="server" Text="Show All?" SkinID="NoBold"></asp:Label>
                                         </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkCarPayClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkCarPayShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                          <td align="right" style="white-space: nowrap; width: 25px">
                                                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                                ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                        </td>
                                        <td align="right" width="25px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                             Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid"/>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                    UniqueName="CarrierPaymentsEdit">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="GROUPS.GRP_NUM" FilterControlAltText="Filter GROUPS.GRP_NUM column"
                                    HeaderText="Group Num" SortExpression="GROUPS.GRP_NUM" UniqueName="GROUPS.GRP_NUM"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbGrpNum" runat="server" EnableLoadOnDemand="true" DataTextField="GRP_NUM"
                                            DataValueField="GRP_ID" SelectedValue='<%# Bind("GRP_ID") %>' TabIndex="1" MarkFirstMatch="true"
                                            AutoPostBack="false" HighlightTemplatedItems="true" Width="90%" EmptyMessage=""
                                            Filter="StartsWith" DropDownWidth="350px" OnClientSelectedIndexChanged="rcbGrpNum_OnClientSelectedIndexChanged"
                                             OnClientItemsRequesting="rcbGrpNum_OnClientItemsRequesting" 
                                            OnClientItemsRequested="rcbGrpNum_OnClientItemsRequested" ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed ="rcbGrpNum_OnClientDropDownClosed"
                                            OnClientKeyPressing="rcbGrpNum_OnClientKeyPressing">
                                            <WebServiceSettings Path="CarrierPaymentSetup.aspx" Method="GetGroupNum">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table width="330px">
                                                    <tr>
                                                        <td align="left" style="width: 80px;">
                                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                        </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                            <table width="330px" >
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                               #= Text #
                                                            </td>
                                                            <td align="left" >
                                                                #= Attributes.name #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvGrpNum" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvGrpNum" runat="server" ControlToValidate="rcbGrpNum"
                                            Display="Dynamic" ErrorMessage="Please select Group Num" ForeColor="Red" ValidationGroup="valCarrierPayments"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGrpNum" runat="server" Text='<%# Eval("GROUPS.GRP_NUM") %>' SkinID="NoBold"
                                            Width="90%"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrpNum" runat="server" Text='<%# Eval("GROUPS.GRP_NUM") %>' SkinID="NoBold"
                                            Width="90%"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                    <ItemStyle Width="110px" VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GROUPS.NAME" FilterControlAltText="Filter GROUPS.NAME column"
                                    HeaderText="Group Name" SortExpression="GROUPS.NAME" UniqueName="NAME" AutoPostBackOnFilter="false"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblName" runat="server" Text='<%# Eval("GROUPS.NAME") %>' SkinID="NoBold"
                                            Width="90%"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbName" runat="server" Width="80%" MaxLength="60" ReadOnly="true"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblName" runat="server" Text='<%# Eval("GROUPS.NAME") %>' SkinID="NoBold"
                                            Width="90%"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="350px" />
                                    <ItemStyle Width="350px" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PARTIES.PTY_NUM" FilterControlAltText="Filter PARTIES.PTY_NUM column"
                                    HeaderText="Carrier" SortExpression="PARTIES.PTY_NUM" UniqueName="PARTIES.PTY_NUM"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <InsertItemTemplate>                                      
                                        <telerik:RadComboBox ID="rcbPartyNum" runat="server" DataTextField="pty_num" DataValueField="pty_id"
                                             DropDownWidth="500px" Width="90%" EmptyMessage=""
                                            EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientItemsRequesting ="rcbPartyNum_OnClientItemsRequesting"
                                            TabIndex="2" OnClientSelectedIndexChanged="rcbPartyNum_OnClientSelectedIndexChanged"
                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbPartyNum_OnClientKeyPressing">
                                             <WebServiceSettings Path="CarrierPaymentSetup.aspx" Method="GetCarrier">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 150px;" align="left">
                                                            <asp:Label ID="lblHdrPtyNum" runat="server" Text="Party Num"></asp:Label>
                                                        </td>
                                                        <td style="width: 350px;" align="left">
                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblHdrptyId" runat="server" Text="PtyID"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                             <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 150px;">
                                                                #=Text#
                                                            </td>
                                                            <td style="width: 350px;">
                                                                #=Attributes.name#
                                                            </td>
                                                            <td style="display: none;" >
                                                                #=Attributes.pty_id#
                                                            </td>
                                                        </tr>
                                                    </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvPartyNum" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPartyNum" runat="server" ControlToValidate="rcbPartyNum"
                                            Display="Dynamic" ErrorMessage="Please select Carrier" ForeColor="Red" ValidationGroup="valCarrierPayments">
                                        </asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblPtyNum" runat="server" Text='<%# Eval("PARTIES.PTY_NUM") %>' SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPtyNum" runat="server" Text='<%# Eval("PARTIES.PTY_NUM") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Width="120px" VerticalAlign="Top" HorizontalAlign="Left" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                        Wrap="False" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INTERFACE_ACCOUNTS.GL_ACCOUNT" FilterControlAltText="Filter INTERFACE_ACCOUNTS.GL_ACCOUNT column"
                                    HeaderText="GL Num" SortExpression="INTERFACE_ACCOUNTS.GL_ACCOUNT" UniqueName="GL_ACCOUNT"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbGLNum" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                            DataSourceID="edsInterfaceAccount" DataTextField="GL_ACCOUNT" EmptyMessage="Select"
                                            DataValueField="INT_ACC_ID" DropDownWidth="450px" Width="80%" TabIndex="3" SelectedValue='<%# Bind("INT_ACC_ID") %>'
                                            Filter="Contains" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbGLNum_OnClientKeyPressing">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblHdrGlAcc" runat="server" Text="Gl Account"></asp:Label>
                                                        </td>
                                                        <td style="width: 350px;" align="left">
                                                            <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;">
                                                            <asp:Label ID="lblGlAcc" runat="server" SkinID="NoBold" Text='<%# Eval("GL_ACCOUNT") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 350px;">
                                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvGlAcc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvGlAcc" runat="server" ControlToValidate="rcbGlNum"
                                            Display="Dynamic" ErrorMessage="Please select Gl Account" ForeColor="Red" ValidationGroup="valCarrierPayments">
                                        </asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGl_Acconut" runat="server" Text='<%# Eval("INTERFACE_ACCOUNTS.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGl_Acconut" runat="server" Text='<%# Eval("INTERFACE_ACCOUNTS.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle Width="120px" VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_ACCOUNTS.BNK_ACC_CODE" FilterControlAltText="Filter BANK_ACCOUNTS.BNK_ACC_CODE column"
                                    HeaderText="Bank Account" SortExpression="BANK_ACCOUNTS.BNK_ACC_CODE" UniqueName="BNK_ACC_CODE"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbBankAcc" runat="server" DataSourceID="edsBankAccounts"
                                            TabIndex="4" DataTextField="BNK_ACC_CODE" Filter="StartsWith" MarkFirstMatch="true"
                                            HighlightTemplatedItems="true" DataValueField="BNK_ACC_ID" SelectedValue='<%# Bind("BNK_ACC_ID") %>'
                                            DropDownWidth="570px" Width="90%" EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true"
                                            OnClientKeyPressing="rcbBankAcc_OnClientKeyPressing" OnPreRender="rcbBankAcc_PreRender" OnItemDataBound="rcbBankAcc_ItemDataBound">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblHdrBankAcc" runat="server" Text="Bank Account"></asp:Label>
                                                        </td>
                                                        <td style="width: 110px;" align="left">
                                                            <asp:Label ID="lblHdrAccNum" runat="server" Text="Account Num"></asp:Label>
                                                        </td>
                                                        <td style="width: 350px;" align="left">
                                                            <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;">
                                                            <asp:Label ID="lblGlAcc" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 110px;">
                                                            <asp:Label ID="lblAccNum" runat="server" Text='<%# Eval("BNK_ACC_NUM") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td style="width: 350px;">
                                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvBankAcc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvBankAcc" runat="server" ControlToValidate="rcbBankAcc"
                                            Display="Dynamic" ErrorMessage="Please select Bank Account" ForeColor="Red" ValidationGroup="valCarrierPayments">
                                        </asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblBankAcc" runat="server" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_CODE") %>'
                                            SkinID="NoBold" Width="90%"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBankAcc" runat="server" Text='<%# Eval("BANK_ACCOUNTS.BNK_ACC_CODE") %>'
                                            SkinID="NoBold" Width="90%"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                    <ItemStyle Width="130px" VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>                                
                                <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                    FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                                    UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="false" CurrentFilterFunction="EqualTo"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="90%" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                            AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000">
                                            <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="6" AutoCompleteType="None"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                            Display="Dynamic" ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="valCarrierPayments">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE" ,"{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold" Width="90%"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                    <ItemStyle Width="130px" VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                    FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                    SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" AutoPostBackOnFilter="false"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="95%" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'
                                            AutoPostBack="false" DateInput-AutoCompleteType="None" MinDate="01/01/1900" MaxDate="01/01/3000"
                                            DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="7">
                                            <DateInput ID="diTermDate" runat="server" AutoCompleteType="None" TabIndex="7" DateFormat="MM-dd-yyyy"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold" Width="90%"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle Width="120px" VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYMENT_PROCESS_TYPE" FilterControlAltText="Filter PAYMENT_PROCESS_TYPE column"
                                    HeaderText="Payment Type" SortExpression="PAYMENT_PROCESS_TYPE" UniqueName="PAYMENT_PROCESS_TYPE"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbPaymentType" runat="server" SelectedValue='<%# Bind("PAYMENT_PROCESS_TYPE") %>'
                                            Width="85%" DefaultValue="DAILY" TabIndex="8" MarkFirstMatch="true" Filter="StartsWith"
                                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbPaymentType_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="DAILY" Value="DAILY" />
                                                <telerik:RadComboBoxItem runat="server" Text="SCHEDULED" Value="SCHEDULED" />                                                
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvPaymentType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPaymentType" runat="server" ControlToValidate="rcbPaymentType"
                                            Display="Dynamic" ErrorMessage="Please select Payment Type" ForeColor="Red" ValidationGroup="valCarrierPayments"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPaymentType" runat="server" Text='<%# Eval("PAYMENT_PROCESS_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                    <ItemStyle Width="120px" VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridTemplateColumn>   
                                <telerik:GridTemplateColumn DataField="PAYMENT_SCHEDULE_DAY" DataType="System.Int16"
                                    FilterControlAltText="Filter PAYMENT_SCHEDULE_DAY column" HeaderText="Payment Schedule Day"
                                    SortExpression="PAYMENT_SCHEDULE_DAY" UniqueName="PAYMENT_SCHEDULE_DAY" AutoPostBackOnFilter="false"
                                    CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPaymentDay" runat="server" Text='<%# Bind("PAYMENT_SCHEDULE_DAY") %>'
                                            Width="90%" MaxLength="2" TabIndex="9" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPaymentDay" runat="server" Text='<%# Eval("PAYMENT_SCHEDULE_DAY") %>'
                                            SkinID="NoBold" Width="90%"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                    <ItemStyle VerticalAlign="Top" Width="150px" HorizontalAlign="Right" />
                                </telerik:GridTemplateColumn>                                                             
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Group Num - {0}?"
                                    ConfirmTextFields="GROUPS.GRP_NUM" FilterControlAltText="Filter column column"
                                    UniqueName="CarrierDelete">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPlanCarriers" runat="server" DefaultContainerName="TreatiesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PLAN_CARRIERS">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsInterfaceAccount" runat="server" DefaultContainerName="TreatiesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="INTERFACE_ACCOUNTS">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsBankAccounts" runat="server" DefaultContainerName="TreatiesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="BANK_ACCOUNTS">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsCarrierPayments" runat="server" DefaultContainerName="TreatiesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="CARRIER_PREMIUM_PAYMENTS" Include="BANK_ACCOUNTS, INTERFACE_ACCOUNTS, PARTIES, GROUPS"
                        OrderBy="it.GROUPS.GRP_NUM">
                        <InsertParameters>
                            <asp:Parameter Name="AUDIT_COMPLETED_FLAG" DbType="String" DefaultValue="N" />
                            <asp:Parameter Name="CARRIER_PTY_ID" DbType="Int32" />
                            <asp:Parameter Name="CAR_PAY_ID" DbType="Int32" />
                            <asp:Parameter Name="GRP_ID" DbType="Int32" />
                            <asp:Parameter Name="INT_ACC_ID" DbType="Int32" />
                            <asp:Parameter Name ="PAYABLE_AMT_TYPE" DbType ="String" DefaultValue ="CARRIER" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
            <table>
            <tr>
                <td>
                    <asp:HiddenField ID="hfPayInfoPtyId" runat="server" />
                    <asp:HiddenField ID="hfSaveChanges" runat="server" />            
                    <asp:HiddenField ID ="hfGrpID" runat ="server" Value="0" />     
                    <asp:HiddenField ID="hfReqContext" runat="server" />
                    <telerik:RadButton ID ="rbF4Option" runat ="server" style="display :none"></telerik:RadButton>   
                     <uc:ucHotKeys ID="ucHotKeys" runat="server" />         
                </td>
            </tr>
        </table>
                </td>
            </tr>            
        </table>       
    </div>
    </form>
</body>
</html>
