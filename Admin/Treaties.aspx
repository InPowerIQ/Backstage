<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Treaties.aspx.vb" Inherits="Admin_Treaties" %>

<%--<%@ Register Src="~/Tools/ucAttachment.ascx" TagName="ucAttachment" TagPrefix="uc" %>--%>
<%@ Register Src ="~/Tools/ucClientAttachments.ascx" TagName ="ucClientAttachments" TagPrefix ="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
   <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmTreaties" runat="server">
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
        <telerik:RadScriptBlock ID="rbScriptblck" runat="server">
            <script language="javascript" type="text/javascript">

                var MasterMenuCommandName, ComboBoxPtyNum, PtyId, txt, desc

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                }
                function rgTreaties_OnCommand(sender, args) {
                    MasterMenuCommandName = args.get_commandName()
                    if (MasterMenuCommandName == "Edit") {
                        var masterTableView = sender.get_masterTableView();
                        var item = masterTableView.get_dataItems()[args.get_commandArgument()];
                        PtyId = item.getDataKeyValue("PTY_ID");
                    }
                }


                function rtbDescription_OnValueChanged(sender, args) {
                    txt = args.get_newValue();
                    desc = txt.substring(0, 3);
                }


                function rcbBankCC_OnClientDropDownOpening(sender, args) {
                  //  if (desc != 'IHC') {
                    //    args.set_cancel(true);
                      //  alert("");
                   // }

                }


                var selectedResValue;
                function rcbPty_OnClientItemsRequesting(sender, args) {
                    args.get_context()["Text"] = sender.get_text();
                }


                function rcbPty_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfPty.ClientID %>").value = sender.get_value();

                }

                function rgTiers_OnGridCreated(sender, args) {
                    var scrollarea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (150 > dataHeight) {
                        scrollarea.style.height = dataHeight + 5 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollarea.style.height = "150px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("rgTiers").get_masterTableView().get_selectedItems().length > 0) {
                        scrollarea.scrollTop = $find("rgTiers").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    rgTiers_OnGridCreated($find("<%= rgTiers.ClientID%>"), ' ');
                }
                function rgPercentage_OnGridCreated(sender, args) {
                    var scrollarea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (150 > dataHeight) {
                        scrollarea.style.height = dataHeight + 5 + "px";
                    }
                    else {
                        scrollarea.style.height = "150px";
                    }
                    if ($find("rgPercentage").get_masterTableView().get_selectedItems().length > 0) {
                        scrollarea.scrollTop = $find("rgPercentage").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    rgPercentage_OnGridCreated($find("<%= rgPercentage.ClientID%>"), ' ');
                }

                function rgTieredFees_OnGridCreated(sender, args) {
                    var scrollarea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (300 > dataHeight) {
                        scrollarea.style.height = dataHeight + 5 + "px";
                    }
                    else {
                        scrollarea.style.height = "300px";
                    }
                    if ($find("rgTieredFees").get_masterTableView().get_selectedItems().length > 0) {
                        scrollarea.scrollTop = $find("rgTieredFees").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    rgTieredFees_OnGridCreated($find("<%= rgTieredFees.ClientID%>"), ' ');

                }

                function rgTreaties_OnCommand(sender, args) {
                    var TRY_ID = rgTreaties.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("TRY_ID");
                }

                function imgAttachment_OnClientClick() {
                    if ($find("<%=rgTreaties.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
//                        document.getElementById("<=ucAttachment.ClientID %>_hfTryId").value = document.getElementById("<%= hfTryId.ClientID %>").value
//                        document.getElementById("<=ucAttachment.ClientID %>_hfCurrentContextAttchmtId").value = "TRY_ID";
//                        document.getElementById("<=ucAttachment.ClientID %>_hfShowHierarchy").value = "N";
//                        document.getElementById("<=btnAttach.ClientID %>").click();

                        document.getElementById("<%= ucClientAttachments.ClientID %>_hfTryId").value = document.getElementById("<%= hfTryId.ClientID %>").value
                        document.getElementById("<%= ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "TRY_ID";
                        document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                    } else {
                        alert("Please select a Treaty or Save if this is a new Treaty");
                    }
                    return false;
                }
                function imgbtnFind_OnClientClick() {
                    var grid = $find("<%= rgFind.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");

                    var txtDescription = $telerik.findElement(filterRow[0], "Description")
                    txtDescription.value = "";
                    var txtEffDate = $telerik.findElement(filterRow[0], "EffDate")
                    txtEffDate.value = "";
                    var txtTermDate = $telerik.findElement(filterRow[0], "TermDate")
                    txtTermDate.value = "";
                    EmptyGrid();
                    $find("<%= rwFind.ClientID %>").show();
                    return false;
                }

                function EmptyGrid() {
                    var rgFind = $find("<%= rgFind.ClientID %>").get_masterTableView();
                    rgFind.clearSelectedItems();
                    rgFind.set_virtualItemCount(0);
                    rgFind.set_dataSource(new Array());
                    rgFind.dataBind();
                    $find("<%= rgFind.ClientID %>").get_masterTableView().get_filterExpressions().clear();
                    $find("<%= rgFind.ClientID %>").get_element().style.height = "100" + "px";
                    $find("<%= rgFind.ClientID %>").repaint();
                    $find("<%= rwFind.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");

                }

                function rgFind_OnRowSelected(sender, args) {
                    document.getElementById("<%= hftryid.ClientID %>").value = $find("<%= rgFind.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("TrtyId");
                    $find("<%= rgTreaties.ClientID %>").get_masterTableView().rebind();
                    $find("<%= rwFind.ClientID %>").close();
                }

                function rgFind_OnCommand(sender, args) {
                    args.set_cancel(true);

                    var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
                    var txtDescription = $telerik.findElement(filterRow[0], "Description")
                    var txtEffDate = $telerik.findElement(filterRow[0], "EffDate")
                    var txtTermDate = $telerik.findElement(filterRow[0], "TermDate")

                    if (txtDescription.value == "" && txtEffDate.value == "" && txtTermDate.value == "")
                        EmptyGrid();
                    else
                        BindGrpGrid();
                }

                function BindGrpGrid() {
                    var sortExpressions = $find("<%= rgFind.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterExpressions = $find("<%= rgFind.ClientID %>").get_masterTableView().get_filterExpressions();

                    sortExpressionsAsSQL = sortExpressions.toString();
                    filterExpressionsAsSQL = filterExpressions.toString();

                    for (var i = 0; i < $find("<%=rgFind.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
                        $find("<%=rgFind.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
                    }
                    $find("<%= ralpFindTreaty.ClientID %>").show("<%= rgFind.ClientID %>")
                    var masterTableView = $find("<%= rgFind.ClientID %>").get_masterTableView();
                    wsBackStage.GetTreatyList(sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetTreatiesSuccess, GetTreatyFailure);
                    return false;
                }

                function GetTreatiesSuccess(TreatyList) {
                    var rgFind = $find("<%= rgFind.ClientID %>").get_masterTableView();
                    if (TreatyList.length > 0) {
                        if (TreatyList[0].ErrMsg == "SUCCESS") {
                            rgFind.clearSelectedItems();
                            rgFind.set_virtualItemCount(TreatyList[0].RowCount);
                            rgFind.set_dataSource(TreatyList)
                            rgFind.dataBind();

                            //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                            var grid = $find("<%= rgFind.ClientID %>");
                            var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                            for (var i = 0; i < altRow.length; i++) {
                                altRow[i].style.background = "#E0E0E0";
                            }

                            if ($find("<%= rgFind.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {
                                var Height = $find("<%= rgFind.ClientID %>").get_masterTableView().get_element().clientHeight + 55;
                                $find("<%= rgFind.ClientID %>").get_element().style.height = Height + "px";
                                $find("<%= rgFind.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgFind.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {

                                $find("<%= rgFind.ClientID %>").get_element().style.height = "400" + "px";
                                $find("<%= rgFind.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgFind.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {

                                $find("<%= rgFind.ClientID %>").get_element().style.height = $find("<%= rgFind.ClientID %>").get_masterTableView().get_element().clientHeight + 70 + "px";
                                $find("<%= rgFind.ClientID %>").repaint();
                            }
                        }
                        else {
                            alert(TreatyList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }

                    $find("<%= rwFind.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");
                    $find("<%= rwFind.ClientID %>").set_width(document.getElementById("<%= rgFind.ClientID %>").clientWidth + 30 + "px");
                    $find("<%= ralpFindTreaty.ClientID %>").hide("<%= rgFind.ClientID %>");
                }

                function GetTreatyFailure(result) {
                    alert(result.get_message());
                }

                function AddNewButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfTryId.ClientID %>").value == "") {
                        alert("Please select Treaties");
                        return false;
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                         
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpTreaties" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampTreaties" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblTreaties">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTreaties" LoadingPanelID="ralpTreaties" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
          <%--  <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnAttach">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTreaties" LoadingPanelID="ralpTreaties" />
                        <telerik:AjaxUpdatedControl ControlID="divAttach" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>--%>
           <%-- <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachments">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachments" LoadingPanelID="ralpTreaties" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>--%>
            <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpTreaties" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblFind">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblFind" LoadingPanelID="ralpTreaties" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table width="100%" id="tblTreaties" runat="server" style="table-layout: fixed;">
            <tr>
                <td width="100%" valign="top">
                    <table width="100%">
                        <tr>
                            <td align="center" width="2%" valign="middle">
                                <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    Height="20px" Width="20px" OnClientClick="return imgbtnFind_OnClientClick(this)" />
                            </td>
                            <td align="center" width="2%" valign="middle">
                                <asp:ImageButton ID="imgAttachment" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                    Height="20px" Width="20px" OnClientClick="return imgAttachment_OnClientClick(this)" />
                            </td>
                            <td width="90%" align="center">
                                <telerik:RadGrid ID="rgTreaties" runat="server" CellSpacing="0" DataSourceID="edsTreaties"
                                    GridLines="None" AllowPaging="True" PageSize="1" Width="100%" AllowAutomaticDeletes="True"
                                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="True">
                                    <ValidationSettings CommandsToValidate="PerformInsert,Update" ValidationGroup="vgTreaties"
                                        EnableValidation="true" />
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="TRY_ID" DataSourceID="edsTreaties"
                                        CommandItemDisplay="Top" EditMode="InPlace">
                                        <CommandItemSettings AddNewRecordText="Add Treaties" />
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditCommandColumn column"
                                                UniqueName="TreatiesEdit">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'>
                                                        <ClientEvents OnValueChanged="rtbDescription_OnValueChanged" />
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblDescImp" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvDesc" runat="server" Text="Please enter Description"
                                                        SkinID="clserror" ValidationGroup="vgTreaties" ControlToValidate="rtbDescription"
                                                        ForeColor="Red" Display="Dynamic"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Left" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PARTIES.PTY_NUM" FilterControlAltText="Filter PARTIES.PTY_NUM column"
                                                HeaderText="Carriers" SortExpression="PARTIES.PTY_NUM" FilterControlWidth="70%"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" UniqueName="PARTIES.PTY_NUM">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbPty" runat="server" DropDownWidth="180px" EmptyMessage="Select"
                                                        ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" DataTextField="PTY_NUM"
                                                        DataValueField="PTY_ID" SelectedValue='<%# Bind("PTY_ID") %>' Filter="StartsWith"
                                                        OnClientKeyPressing="OnClientKeyPressing" DataSourceID="edsParties" MarkFirstMatch="true"
                                                        OnClientSelectedIndexChanged="rcbPty_OnClientSelectedIndexChanged" Width="80%"
                                                        Height="200px">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrPartyNum" runat="server" Text="Party Num"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;">
                                                                        <asp:Label ID="lblPartyNum" runat="server" SkinID="NoBold" Text='<%# Eval("PTY_NUM") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblPtyImp" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvPtyNum" runat="server" Text="Please select Carrier"
                                                        ForeColor="Red" SkinID="clserror" ValidationGroup="vgTreaties" ControlToValidate="rcbPty"
                                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblPartyNum" runat="server" Text='<%#Eval("PARTIES.PTY_NUM")%>' SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPartyNum" runat="server" Text='<%#Eval("PARTIES.PTY_NUM")%>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Left" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                                FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                                                UniqueName="EFFECTIVE_DATE">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpTrtyEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>'
                                                        Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000"
                                                        DateInput-DateFormat="MM-dd-yyyy">
                                                        <DateInput ID="diEffDate" runat="server" TabIndex="3">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblEffImp" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" Text="Please enter Eff Date"
                                                        SkinID="clserror" ValidationGroup="vgTreaties" ControlToValidate="rdpTrtyEffDate"
                                                        ForeColor="Red" Display="Dynamic"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Center" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                                FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                                SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpTrtyTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE")%>'
                                                        Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000"
                                                        DateInput-DateFormat="MM-dd-yyyy">
                                                        <DateInput ID="diTermDate" runat="server" TabIndex="4">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblTermImp" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvTermDate" runat="server" Text="Please enter Term Date"
                                                        SkinID="clserror" ValidationGroup="vgTreaties" ControlToValidate="rdpTrtyTermDate"
                                                        ForeColor="Red" Display="Dynamic"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="BNK_ACC_CODE" FilterControlAltText="Filter BNK_ACC_CODE column"
                                                HeaderText="Bank Account" SortExpression="BNK_ACC_CODE" UniqueName="BNK_ACC_CODE">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbBankAcc" runat="server" DataSourceID="edsBankAcc" DataTextField="BNK_ACC_CODE"
                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                                        Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" DataValueField="BNK_ACC_ID"
                                                        SelectedValue='<%# Bind("BNK_ACC_ID") %>' DropDownWidth="500px" Width="80%" EmptyMessage="Select">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrBankAcc" runat="server" Text="Bank Account"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 110px;" align="left">
                                                                        <asp:Label ID="lblHdrAccNum" runat="server" Text="Account Num"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="left">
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
                                                                    <td style="width: 100px;">
                                                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblBankAcc" runat="server" Text='<%#Eval("BANK_ACCOUNTS.BNK_ACC_CODE")%>'
                                                        SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblBankAcc" runat="server" Text='<%#Eval("BANK_ACCOUNTS.BNK_ACC_CODE")%>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Left" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="BNK_ACC_CODE" FilterControlAltText="Filter BNK_ACC_CODE column"
                                                HeaderText="Credit Card" SortExpression="BNK_ACC_CODE" UniqueName="BNK_ACC_CODE">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbBankCC" runat="server" DataSourceID="edsBankCC" DataTextField="BNK_ACC_CODE"
                                                        OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                        HighlightTemplatedItems="true" Filter="StartsWith" DataValueField="BNK_ACC_ID"
                                                        SelectedValue='<%# Bind("CC_BNK_ACC_ID") %>' MarkFirstMatch="true" OnClientDropDownOpening="rcbBankCC_OnClientDropDownOpening"
                                                        EmptyMessage="Select" Width="80%" Height="200px" DropDownWidth="600px">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrBankAccount" runat="server" Text="Bank Account"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrType" runat="server" Text="Type"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrbankName" runat="server" Text="Bank Name"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrNameOnCard" runat="server" Text="Name On Card"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrExpiryDate" runat="server" Text="Expiry Date"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;">
                                                                        <asp:Label ID="lblBankAccount" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_CODE") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;">
                                                                        <asp:Label ID="lblType" runat="server" SkinID="NoBold" Text='<%# Eval("CC_TYPE") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;">
                                                                        <asp:Label ID="lblHdrbankName" runat="server" SkinID="NoBold" Text='<%# Eval("BNK_ACC_NAME") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;">
                                                                        <asp:Label ID="lblHdrNameOnCard" runat="server" SkinID="NoBold" Text='<%# Eval("CC_NAME_ON_CARD") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;">
                                                                        <asp:Label ID="lblHdrExpiryDate" runat="server" SkinID="NoBold" Text='<%# Eval("CC_EXPIRY_DATE") %>'></asp:Label>
                                                                    </td>
                                                                    <td style="display: none;">
                                                                        <asp:Label ID="hfPty" runat="server" Text='<%# Eval("BNK_ACC_ID") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblCCNum" runat="server" Text='<%# Eval("BANK_ACCOUNTS1.BNK_ACC_CODE")%>'
                                                        SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCCNum" runat="server" Text='<%# Eval("BANK_ACCOUNTS1.BNK_ACC_CODE")%>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Left" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Treaties - {0}?"
                                                ConfirmTextFields="DESCRIPTION" FilterControlAltText="Filter column column" UniqueName="TreatiesDelete">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="False" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsParties" runat="server" ConnectionString="name=TreatiesEntities"
                                    DefaultContainerName="TreatiesEntities" EnableDelete="True" EnableFlattening="False"
                                    OrderBy="it.PTY_NUM" EnableInsert="True" EnableUpdate="True" EntitySetName="PARTIES"
                                    Where="EXISTS(SELECT 1 FROM party_usages AS pu, party_types AS pt WHERE pu.pty_id = it.pty_id AND pt.pty_typ_id = pu.pty_typ_id AND pt.pty_typ_code = 'CAR')">
                                </asp:EntityDataSource>
                                <asp:EntityDataSource ID="edsBankAcc" runat="server" ConnectionString="name=TreatiesEntities"
                                    DefaultContainerName="TreatiesEntities" EnableDelete="True" EnableFlattening="False"
                                    EnableInsert="True" EnableUpdate="True" EntitySetName="BANK_ACCOUNTS">
                                </asp:EntityDataSource>
                                <asp:EntityDataSource ID="edsBankCC" runat="server" ConnectionString="name=TreatiesEntities"
                                    DefaultContainerName="TreatiesEntities" EnableDelete="True" EnableFlattening="False"
                                    EnableInsert="True" EnableUpdate="True" EntitySetName="BANK_ACCOUNTS" Where="it.ACCOUNT_TYPE = 'CREDITCARD'">
                                </asp:EntityDataSource>
                                <asp:EntityDataSource ID="edsTreaties" runat="server" ConnectionString="name=TreatiesEntities"
                                    DefaultContainerName="TreatiesEntities" EnableDelete="True" EnableFlattening="False"
                                    EnableInsert="True" EnableUpdate="True" EntitySetName="TREATIES" Include="BANK_ACCOUNTS,BANK_ACCOUNTS1,PARTIES">
                                    <InsertParameters>
                                        <asp:Parameter Name="TIER_AMT_QRY_FCT" DbType="String" DefaultValue="NONE" />
                                        <asp:Parameter Name="TIER_AMT_UPD_FCT" DbType="String" DefaultValue="NONE" />
                                        <asp:ControlParameter ControlID="hfPty" Name="PTY_ID" DefaultValue="0" PropertyName="Value"
                                            DbType="Int32" />
                                    </InsertParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td width="45%" valign="top">
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblTieredFees" runat="server" Text="Tiered Fees" Height="20px"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgTieredFees" runat="server" CellSpacing="0" DataSourceID="edsTreatyFeeTypes"
                                                GridLines="None" Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                AllowAutomaticUpdates="True">
                                                <ValidationSettings CommandsToValidate="PerformInsert,Update" EnableValidation="true"
                                                    ValidationGroup="vgTieredFee" />
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <ClientEvents OnGridCreated="rgTieredFees_OnGridCreated" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="TRY_FEE_ID,TRY_ID" CommandItemDisplay="Top"
                                                    DataSourceID="edsTreatyFeeTypes" EditMode="InPlace">
                                                    <CommandItemSettings AddNewRecordText="Add New Tiered Fees" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td>
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Tiered Fees" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                                        CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkAddTierdFee" runat="server" Text="Add Tiered Fees" CommandName="InitInsert"
                                                                        ToolTip="Add Tiered Fees" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                                        SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                        CommandName="ShowFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditCommandColumn column"
                                                            UniqueName="TreatiesFeeEdit" Visible="false">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Fee Types" UniqueName="FEE_CODE">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbFeeCode" runat="server" DataSourceID="edsFeeType" EmptyMessage="Select"
                                                                    MarkFirstMatch="true" Filter="StartsWith" DataTextField="FEE_CODE" DataValueField="FEE_TYP_ID"
                                                                    SelectedValue='<%# Bind("FEE_TYP_ID") %>'>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblFeeImp" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvFeeCode" runat="server" Text="Please select Fee Types"
                                                                    ForeColor="Red" SkinID="clserror" ValidationGroup="vgTieredFee" ControlToValidate="rcbFeeCode"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblFeeCode" runat="server" Text='<%# Eval("FEE_TYPES.FEE_CODE") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle Width="85%" />
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="85%" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                    <EditFormSettings>
                                                        <EditColumn FilterControlAltText="Filter EditCommandColumn column" UniqueName="TreatiesFeeEdit">
                                                        </EditColumn>
                                                    </EditFormSettings>
                                                </MasterTableView>
                                                <FilterMenu EnableImageSprites="False">
                                                    <WebServiceSettings>
                                                        <ODataSettings InitialContainerName="">
                                                        </ODataSettings>
                                                    </WebServiceSettings>
                                                </FilterMenu>
                                                <HeaderContextMenu CssClass="GridContextMenu GridContextMenu_Default">
                                                    <WebServiceSettings>
                                                        <ODataSettings InitialContainerName="">
                                                        </ODataSettings>
                                                    </WebServiceSettings>
                                                </HeaderContextMenu>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsTreaties1" runat="server" ConnectionString="name=TreatiesEntities"
                                                DefaultContainerName="TreatiesEntities" EnableDelete="True" EnableFlattening="False"
                                                EnableInsert="True" EnableUpdate="True" EntitySetName="TREATIES">
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsTreatyFeeTypes" runat="server" ConnectionString="name=TreatiesEntities"
                                                DefaultContainerName="TreatiesEntities" EnableDelete="True" EnableFlattening="False"
                                                EnableInsert="True" EnableUpdate="True" EntitySetName="TREATY_FEE_TYPES" Include="FEE_TYPES"
                                                Where="it.TRY_ID=@TRY_ID" OrderBy="it.FEE_TYPES.FEE_CODE">
                                                <WhereParameters>
                                                    <asp:ControlParameter ControlID="rgTreaties" DbType="Int32" Name="TRY_ID" PropertyName="SelectedValue" />
                                                </WhereParameters>
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="rgTreaties" DbType="Int32" Name="TRY_ID" PropertyName="SelectedValue" />
                                                </InsertParameters>
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsFeeType" runat="server" ConnectionString="name=TreatiesEntities"
                                                DefaultContainerName="TreatiesEntities" EnableDelete="True" EnableFlattening="False"
                                                EnableInsert="True" EnableUpdate="True" EntitySetName="FEE_TYPES">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td width="55%" valign="top">
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblTiers" runat="server" Text="Tiers" Height="20px"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <telerik:RadGrid ID="rgTiers" runat="server" CellSpacing="0" DataSourceID="edsTreatiesTiers"
                                                GridLines="None" Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                AllowAutomaticUpdates="True">
                                                <ValidationSettings CommandsToValidate="PerformInsert,Update" EnableValidation="true"
                                                    ValidationGroup="vgTier" />
                                                <ClientSettings EnablePostBackOnRowClick ="true">
                                                    <ClientEvents OnGridCreated="rgTiers_OnGridCreated" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="TRY_TIR_ID,TRY_ID" DataSourceID="edsTreatiesTiers"
                                                    CommandItemDisplay="Top" EditMode="InPlace">
                                                    <CommandItemSettings ExportToPdfText="Export to PDF" AddNewRecordText="Add New Tiers">
                                                    </CommandItemSettings>
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td>
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Tiers" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                                        CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkAddTiers" runat="server" Text="Add Tiers" CommandName="InitInsert"
                                                                        ToolTip="Add Tiers" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                                        SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                        CommandName="ShowFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditCommandColumn column"
                                                            UniqueName="TiersEdit">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="TIER_FROM_AMOUNT" DataType="System.Decimal"
                                                            FilterControlAltText="Filter TIER_FROM_AMOUNT column" HeaderText="From Amt" SortExpression="TIER_FROM_AMOUNT"
                                                            UniqueName="TIER_FROM_AMOUNT">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbTierFrmAmt" runat="server" NumberFormat-AllowRounding="true"
                                                                    Type="Currency" NumberFormat-GroupSeparator="," Text='<%# Bind("TIER_FROM_AMOUNT") %>'>
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblTierImp" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvFromAmt" runat="server" Text="Please enter From Amt"
                                                                    ForeColor="Red" SkinID="clserror" ValidationGroup="vgTier" ControlToValidate="rntbTierFrmAmt"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTierFromAmt" runat="server" Text='<%# String.Format("{0:n2}",Eval("TIER_FROM_AMOUNT")) %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="TIER_TO_AMOUNT" DataType="System.Decimal"
                                                            FilterControlAltText="Filter TIER_TO_AMOUNT column" HeaderText="To Amt" SortExpression="TIER_TO_AMOUNT"
                                                            UniqueName="TIER_TO_AMOUNT">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbTierToAmt" runat="server" NumberFormat-AllowRounding="true"
                                                                    Type="Currency" NumberFormat-GroupSeparator="," Text='<%# Bind("TIER_TO_AMOUNT") %>'>
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblTierToImp" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvToAmt" runat="server" Text="Please enter To Amt"
                                                                    ForeColor="Red" SkinID="clserror" ValidationGroup="vgTier" ControlToValidate="rntbTierToAmt"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTierToAmt" runat="server" Text='<%# String.Format("{0:n2}",Eval("TIER_TO_AMOUNT")) %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="150px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmText="Are you sure want to delete?"
                                                            FilterControlAltText="Filter column column" UniqueName="TiersDelete">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="False" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                    <EditFormSettings>
                                                        <EditColumn FilterControlAltText="Filter EditCommandColumn column" UniqueName="TiersEdit">
                                                        </EditColumn>
                                                    </EditFormSettings>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsTreatiesTiers" runat="server" ConnectionString="name=TreatiesEntities"
                                                DefaultContainerName="TreatiesEntities" EnableDelete="True" EnableFlattening="False"
                                                EnableInsert="True" EnableUpdate="True" EntitySetName="TREATY_TIERS" Where="it.TRY_ID=@TRY_ID">
                                                <WhereParameters>
                                                    <asp:ControlParameter ControlID="rgTreaties" DbType="Int32" Name="TRY_ID" PropertyName="SelectedValue" />
                                                </WhereParameters>
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="rgTreaties" DbType="Int32" Name="TRY_ID" PropertyName="SelectedValue" />
                                                </InsertParameters>
                                            </asp:EntityDataSource>
                                            <br />
                                            <asp:Label ID="lblPercentages" runat="server" Text="Percentages" Height="20px"></asp:Label>
                                            <telerik:RadGrid ID="rgPercentage" runat="server" CellSpacing="0" DataSourceID="edsTreatyDetails"
                                                GridLines="None" Width="100%" AllowMultiRowSelection="False" AllowAutomaticDeletes="True"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True">
                                                <ValidationSettings CommandsToValidate="PerformInsert , Update" EnableModelValidation="true"
                                                    EnableValidation="true" ValidationGroup="vgTierPercent" />
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <ClientEvents OnGridCreated="rgPercentage_OnGridCreated" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="TRY_DTL_ID,INT_ACC_ID"
                                                    Width="100%" DataSourceID="edsTreatyDetails" EnableColumnsViewState="False" CommandItemDisplay="Top"
                                                    EditMode="InPlace">
                                                    <CommandItemSettings AddNewRecordText="Add New Percentage" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td>
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Percentage" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                                        CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Percentage" CommandName="InitInsert"
                                                                        ToolTip="Add Percentage" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                                        SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkPerctClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkShowPerctFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                        CommandName="ShowFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditCommandColumn column"
                                                            UniqueName="PercentageEdit">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="PTY_ID" SortExpression="PTY_ID" DataType="System.Int32"
                                                            UniqueName="PTY_ID" HeaderText="Party Num" FilterControlAltText="Filter PTY_ID column">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbPartyNum" runat="server" DataSourceID="sdsPartyNum" EmptyMessage="Select"
                                                                    DataTextField="pty_num" DataValueField="pty_id" AppendDataBoundItems="false"
                                                                    Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# Bind("PTY_ID") %>'>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblPtyNumImp" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvPartyNum" runat="server" Text="Please select Party Num"
                                                                    InitialValue="" ForeColor="Red" SkinID="clserror" ValidationGroup="vgTierPercent"
                                                                    ControlToValidate="rcbPartyNum" Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPartyNum" runat="server" Text='<%#Eval("PARTIES.pty_num")%>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PERCENTAGE" DataType="System.Decimal" FilterControlAltText="Filter PERCENTAGE column"
                                                            HeaderText="Percentage" SortExpression="PERCENTAGE" UniqueName="PERCENTAGE">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbPercentage" runat="server" NumberFormat-AllowRounding="true"
                                                                    NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="3" Type="Percent"
                                                                    Width="90px" Text='<%# Bind("PERCENTAGE") %>'>
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblPercentImp" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvPercent" runat="server" Text="Please enter Percentage"
                                                                    ForeColor="Red" SkinID="clserror" ValidationGroup="vgTierPercent" ControlToValidate="rntbPercentage"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPercentage" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n3}%",Eval("PERCENTAGE")) %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="60px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Gl Account" UniqueName="GL_ACCOUNT">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbGLNum" runat="server" Filter="StartsWith" MarkFirstMatch="True"
                                                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="True" DataSourceID="edsInterfaceAcc"
                                                                    OnClientKeyPressing="OnClientKeyPressing" DataTextField="GL_ACCOUNT" EmptyMessage="Select"
                                                                    DataValueField="INT_ACC_ID" DropDownWidth="400px" Width="80%" SelectedValue='<%# Bind("INT_ACC_ID") %>'>
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 100px;" align="left">
                                                                                    <asp:Label ID="lblHdrGlAcc" runat="server" Text="Gl Account"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 120px;" align="left">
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
                                                                                <td style="width: 120px;">
                                                                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblGLNumImp" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvGLNumImp" runat="server" Text="Please select GL Num"
                                                                    ForeColor="Red" SkinID="clserror" ValidationGroup="vgTierPercent" ControlToValidate="rcbGLNum"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblGl_Acconut" runat="server" Text='<%# Eval("INTERFACE_ACCOUNTS.GL_ACCOUNT") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmText="Are you sure want to delete?"
                                                            FilterControlAltText="Filter column column" UniqueName="PercentageDelete">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="False" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                    <EditFormSettings>
                                                        <EditColumn FilterControlAltText="Filter EditCommandColumn column" UniqueName="PercentageEdit">
                                                        </EditColumn>
                                                    </EditFormSettings>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsInterfaceAcc" runat="server" ConnectionString="name=TreatiesEntities"
                                                DefaultContainerName="TreatiesEntities" EnableDelete="True" EnableFlattening="False"
                                                EnableInsert="True" EnableUpdate="True" EntitySetName="INTERFACE_ACCOUNTS">
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsTreatyDetails" runat="server" ConnectionString="name=TreatiesEntities"
                                                DefaultContainerName="TreatiesEntities" EnableDelete="True" EnableFlattening="False"
                                                Where="it.TRY_TIR_ID=@TRY_TIR_ID" EnableInsert="True" EnableUpdate="True" EntitySetName="TREATY_TIER_DETAILS"
                                                Include="INTERFACE_ACCOUNTS,PARTIES">
                                                <WhereParameters>
                                                    <asp:ControlParameter ControlID="rgTiers" DbType="Int32" Name="TRY_TIR_ID" PropertyName="SelectedValue" />
                                                </WhereParameters>
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="rgTiers" DbType="Int32" Name="TRY_TIR_ID" PropertyName="SelectedValue" />
                                                    <asp:Parameter Name="DISBURSE_FLAG" DbType="String" DefaultValue="Y" />
                                                </InsertParameters>
                                            </asp:EntityDataSource>
                                            <asp:SqlDataSource ID="sdsPartyNum" runat="server" ProviderName="System.Data.Oracleclient"
                                                SelectCommand="SELECT pty.pty_id
                                                                        , pty.pty_num 
                                                                    FROM 
                                                                          parties pty
                                                                    WHERE 
                                                                         exists(
                                                                            SELECT
                                                                                   1
                                                                             FROM
                                                                                  party_usages pu
                                                                                  JOIN  party_types pt  ON (pu.pty_typ_id = pt.pty_typ_id )
                                                                             WHERE
                                                                                   pu.pty_id = pty.pty_id
                                                                                   AND pt.pty_typ_id=pu.pty_typ_id and pt.pty_typ_code='CAR'
                                                                             )
                                                                            ORDER BY
                                                                                  pty.pty_num "></asp:SqlDataSource>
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
                    <telerik:RadWindow ID="rwFind" runat="server" AutoSize="True" Behaviors="Close, Move"
                        Modal="True" Title="Treaties" VisibleStatusbar="false" KeepInScreenBounds="true">
                        <ContentTemplate>
                            <table id="tblFind" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgFind" runat="server" AllowFilteringByColumn="true" AllowPaging="false"
                                            AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                            Width="670px" AllowMultiRowSelection="false">
                                            <GroupingSettings CaseSensitive="false" />
                                            <ClientSettings ClientEvents-OnCommand="rgFind_OnCommand" ClientEvents-OnRowSelected="rgFind_OnRowSelected">
                                                <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                                            </ClientSettings>
                                            <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                                TableLayout="Auto" ClientDataKeyNames="TrtyId" DataKeyNames="TrtyId" Width="650px">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No records to display.</center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                                        HeaderText="Description" SortExpression="Description" UniqueName="Description"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="True" />
                                                        <ItemStyle Width="150px" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="EffDate" FilterControlAltText="Filter EffDate column"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Eff Date"
                                                        SortExpression="EffDate" UniqueName="EffDate" DataFormatString="{0:MM/dd/yyyy}">
                                                        <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="True" />
                                                        <ItemStyle Width="100px" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="TermDate" FilterControlAltText="Filter TermDate column"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Term Date"
                                                        SortExpression="TermDate" UniqueName="TermDate" DataFormatString="{0:MM/dd/yyyy}">
                                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Font-Bold="True" />
                                                        <ItemStyle Width="100px" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                                <EditFormSettings>
                                                    <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                                    </EditColumn>
                                                </EditFormSettings>
                                            </MasterTableView>
                                            <HeaderContextMenu EnableImageSprites="true" CssClass="GridContextMenu GridContextMenu_Default">
                                            </HeaderContextMenu>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Button ID="btnFind" runat="server" Style="display: none" />
                    <telerik:RadAjaxLoadingPanel ID="ralpFindTreaty" runat="server">
                    </telerik:RadAjaxLoadingPanel>
                </td>
                <td>
                    <asp:HiddenField ID="hftryid" runat="server" />
                    <asp:HiddenField ID="hfPty" runat="server" />
                    <asp:HiddenField ID="hfPtyId" runat="server" />
                </td>
            </tr>
        </table>
        <div id="divAttach" runat="server">
            <%--<uc:ucAttachment ID="ucAttachment" runat="server" />--%>
            <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
        </div>
       <%-- <asp:Button ID="btnAttach" runat="server" Style="display: none" />--%>
    </div>
    </form>
</body>
</html>
