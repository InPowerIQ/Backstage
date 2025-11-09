<%@ Page Language="VB" AutoEventWireup="false" CodeFile="VoidAndReissueCheck.aspx.vb" Inherits="PM_VoidAndReissueCheck" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmVoidReissue" runat="server">
        <telerik:RadScriptManager ID="rsmVRCheck" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpVRCheck" runat="server"></telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbVRCheck" runat="server">
            <script type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    $find("<%=rgVRCheck.ClientID%>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgVRCheck.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                    BindEmpty();
                }

                function rgVRCheck_OnGridCreated(sender, args) {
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
                    if ($telerik.findElement($find("<%= rgVRCheck.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight - 250;
                    }
                    else {
                        decidedHt = browserWinHeight - 250;
                    }

                    if (decidedHt < 50)
                        var decidedHt = 50;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgVRCheck.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgVRCheck.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgVRCheck.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgVRCheck.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rgVRCheck_OnCommand(sender, args) {
                    args.set_cancel(true);

                    if (args.get_commandName() == "Filter") {
                        BindCheck();
                    }
                }

                function BindEmpty() {
                    var rgVRCheck = $find("<%=rgVRCheck.ClientID%>").get_masterTableView();
                    rgVRCheck.set_virtualItemCount(0);
                    rgVRCheck.clearSelectedItems();
                    rgVRCheck.set_dataSource(new Array());
                    rgVRCheck.dataBind();
                    rgVRCheck_OnGridCreated($find("<%=rgVRCheck.ClientID%>"), "");
                    $find("<%= ralpVRCheck.ClientID%>").hide("<%= tblVRCheck.ClientID%>");
                }

                function BindCheck() {
                    $find("<%=ralpVRCheck.ClientID%>").show("<%=tblVRCheck.ClientID%>");
                    var rgVRCheck = $find("<%=rgVRCheck.ClientID%>").get_masterTableView();
                    PageMethods.GetCheck(document.getElementById("<%=hfGrpId.ClientID%>").value, document.getElementById("<%=hfHCId.ClientID%>").value,
                        $find("<%=rtbCheckNo.ClientID%>").get_value(), rgVRCheck.get_filterExpressions().toList(),
                        GetCheckSuccess, GetCheckFailure);
                    return false;
                }

                function rbGetCheck_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgVRCheck")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        BindCheck();
                    }
                }

                function GetCheckSuccess(result) {
                    var rgVRCheck = $find("<%=rgVRCheck.ClientID%>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgVRCheck.set_virtualItemCount(result[0].RowCount);
                            rgVRCheck.set_dataSource(result);
                            rgVRCheck.clearSelectedItems();
                            rgVRCheck.dataBind();
                            rgVRCheck_OnGridCreated($find("<%=rgVRCheck.ClientID%>"), "");
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmpty();
                    }
                    $find("<%=ralpVRCheck.ClientID%>").hide("<%=tblVRCheck.ClientID%>");
                    return false;
                }
                function GetCheckFailure(result) {
                    $find("<%=ralpVRCheck.ClientID%>").hide("<%=tblVRCheck.ClientID%>");
                    alert(result.get_message());
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbHealthCenter_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["GrpID"] = document.getElementById("<%=hfGrpId.ClientID%>").value;
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfGrpId.ClientID%>").value = args.get_item().get_attributes().getAttribute("grp_id");
                        document.getElementById("<%=hfHCId.ClientID%>").value = args.get_item().get_attributes().getAttribute("hcID");
                        $find("<%= rcbHealthCenter.ClientID %>").clearSelection();
                        $find("<%= rcbHealthCenter.ClientID %>").get_items().clear();
                        $find("<%= rcbHealthCenter.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("hcID"));
                        $find("<%= rcbHealthCenter.ClientID %>").set_text(sender.get_selectedItem().get_attributes().getAttribute("hcName"));
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_selectedItem() == null) {
                        document.getElementById("<%=hfGrpId.ClientID%>").value = "";
                        $find("<%= rcbHealthCenter.ClientID %>").clearSelection();
                        BindEmpty();
                    }
                }

                function rcbHealthCenter_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%=hfHCId.ClientID%>").value = sender.get_value();
                }

                function imgRefresh_OnClientClick(sender, args) {
                    BindCheck();
                    return false;
                }

                function rbCancel_OnClientClicked(sender, args) {
                    BindCheck();
                }

                function rbVoidReissue_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgReason") && $find("<%=rgVRCheck.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Check");
                        Page_BlockSubmit = false;
                    }
                    else if (!Page_ClientValidate("vgReason")) {
                        Page_BlockSubmit = false;
                    }
                    else if ($find("<%=rgVRCheck.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Check");
                    }
                    else {
                        var rgVRCheck = $find("<%=rgVRCheck.ClientID%>").get_masterTableView();
                        var reason = $find("<%=rtbReason.ClientID%>").get_value();
                        $find("<%=ralpVRCheck.ClientID%>").show("<%=tblVRCheck.ClientID%>");
                        PageMethods.chkReissue(rgVRCheck.get_selectedItems()[0].getDataKeyValue("chk_reg_id"), rgVRCheck.get_selectedItems()[0].getDataKeyValue("pm_inv_id"), reason, getReissueSuccess, getReissueFailure);
                    }
                    return false;
                }

                function getReissueSuccess(result) {
                    if (result.split("|")[0] != "SUCCESS") {
                        alert(result.split("|")[0]);
                    }
                    else {
                        if (result.split("|")[1] != "") {
                            var batchNo = result.split("|")[1];
                            alert("Check voided and reissued in Check Batch # " + batchNo);
                            $find("<%=rtbReason.ClientID%>").clear();
                            BindCheck();
                        }
                        else
                            alert(result.split("|")[0]);
                    }
                    $find("<%=ralpVRCheck.ClientID%>").hide("<%=tblVRCheck.ClientID%>");
                    return false;
                }

                function getReissueFailure(result) {
                    alert(result.split("|")[0]);
                }

                function lnkShowHideFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%=rgVRCheck.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgVRCheck.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%=rgVRCheck.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgVRCheck.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                    }
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender, args) {
                    var rgVRCheck = $find("<%=rgVRCheck.ClientID%>");
                    var filterRow = $telerik.$(rgVRCheck.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "invoice_num").value = "";
                    $telerik.findElement(filterRow[0], "invoice_date").value = "";
                    $telerik.findElement(filterRow[0], "invoice_amount").value = "";
                    $telerik.findElement(filterRow[0], "chk_number").value = "";
                    $telerik.findElement(filterRow[0], "amount_chk").value = "";
                    $telerik.findElement(filterRow[0], "chk_status").value = "";
                    $telerik.findElement(filterRow[0], "hc_name").value = "";
                    $telerik.findElement(filterRow[0], "name").value = "";
                    rgVRCheck.get_masterTableView().get_filterExpressions().clear();
                    BindCheck();
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblVRCheck" runat="server" style="width: 100%">
                <tr>
                    <td style="vertical-align: top; width: 50px">
                        <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                    </td>
                    <td style="vertical-align: top; width: 270px">
                        <telerik:RadComboBox ID="rcbGroup" runat="server" Width="250px" Filter="Contains" ChangeTextOnKeyBoardNavigation="true"
                            HighlightTemplatedItems="true" MarkFirstMatch="true" EnableLoadOnDemand="true" AutoPostBack="false" DropDownWidth="620px"
                            AppendDataBoundItems="true" DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                            OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" TabIndex="1" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                            OnClientKeyPressing="OnClientKeyPressing">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 80px; text-align: left">
                                            <asp:Label ID="lblGrpNum" runat="server" Text="Group #"></asp:Label>
                                        </td>
                                        <td style="text-align: left; width: 250px;">
                                            <asp:Label ID="lblGrpName" runat="server" Text="Group Name">
                                            </asp:Label>
                                        </td>
                                        <td style="text-align: left; width: 250px;">
                                            <asp:Label ID="lblHCName" runat="server" Text="Health Center">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 80px;">
                                                    #= Text #
                                                </td>
                                                <td align="left" valign="top" style="width: 250px; white-space: normal;">
                                                    #= Attributes.grpName #
                                                </td>
                                                <td align="left" valign="top" style="width: 280px; white-space: normal;">
                                                    #= Attributes.hcName #
                                                </td>
                                            </tr>
                                        </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="VoidAndReissueCheck.aspx" Method="BindGroups"></WebServiceSettings>
                        </telerik:RadComboBox>
                        <asp:Label ID="lblValGrp" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvGroup" runat="server" ControlToValidate="rcbGroup" ErrorMessage="Please select Group"
                            Display="Dynamic" ValidationGroup="vgVRCheck" Font-Bold="false" Font-Size="8pt" Font-Names="Verdana" ForeColor="Red"></asp:RequiredFieldValidator>
                    </td>
                    <td style="vertical-align: top; width: 80px">
                        <asp:Label ID="lblHealthCenter" runat="server" Text="Health Center"></asp:Label>
                    </td>
                    <td style="vertical-align: top; width: 270px">
                        <telerik:RadComboBox ID="rcbHealthCenter" runat="server" Width="250px" AutoPostBack="false"
                            EnableLoadOnDemand="true" AppendDataBoundItems="true" DataTextField="hc_name" DataValueField="hc_id"
                            OnClientItemsRequesting="rcbHealthCenter_OnClientItemsRequesting"
                            OnClientSelectedIndexChanged="rcbHealthCenter_OnClientSelectedIndexChanged" TabIndex="2">
                            <WebServiceSettings Path="VoidAndReissueCheck.aspx" Method="BindHealthCenter"></WebServiceSettings>
                        </telerik:RadComboBox>
                        <asp:Label ID="lblVHealthCenter" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvHealthCenter" runat="server" ControlToValidate="rcbHealthCenter" ErrorMessage="Please select Health Center"
                            Display="Dynamic" ValidationGroup="vgVRCheck" Font-Bold="false" Font-Size="8pt" Font-Names="Verdana" ForeColor="Red"></asp:RequiredFieldValidator>
                    </td>
                    <td style="vertical-align: top; width: 60px">
                        <asp:Label ID="lblCheckNo" runat="server" Text="Check #"></asp:Label>
                    </td>
                    <td style="vertical-align: top; width: 110px">
                        <telerik:RadNumericTextBox ID="rtbCheckNo" runat="server" MaxLength="20" NumberFormat-DecimalDigits="0"
                            NumberFormat-GroupSeparator="" TabIndex="3">
                        </telerik:RadNumericTextBox>
                    </td>
                    <td style="vertical-align: top; padding-left: 30px">
                        <telerik:RadButton ID="rbGetCheck" runat="server" Text="Get Check" OnClientClicked="rbGetCheck_OnClientClicked" AutoPostBack="false" TabIndex="4"></telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td style="vertical-align: top; padding-top: 10px" colspan="7">
                        <telerik:RadGrid ID="rgVRCheck" runat="server" AutoGenerateColumns="false" AllowFilteringByColumn="true" TabIndex="6">
                            <ClientSettings>
                                <ClientEvents OnGridCreated="rgVRCheck_OnGridCreated" OnCommand="rgVRCheck_OnCommand" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="pm_inv_id,invoice_date,invoice_amount,chk_number,amount_chk,chk_status,hc_name,name, chk_reg_id"
                                CommandItemDisplay="Top" DataKeyNames="pm_inv_id,chk_reg_id">
                                <NoRecordsTemplate>
                                    No records to display
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td align="right" style="white-space: nowrap">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="65px" style="white-space: nowrap">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick (this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridClientSelectColumn UniqueName="selColumn" CommandName="RowClick">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" Wrap="false" />
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn HeaderText="Invoice Ref#" UniqueName="invoice_num" DataField="pm_inv_id"
                                        FilterControlAltText="Filter pm_inv_id column" FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="20px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="20px" VerticalAlign="Top" HorizontalAlign="Right" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Invoice Date" UniqueName="invoice_date" DataField="invoice_date"
                                        DataType="System.DateTime" FilterControlAltText="Filter invoice_date column" FilterControlWidth="75%"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="40px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="40px" VerticalAlign="Top" HorizontalAlign="Center" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Invoice Amount" UniqueName="invoice_amount" DataField="invoice_amount"
                                        FilterControlAltText="Filter invoice_amount column" FilterControlWidth="75%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="50px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="50px" VerticalAlign="Top" HorizontalAlign="Right" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Check #" UniqueName="chk_number" DataField="chk_number"
                                        FilterControlAltText="Filter chk_number column" FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="20px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="20px" VerticalAlign="Top" HorizontalAlign="Right" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Check Amount" UniqueName="amount_chk" DataField="amount_chk"
                                        FilterControlAltText="Filter amount_chk column" FilterControlWidth="75%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="50px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="50px" VerticalAlign="Top" HorizontalAlign="Right" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Check Status" UniqueName="chk_status" DataField="chk_status"
                                        FilterControlAltText="Filter chk_status column" FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="50px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="50px" VerticalAlign="Top" HorizontalAlign="Left" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Health Center" UniqueName="hc_name" DataField="hc_name"
                                        FilterControlAltText="Filter hc_name column" FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="100px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Left" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Group Name" UniqueName="name" DataField="name"
                                        FilterControlAltText="Filter name column" FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="100px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                        <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Left" />
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
            <table id="tblReason" runat="server">
                <tr>
                    <td style="vertical-align: top; width: 50px">
                        <asp:Label ID="lblReason" runat="server" Text="Reason"></asp:Label>
                    </td>
                    <td style="vertical-align: top">
                        <telerik:RadTextBox ID="rtbReason" runat="server" Width="550px" MaxLength="80" TabIndex="7"></telerik:RadTextBox>
                        <asp:Label ID="lblVReason" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvReason" runat="server" ControlToValidate="rtbReason" ErrorMessage="<br/>Please enter a Reason"
                            Display="Dynamic" ValidationGroup="vgReason" Font-Bold="false" Font-Size="8pt" Font-Names="Verdana" ForeColor="Red"></asp:RequiredFieldValidator>
                    </td>
                    <td style="vertical-align: top; padding-left: 50px" align="center">
                        <telerik:RadButton ID="rbVoidReissue" runat="server" Text="Void and Reissue Check" AutoPostBack="false"
                            OnClientClicked="rbVoidReissue_OnClientClicked" TabIndex="8">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel"
                            OnClientClicked="rbCancel_OnClientClicked" AutoPostBack="false" TabIndex="9">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfGrpId" runat="server" />
            <asp:HiddenField ID="hfHCId" runat="server" />
        </div>
    </form>
</body>
</html>
