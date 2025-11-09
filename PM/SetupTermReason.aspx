<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupTermReason.aspx.vb" Inherits="PM_SetupTermReason" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmTermReason" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmTermReason" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpTermReason" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbTermReason" runat="server">
                <script type="text/javascript">
                    var mode;

                    function RedirectToWelcomeScreen() {
                        var url = location.href;
                        var urlparts = url.split("/");
                        var refloc = '';
                        if (urlparts[2].substr(9, 1) == ":") {
                            refloc = "/" + urparts[3];
                        }
                        window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                    }

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        $find("<%= rgTermReason.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgTermReason.ClientID %>").get_element(), "lnkTermReasonClearFilter").style.display = "none";
                        BindTermReason();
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

                    function rgTermReason_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindTermReason();
                            return false;
                        }
                        if (args.get_commandName() == "Edit") {
                            mode = "UPDATE";
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            document.getElementById("<%= hfTermReasonId.ClientID %>").value = $find("<%= rgTermReason.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["wf_term_reason_id"];
                            $find("<%= rtbCode.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_term_reason_code"));
                            $find("<%= rtbDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_term_reason_desc"));
                            $find("<%= rwTermReason.ClientID %>").set_title("Edit Term Reason: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_term_reason_code"));
                            $find("<%= rtbCode.ClientID %>")._textBoxElement.readOnly = true;
                            $find("<%= rwTermReason.ClientID %>").show();
                            $find("<%= rwTermReason.ClientID %>").set_height(document.getElementById("<%= tblTermReasonGrid.ClientID %>").clientHeight + 60);
                            $find("<%= rtbDesc.ClientID %>").focus();
                        }
                        if (args.get_commandName() == "Delete") {
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            var rtbCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_term_reason_code");
                            var TermReasonId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_term_reason_id");
                            mode = "DELETE";
                            if (confirm("Are you sure you want to delete the Term Reason - " + rtbCode + "?")) {
                                $find("<%= ralpTermReason.ClientID%>").show("<%= tblTermReasonGrid.ClientID%>");
                                PageMethods.TermReasonSave(mode, "", "", TermReasonId, TermReasonSaveSuccess, TermReasonSaveFailure);
                            }
                        }
                    }

                    function rgTermReason_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfTermReasonId.ClientID %>").value == args.get_item().get_dataItem().wf_term_reason_id)
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }

                    function BindTermReason() {
                        $find("<%= ralpTermReason.ClientID  %>").show("<%= tblTermReason.ClientID %>");
                        var rgTermReason = $find("<%= rgTermReason.ClientID %>").get_masterTableView();
                        PageMethods.GetTermReason(rgTermReason.get_currentPageIndex().toString(), rgTermReason.get_pageSize().toString(),
                            rgTermReason.get_sortExpressions().toString(), rgTermReason.get_filterExpressions().toList(),
                            GetTermReasonSuccess, GetTermReasonFailure);
                        return false;
                    }

                    function GetTermReasonSuccess(result) {
                        var rgTermReason = $find("<%= rgTermReason.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgTermReason.set_virtualItemCount(result[0].RowCount);
                                rgTermReason.set_dataSource(result);
                                rgTermReason.clearSelectedItems();
                                rgTermReason.dataBind();
                                rgTermReason_OnGridCreated($find("<%= rgTermReason.ClientID %>"), '');
                                if (rgTermReason.get_selectedItems().length == 0)
                                    rgTermReason.selectItem(rgTermReason.get_dataItems()[0].get_element());
                                document.getElementById("<%= hfTermReasonId.ClientID %>").value = "";
                            }
                            else {
                                $find("<%= ralpTermReason.ClientID %>").hide("<%= tblTermReason.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyTermReason();
                            $find("<%= ralpTermReason.ClientID %>").hide("<%= tblTermReason.ClientID %>");
                            return false;
                        }
                        $find("<%= ralpTermReason.ClientID %>").hide("<%= tblTermReason.ClientID %>");
                    }

                    function GetTermReasonFailure(result) {
                        $find("<%= ralpTermReason.ClientID %>").hide("<%= tblTermReason.ClientID %>");
                        alert(result.get_message());
                    }

                    function BindEmptyTermReason() {
                        var rgTermReason = $find("<%= rgTermReason.ClientID %>").get_masterTableView();
                        rgTermReason.set_virtualItemCount(0);
                        rgTermReason.set_dataSource(new Array());
                        rgTermReason.dataBind();
                        rgTermReason_OnGridCreated($find("<%= rgTermReason.ClientID%>"), '');
                        $find("<%= ralpTermReason.ClientID%>").hide("<%= tblTermReason.ClientID%>");
                    }

                    function rgTermReason_OnGridCreated(sender, args) {
                        var browserWinHeight = document.body.clientHeight;
                        var decidedHt;
                        if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                            browserWinHeight = window.innerHeight;
                        }
                        else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        }
                        else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        if ($telerik.findElement($find("<%= rgTermReason.ClientID%>").get_element(), "lnkTermReasonShowFilter").innerHTML == "Show Filter") {
                            decidedHt = browserWinHeight * 0.75;
                        }
                        else {
                            decidedHt = browserWinHeight - 36;
                            decidedHt = decidedHt * 0.69;
                        }
                        if (decidedHt < 50)
                            decidedHt = 50;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (scrollArea != null) {
                            if (decidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 20 + "px";
                                $find("<%= rgTermReason.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgTermReason.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = decidedHt + "px";
                                $find("<%= rgTermReason.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgTermReason.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }

                    function lnkTermReasonClearFilter_OnClientClick(sender, args) {
                        ClearTermReason();
                        return false;
                    }

                    function ClearTermReason() {
                        var rgTermReason = $find("<%= rgTermReason.ClientID%>");
                        var filterRow = $telerik.$(rgTermReason.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "wf_term_reason_code").value = "";
                        $telerik.findElement(filterRow[0], "wf_term_reason_desc").value = "";
                        rgTermReason.get_masterTableView().get_filterExpressions().clear();
                        BindTermReason();
                    }

                    function imgAddNewTermReason_OnClientClick(sender, args) {
                        var rfvCode = document.getElementById($find("<%= rtbCode.ClientID%>").get_id().replace("rtbCode", "rfvCode"));
                        var rfvDesc = document.getElementById($find("<%= rtbDesc.ClientID%>").get_id().replace("rtbDesc", "rfvDesc"));
                        $find("<%= rtbCode.ClientID %>")._textBoxElement.readOnly = false;
                        ValidatorEnable(rfvCode, false);
                        ValidatorEnable(rfvDesc, false);
                        $find("<%= rwTermReason.ClientID %>").show();
                        $find("<%= rwTermReason.ClientID %>").set_title("Add Term Reason");
                        $find("<%= rwTermReason.ClientID %>").set_height(document.getElementById("<%= tblTermReasonGrid.ClientID %>").clientHeight + 60);
                        $find("<%= rtbCode.ClientID %>").focus();
                        mode = "INSERT";
                        return false;
                    }

                    function lnkTermReasonShowFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgTermReason.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgTermReason.ClientID%>").get_element(), "lnkTermReasonClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgTermReason.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgTermReason.ClientID%>").get_element(), "lnkTermReasonClearFilter").style.display = "none";
                            ClearTermReason();
                        }
                        return false;
                    }

                    function imgTermReasonRefresh_OnClientClick(sender, args) {
                        BindTermReason();
                        return false;
                    }

                    function rwTermReason_OnClientClose(sender, args) {
                        mode = "";
                        $find("<%= rtbCode.ClientID %>").set_value("");
                        $find("<%= rtbDesc.ClientID %>").set_value("");
                        return false;
                    }

                    function rbTermReasonCancel_OnClientClicked(sender, args) {
                        document.getElementById("<%= hfTermReasonId.ClientID %>").value = "";
                        $find("<%= rwTermReason.ClientID %>").close();
                    }

                    function rbTermReasonSave_OnClientClicked(sender, args) {
                        var wf_term_reason_id = "";
                        var rfvCode = document.getElementById($find("<%= rtbCode.ClientID%>").get_id().replace("rtbCode", "rfvCode"));
                        var rfvDesc = document.getElementById($find("<%= rtbDesc.ClientID%>").get_id().replace("rtbDesc", "rfvDesc"));
                        if ($find("<%= rtbCode.ClientID %>").get_value() == "" || $find("<%= rtbDesc.ClientID %>").get_value() == "") {
                            ValidatorEnable(rfvCode, true);
                            ValidatorEnable(rfvDesc, true);
                            return false;
                        }
                        else {
                            ValidatorEnable(rfvCode, false);
                            ValidatorEnable(rfvDesc, false);
                            $find("<%= ralpTermReason.ClientID%>").show("<%= tblTermReasonGrid.ClientID%>");
                            if (mode != "INSERT") {
                                wf_term_reason_id = $find("<%=rgTermReason.ClientID %>").get_masterTableView().get_selectedItems(0)[0].get_dataItem().wf_term_reason_id;
                            }
                            PageMethods.TermReasonSave(mode, $find("<%= rtbCode.ClientID %>").get_value().trim(), $find("<%= rtbDesc.ClientID %>").get_value().trim(), wf_term_reason_id, TermReasonSaveSuccess, TermReasonSaveFailure);
                        }
                    }

                    function TermReasonSaveSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= ralpTermReason.ClientID%>").hide("<%= tblTermReasonGrid.ClientID%>");
                            if (mode != "DELETE")
                                document.getElementById("<%= hfTermReasonId.ClientID %>").value = result.split("|")[1];
                            else
                                document.getElementById("<%= hfTermReasonId.ClientID %>").value = "";

                            $find("<%= rwTermReason.ClientID %>").close();
                            BindTermReason();
                        }
                        else {
                            if (result.split("|")[1] == "TERM_REASON_EXISTS") {
                                alert("Term Reason Code already exists. ");
                            }
                            else if (result.split("|")[1] == "CANNOT_DELETE_TERM_REASON") {
                                alert("Term Reason cannot be deleted since it is used.");
                            }
                            else {
                                alert(result.split("|")[1]);
                            }
                            $find("<%= rtbCode.ClientID %>").focus();
                            $find("<%= ralpTermReason.ClientID%>").hide("<%= tblTermReasonGrid.ClientID%>");
                            return false;
                        }
                    }

                    function TermReasonSaveFailure(result) {
                        $find("<%= ralpTermReason.ClientID%>").hide("<%= tblTermReasonGrid.ClientID%>");
                        $find("<%= rwTermReason.ClientID %>").close();
                        alert(result.get_message());
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblTermReason" runat="server">
                <tr>
                    <td valign="top">
                        <telerik:RadGrid ID="rgTermReason" runat="server" AutoGenerateColumns="false" AllowSorting="true" AllowFilteringByColumn="true"
                            PageSize="50" AllowPaging="true" GridLines="None" Width="700px" PagerStyle-AlwaysVisible="true">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnCommand="rgTermReason_OnCommand" OnGridCreated="rgTermReason_OnGridCreated"
                                    OnRowDataBound="rgTermReason_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" AllowSorting="true" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                ClientDataKeyNames=" wf_term_reason_id,wf_term_reason_code,wf_term_reason_desc ">
                                <NoRecordsTemplate>
                                    No records to display
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblTermReason" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px" valign="top">
                                                <asp:ImageButton ID="imgAddNewTermReason" runat="server" ToolTip="Add Term Reason" ImageUrl="~/Picture/AddRecord.gif"
                                                    OnClientClick="return imgAddNewTermReason_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap" valign="top">
                                                <asp:LinkButton ID="lnkAddNewTermReason" runat="server" Text="Add Term Reason" OnClientClick="return imgAddNewTermReason_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                <asp:LinkButton ID="lnkTermReasonClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkTermReasonClearFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                <asp:LinkButton ID="lnkTermReasonShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkTermReasonShowFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                <asp:ImageButton ID="imgTermReasonRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                    OnClientClick="return imgTermReasonRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AddEditCmdClmn">
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn DataField="wf_term_reason_code" HeaderText="Code" UniqueName="wf_term_reason_code" AutoPostBackOnFilter="true"
                                        SortExpression="wf_term_reason_code" FilterControlAltText="Filter wf_term_reason_code column " FilterControlWidth="90%"
                                        CurrentFilterFunction="StartsWith" AllowSorting="true">
                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="wf_term_reason_desc" HeaderText="Description" UniqueName="wf_term_reason_desc" AutoPostBackOnFilter="true"
                                        SortExpression="wf_term_reason_desc" FilterControlWidth="90%" FilterControlAltText="Filter wf_term_reason_desc column"
                                        CurrentFilterFunction="StartsWith" AllowSorting="true">
                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete" UniqueName="Delete">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:HiddenField ID="hfTermReasonId" runat="server" />
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwTermReason" runat="server" Modal="true" VisibleStatusbar="false"
                Behaviors="move,Close" Width="640px" KeepInScreenBounds="true" OnClientClose="rwTermReason_OnClientClose">
                <ContentTemplate>
                    <table id="tblTermReasonGrid" runat="server">
                        <tr>
                            <td valign="top" style="width: 40px">
                                <asp:Label ID="lblCode" runat="server" Text="Code: ">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 120px">
                                <telerik:RadTextBox ID="rtbCode" runat="server" Width="100px" Style="text-transform: uppercase"
                                    TabIndex="1" MaxLength="10">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblManCode" runat="server" Text="*" ForeColor="Red">
                                </asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvCode" runat="server" Display="Dynamic" ControlToValidate="rtbCode"
                                    ErrorMessage="Plese enter Code" ForeColor="Red" ValidationGroup="vgCode"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" style="width: 70px">
                                <asp:Label ID="lblDesc" runat="server" Text="Description: " Width="50px">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 380px">
                                <telerik:RadTextBox ID="rtbDesc" runat="server" Width="350px" Style="text-transform: uppercase"
                                    TabIndex="2" MaxLength="60">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblMandDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                            <asp:RequiredFieldValidator ID="rfvDesc" runat="server" Display="Dynamic" ControlToValidate="rtbDesc"
                                ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgCode"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4" align="center" valign="top">
                                <telerik:RadButton ID="rbTermReasonSave" runat="server" Text="Save" ValidationGroup="vgCode"
                                    text-align="center" AutoPostBack="false" TabIndex="3" ToolTip="Save" Width="70px" OnClientClicked="rbTermReasonSave_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbTermReasonCancel" runat="server" Text="Cancel" ValidationGroup="vgCode"
                                    text-align="center" AutoPostBack="false" TabIndex="4" ToolTip="Cancel" Width="70px" OnClientClicked="rbTermReasonCancel_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>
