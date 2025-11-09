<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GenerateAltKeys.aspx.vb"
    Inherits="Support_GenerateAltKeys" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="FrmGenerateAltKeys" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmGenerateAltKeys" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGenerateAltKeys" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramGenerateAltKeys" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbGenerateAltKeys" runat="server">
            <script type="text/javascript" language="javascript">

                var ExcelName;

                //-----------------------------Below functions are Common functions----------------//

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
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
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                //-----------------------------Below functions are Alt Key Type radcombobox----------------//

                function rcbAltKeyType_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {

                        var AltKeys = $find("<%=rcbAltkeys.ClientID %>");
                        AltKeys.clearSelection();
                        AltKeys.get_items().clear();
                        AltKeys.commitChanges();
                        var KeyValue = $find("<%=rcbKeyValue.ClientID %>");
                        KeyValue.clearSelection();
                        KeyValue.get_items().clear();
                        KeyValue.commitChanges();
                        var AsOfDate = $find("<%= rdpRateAsOn.ClientID %>");
                        AsOfDate.clear();

                        $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_element().getElementsByTagName("span")[1].innerHTML);
                    }
                }

                function rcbAltKeyType_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        var rcbAltKeyType = $find("<%=rcbAltKeyType.ClientID %>");
                        rcbAltKeyType.clearSelection();
                        $find("<%= rtbName.ClientID %>").set_value("");
                        var AltKeys = $find("<%=rcbAltkeys.ClientID %>");
                        AltKeys.clearSelection();
                        AltKeys.get_items().clear();
                        AltKeys.commitChanges();
                        var KeyValue = $find("<%=rcbKeyValue.ClientID %>");
                        KeyValue.clearSelection();
                        KeyValue.get_items().clear();
                        KeyValue.commitChanges();
                        var AsOfDate = $find("<%= rdpRateAsOn.ClientID %>");
                        AsOfDate.clear();
                    }
                }

                //-----------------------------Below functions are Alt Key radcombobox----------------//

                function rcbAltKeys_OnClientItemsRequesting(sender, args) {
                    args.get_context()["ObjTypeId"] = $find(sender.get_id().replace("rcbAltkeys", "rcbAltKeyType")).get_value();
                }

                function rcbAltkeys_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var KeyValue = $find("<%=rcbKeyValue.ClientID %>");
                        KeyValue.clearSelection();
                        KeyValue.get_items().clear();
                        KeyValue.commitChanges();
                        var AsOfDate = $find("<%= rdpRateAsOn.ClientID %>");
                        AsOfDate.clear();
                    }
                }

                function rcbAltKeys_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        var KeyValue = $find("<%=rcbKeyValue.ClientID %>");
                        KeyValue.clearSelection();
                        KeyValue.get_items().clear();
                        KeyValue.commitChanges();
                        var AsOfDate = $find("<%= rdpRateAsOn.ClientID %>");
                        AsOfDate.clear();
                    }
                }

                //-----------------------------Below functions are Key Value radcombobox----------------//

                function rcbKeyValue_OnClientItemsRequesting(sender, args) {
                    args.get_context()["ObjClassId"] = $find(sender.get_id().replace("rcbKeyValue", "rcbAltkeys")).get_value();
                }

                function rbGenerateList_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgCpyPlan")) {
                        return false;
                    }
                    else {
                        if ($find("<%= rcbAltKeyType.ClientID %>").get_value() != null) {
                            if ($find("<%= rcbAltkeys.ClientID %>").get_value() != null) {
                                $find('<%= ralpGenerateAltKeys.ClientID %>').show('<%= tblSupAltKeys.ClientID %>');
                                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                                    ExcelName = retDate;
                                    var RandomNum = Math.floor(1000 + Math.random() * 1000).toString();
                                    ExcelName = ExcelName.format('MMddyy') + RandomNum;
                                    var rcbAltKeyType = $find("<%= rcbAltKeyType.ClientID %>").get_value();
                                    var rcbAltkeys = $find("<%= rcbAltkeys.ClientID %>").get_value();
                                    var rcbKeyValue = $find("<%= rcbKeyValue.ClientID %>").get_value();
                                    var ALtDate = "";
                                    if ($find("<%=rdpRateAsOn.ClientID %>").get_selectedDate() != null) {
                                        ALtDate = $find("<%=rdpRateAsOn.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                                    }
                                    var paramlist = "";
                                    if (rcbKeyValue != "") {
                                        paramlist = paramlist + "+P_OBJ_CLS_ID=" + rcbAltkeys + "+P_OBJ_VAL_ID=" + rcbKeyValue;
                                    }
                                    else {
                                        paramlist = paramlist + "+P_OBJ_CLS_ID=" + rcbAltkeys;
                                    }
                                    if (ALtDate != "") {
                                        paramlist = paramlist + "+P_AS_OF_DATE=" + ALtDate;
                                    }
                                    PageMethods.RunGenerateAltKeysReport(paramlist, RunReportSuccess, RunReportFailure);
                                   
                                }, function GetServerCurrentDateFailure(retVal) {
                                    $find('<%= ralpGenerateAltKeys.ClientID %>').hide('<%= tblSupAltKeys.ClientID %>');
                                    alert(retVal.get_message());
                                }); 
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                         alert(retval.split("|")[0]);
                    }
                    $find('<%= ralpGenerateAltKeys.ClientID %>').hide('<%= tblSupAltKeys.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpGenerateAltKeys.ClientID %>').hide('<%= tblSupAltKeys.ClientID %>');
                    alert(retval.get_message());
                }          
  
            </script>
        </telerik:RadScriptBlock>
        <table id="tblSupAltKeys" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" width="90px">
                                <asp:Label ID="lblAltKeyType" runat="server" Text="Alt Key Type"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbAltKeyType" runat="server" DataTextField="obj_typ_code"
                                    DataValueField="Obj_typ_id" TabIndex="1" MarkFirstMatch="true" Filter="StartsWith"
                                    DataSourceID="sdsDestCodes" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                    HighlightTemplatedItems="true" DropDownWidth="350px" OnItemDataBound="rcbAltKeyType_OnItemDataBound"
                                    EmptyMessage="Select" Width="130px" OnClientSelectedIndexChanged="rcbAltKeyType_OnClientSelectedIndexChanged"
                                    OnClientTextChange="rcbAltKeyType_OnClientTextChange">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 90px;" align="left">
                                                    <asp:Label ID="lblHdrCode" runat="server" Text="Code"></asp:Label>
                                                </td>
                                                <td align="left">
                                                    <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 90px;">
                                                    <asp:Label ID="lblAllocCode" runat="server" SkinID="NoBold" Text='<%# Bind("obj_typ_code") %>'></asp:Label>
                                                </td>
                                                <td align="left">
                                                    <asp:Label ID="lblAllocType" runat="server" SkinID="NoBold" Text='<%# Bind("description") %>'>
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblErrAltKeyType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAltKeyType" runat="server" Text="Please select Alt Key Type"
                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rcbAltKeyType" ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="310px" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblAltKeys" runat="server" Text="Alt Key"></asp:Label>
                            </td>
                            <td valign="top" colspan="2">
                                <telerik:RadComboBox ID="rcbAltkeys" runat="server" DataTextField="Name" EnableLoadOnDemand="true"
                                    DataValueField="obj_cls_id" OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true"
                                    Filter="StartsWith" HighlightTemplatedItems="true" OnClientTextChange="rcbAltKeys_OnClientTextChange"
                                    OnClientItemsRequesting="rcbAltKeys_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbAltkeys_OnClientSelectedIndexChanged"
                                    OnItemsRequested="rcbAltKeys_OnItemsRequested" EmptyMessage="Select" Width="456px"
                                    Height="300px" TabIndex="3">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 90px;" align="left">
                                                    <asp:Label ID="lblHdrCode" runat="server" Text="Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblStarAltKeys" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAltKeys" runat="server" Text="Please select an Alt Key"
                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rcbAltkeys" ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblKeyValue" runat="server" Text="Key Value"></asp:Label>
                            </td>
                            <td valign="top" colspan="2">
                                <telerik:RadComboBox ID="rcbKeyValue" runat="server" DataTextField="obj_Cls_Value"
                                    DataValueField="Obj_Val_Id" EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="StartsWith"
                                    OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbKeyValue_OnClientItemsRequesting"
                                    OnItemsRequested="rcbKeyValue_OnItemsRequested" EmptyMessage="Select" Width="456px"
                                    TabIndex="4">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 90px;" align="left">
                                                    <asp:Label ID="lblHdrCode" runat="server" Text="Value"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblAsDate" runat="server" Text="As Of Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpRateAsOn" runat="server" Width="100px" MinDate="1900-01-01"
                                    DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false">
                                    <DateInput ID="dirdpRateAsOn" runat="server" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" colspan="3">
                                <telerik:RadButton ID="rbGenerateList" runat="server" AutoPostBack="false" Text="Generate List"
                                    ToolTip="Generate List" ValidationGroup="vgCpyPlan" TabIndex="6" Width="98px"
                                    OnClientClicked="rbGenerateList_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
        <asp:SqlDataSource ID="sdsDestCodes" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT 
                          Ot.Obj_typ_id 
                          , Ot.obj_typ_code 
                          , Ot.description  
                 From 
                          Object_types Ot 
                 Order by
                          ot.obj_typ_code"></asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
