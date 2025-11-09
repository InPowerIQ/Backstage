<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CovidClaimImport.aspx.vb" Inherits="PM_CovidClaimImport" %>

<!DOCTYPE html>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RadUpload .ruStyled .ruFileInput, .RadUpload .ruFakeInput {
            width: 389px;
        }
    </style>
</head>
<body>
    <form id="fmCovidClaimImport" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCovidClaimImport" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCovidClaimImport" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramCovidClaimImport" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblCovidClaimImport">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblCovidClaimImport" LoadingPanelID="ralpCovidClaimImport" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbCovidClaimImport" runat="server">
                <script type="text/javascript" language="javascript">
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }
                    var dxCodeReq = "";
                    var primaryflag = "N";
                    function rcbGrp_OnClientSelectedIndexChanged(sender, args) {
                        document.getElementById('<%=hfGrpId.ClientID %>').value = sender.get_value();
                        document.getElementById('<%=hfGrpNum.ClientID %>').value = sender.get_text();
                        var grpName = sender.get_selectedItem().get_attributes().getAttribute("name");
                        var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                        rtbGroupName.set_value(grpName);
                        $find("<%= rcbHealthCenter.ClientID %>").clearItems();
                        $find("<%= rcbHealthCenter.ClientID %>").clearSelection();
                        $find("<%= rcbProvider.ClientID %>").clearItems();
                        $find("<%= rcbProvider.ClientID %>").clearSelection();
                        $find("<%= rcbDXCode.ClientID %>").clearItems();
                        $find("<%= rcbDXCode.ClientID %>").clearSelection();
                        document.getElementById("<%= hfPmResId.ClientID %>").value = "";
                        document.getElementById("<%= hfHcId.ClientID %>").value = "";
                        document.getElementById("<%= hfDxCode.ClientID %>").value = "";
                        ValidatorEnable(document.getElementById('<%=rfvDxCode.ClientID %>'), false);
                        ValidatorEnable(document.getElementById('<%=rfvProvider.ClientID %>'), false);
                        ValidatorEnable(document.getElementById('<%=rfvHealthCenter.ClientID %>'), false);
                    }

                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                    }


                    function rcbHealthCenter_OnClientItemsRequesting(sender, args) {
                        var groupId = document.getElementById("<%= hfGrpId.ClientID %>").value;
                        if (groupId != "") {
                            sender.trackChanges();
                            args.get_context()["GrpID"] = groupId;
                        }
                        else {
                            args.get_context()["GrpID"] = "";
                            alert("Please select Group.");
                            args.set_cancel(true);
                            return false;
                        }
                    }
                    function rcbHealthCenter_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            document.getElementById('<%=hfHcId.ClientID %>').value = sender.get_value();
                            document.getElementById("<%=hfHcName.ClientID %>").value = args.get_item().get_attributes().getAttribute("hc_name");
                            document.getElementById("<%=hfAddress1.ClientID %>").value = args.get_item().get_attributes().getAttribute("address_1");
                            document.getElementById("<%=hfAddress2.ClientID %>").value = args.get_item().get_attributes().getAttribute("address_2");
                            document.getElementById("<%=hfCity.ClientID %>").value = args.get_item().get_attributes().getAttribute("city");
                            document.getElementById("<%=hfState.ClientID %>").value = args.get_item().get_attributes().getAttribute("state");
                            document.getElementById("<%=hfZip.ClientID %>").value = args.get_item().get_attributes().getAttribute("zip");
                            document.getElementById("<%=hfHcNpi.ClientID %>").value = args.get_item().get_attributes().getAttribute("hc_npi");
                        }
                        $find("<%= rcbDXCode.ClientID %>").clearItems();
                        $find("<%= rcbDXCode.ClientID %>").set_text("");
                        $find("<%= rcbProvider.ClientID %>").clearItems();
                        $find("<%= rcbProvider.ClientID %>").set_text("");
                        document.getElementById("<%= hfPmResId.ClientID %>").value = "";
                        document.getElementById("<%= hfDxCode.ClientID %>").value = "";
                        ValidatorEnable(document.getElementById('<%=rfvDxCode.ClientID %>'), false);
                        ValidatorEnable(document.getElementById('<%=rfvProvider.ClientID %>'), false);
                    }

                    function rcbProvider_OnClientItemsRequesting(sender, args) {
                        var hcId = document.getElementById("<%= hfHcId.ClientID %>").value;
                        if (hcId != "") {
                            sender.trackChanges();
                            args.get_context()["HcID"] = hcId;
                        }
                        else {
                            args.get_context()["HcID"] = "";
                            alert("Please select Health Center.");
                            args.set_cancel(true);
                            return false;
                        }
                    }

                    function rcbProvider_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            document.getElementById('<%=hfPmResId.ClientID %>').value = sender.get_value();
                            document.getElementById("<%=hfFirstName.ClientID %>").value = args.get_item().get_attributes().getAttribute("first_name");
                            document.getElementById("<%=hfLastName.ClientID %>").value = args.get_item().get_attributes().getAttribute("last_name");
                            document.getElementById("<%=hfMiddleInitial.ClientID %>").value = args.get_item().get_attributes().getAttribute("middle_initial");
                            document.getElementById("<%=hfNpi.ClientID %>").value = args.get_item().get_attributes().getAttribute("npi");
                        }
                    }

                    function rcbDXCode_OnClientSelectedIndexChanged(sender, args) {
                        document.getElementById("<%=hfDxCode.ClientID %>").value = args.get_item().get_attributes().getAttribute("dx_code");
                    }

                    function rcbDXCode_OnClientItemsRequesting(sender, args) {
                        args.get_context()["Combo"] = sender.get_attributes().getAttribute("dxMode");
                        args.get_context()["Type"] = "ICD10";

                        if (dxCodeReq != "btnSelect") {
                            if (primaryflag == "Y") {
                                args.get_context()["Text"] = "Select";
                                primaryflag = "N";
                            }

                            else {
                                args.get_context()["Text"] = sender.get_text();
                            }

                        }
                        else {
                            args.get_context()["Text"] = sender.get_text();
                        }

                        if (sender.get_attributes().getAttribute("dxMode") == "d" && sender.get_text().length == 0) {
                            args.set_cancel(true);
                        }

                        var hcId = document.getElementById("<%= hfHcId.ClientID %>").value;
                        if (hcId != "") {
                            sender.trackChanges();
                            args.get_context()["matchStr"] = sender.get_text();
                            args.get_context()["HcID"] = hcId;
                        }
                        else {
                            args.get_context()["matchStr"] = "";
                            args.get_context()["HcID"] = "";
                            alert("Please select Health Center.");
                            return false;
                        }

                    }

                    function rcbDXCode_OnClientLoad(sender, args) {
                        sender.get_attributes().setAttribute("dxMode", "f");
                    }


                    function rcbDXCode_OnClientDropDownOpening(sender, args) {
                        if (sender.get_attributes().getAttribute("dxMode") != "d") {
                            primaryflag = "Y";
                        }
                        sender.requestItems();
                    }

                    var dxMode = "f";

                    function imgSearchDx_OnClientClick(dropDownID) {
                        rcbDx = $find(dropDownID);
                        if (rcbDx.get_text() == "" || rcbDx.get_text() == "Select") {
                            alert("Please type diagnosis code or description");
                        }
                        else {
                            rcbDx.get_attributes().setAttribute("dxMode", "d");
                            dxCodeReq = "btnSelect";
                            rcbDx.showDropDown();
                        }

                        return false;
                    }


                    function GetDetails() {
                        ValidatorEnable(document.getElementById('<%=rfvDxCode.ClientID %>'), true);
                        ValidatorEnable(document.getElementById('<%=rfvProvider.ClientID %>'), true);
                        ValidatorEnable(document.getElementById('<%=rfvHealthCenter.ClientID %>'), true);
                        $find("<%= ralpCovidClaimImport.ClientID %>").show("<%= tblCovidClaimImport.ClientID %>");
                        PageMethods.getDetails(document.getElementById("<%= hfGrpNum.ClientID %>").value, document.getElementById("<%= hfHcName.ClientID %>").value,
                            document.getElementById("<%= hfAddress1.ClientID %>").value, document.getElementById("<%= hfAddress2.ClientID %>").value, document.getElementById("<%=  hfCity.ClientID %>").value, document.getElementById("<%= hfstate.ClientID %>").value,
                            document.getElementById("<%= hfZip.ClientID %>").value, document.getElementById("<%= hfHcNpi.ClientID %>").value,
                            document.getElementById("<%= hfFirstName.ClientID %>").value, document.getElementById("<%= hfLastName.ClientID %>").value,
                            document.getElementById("<%= hfMiddleInitial.ClientID %>").value, document.getElementById("<%=  hfNpi.ClientID %>").value,
                            document.getElementById("<%= hfDxCode.ClientID %>").value, document.getElementById("<%= hfHcId.ClientID %>").value,
                            document.getElementById("<%= hfPmResId.ClientID %>").value, document.getElementById("<%= hfFileName.ClientID %>").value, GetDetailsSuccess, GetDetailsFailure);
                        return false;
                    }


                    function GetDetailsSuccess(result) {
                        if (result.split("|")[0] == "ERROR") {
                            alert(result.split("|")[1]);
                        }
                        else {
                            alert(result);
                        }
                        $find("<%= ralpCovidClaimImport.ClientID %>").hide("<%= tblCovidClaimImport.ClientID %>");
                        return false;
                    }

                    function GetDetailsFailure(result) {
                        alert(result.get_message());
                        $find("<%= ralpCovidClaimImport.ClientID %>").hide("<%= tblCovidClaimImport.ClientID %>");
                        return false;
                    }

                    function rbClear_OnClientClicking() {
                        $find("<%= rcbGroup.ClientID %>").clearItems();
                        $find("<%= rcbGroup.ClientID %>").clearSelection();
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        $find("<%= rcbDXCode.ClientID %>").clearItems();
                        $find("<%= rcbDXCode.ClientID %>").clearSelection();
                        $find("<%= rcbHealthCenter.ClientID %>").clearItems();
                        $find("<%= rcbHealthCenter.ClientID %>").clearSelection();
                        $find("<%= rcbProvider.ClientID %>").clearItems();
                        $find("<%= rcbProvider.ClientID %>").clearSelection();
                        document.getElementById("<%= hfGrpId.ClientID %>").value = "";
                        document.getElementById("<%= hfPmResId.ClientID %>").value = "";
                        document.getElementById("<%= hfHcId.ClientID %>").value = "";
                        document.getElementById("<%= hfDxCode.ClientID %>").value = "";
                        ValidatorEnable(document.getElementById('<%=rfvDxCode.ClientID %>'), false);
                        ValidatorEnable(document.getElementById('<%=rfvProvider.ClientID %>'), false);
                        ValidatorEnable(document.getElementById('<%=rfvHealthCenter.ClientID %>'), false);
                        ValidatorEnable(document.getElementById('<%=rfvGroups.ClientID %>'), false);
                    }

                    //To validate the radupload
                    function validateRadUpload(source, e) {
                        e.IsValid = false;
                        var ruDownloadId = source.id.split("cvDownload")[0] + "ruDownload";
                        var upload = $find(ruDownloadId);
                        e.IsValid = upload.getUploadedFiles().length != 0;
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

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                            args.set_cancel(true);
                        }
                    }

                    // To show message for no health center available for the selected group
                    function rcbHealthCenter_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() == " No HC ") {
                                sender.get_items().clear();
                                sender.hideDropDown();
                                alert("No Health Center found for this group.");
                                return false;
                            }
                        }
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblCovidClaimImport" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <table id="tblGroup" runat="server">
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group :"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbGroup" runat="server" Width="150" DropDownWidth="400px" AppendDataBoundItems="true" EnableLoadOnDemand="true"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        DataTextField="grp_num" DataValueField="grp_id" MarkFirstMatch="true" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbGrp_OnClientSelectedIndexChanged">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td></td>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblName" runat="server" Text="Name">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                               <table>
                                                   <tr>
                                                       <td align="left" style="width:80px">
                                                           #= Text #
                                                       </td>
                                                       <td align="left">
                                                           #= Attributes.name #
                                                       </td>
                                                   </tr>
                                               </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="CovidClaimImport.aspx" Method="GetGroup">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblGrpNum" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </td>
                                <td align="left">
                                    <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ReadOnly="true">
                                    </telerik:RadTextBox>
                                    <asp:RequiredFieldValidator ID="rfvGroups" runat="server" ControlToValidate="rcbGroup"
                                        Display="Dynamic" ErrorMessage="Please select the Group" ValidationGroup="vgCovidClaim" ForeColor="Red"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblHealthCenter" runat="server" Text="Health Center :"></asp:Label>
                                </td>
                                <td colspan="2" valign="top">
                                    <telerik:RadComboBox ID="rcbHealthCenter" runat="server" Width="400px" DropDownWidth="420px" AppendDataBoundItems="true" EnableLoadOnDemand="true"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        DataTextField="hc_name" DataValueField="hc_id" MarkFirstMatch="true" OnClientItemsRequesting="rcbHealthCenter_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbHealthCenter_OnClientSelectedIndexChanged" OnClientItemsRequested="rcbHealthCenter_OnClientItemsRequested">
                                        <WebServiceSettings Path="CovidClaimImport.aspx" Method="GetHealthCenter">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblHc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvHealthCenter" runat="server" ControlToValidate="rcbHealthCenter"
                                        Display="Dynamic" ErrorMessage="Please select the Health Center" ValidationGroup="vgCovidClaim" ForeColor="Red"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Label ID="lblProvider" runat="server" Text="Provider :"></asp:Label>
                                </td>
                                <td colspan="2" valign="top">
                                    <telerik:RadComboBox ID="rcbProvider" runat="server" Width="400px" DropDownWidth="420px" AppendDataBoundItems="true"
                                        DataTextField="provider_name" DataValueField="pm_res_id" MarkFirstMatch="true" EnableLoadOnDemand="true"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        OnClientItemsRequesting="rcbProvider_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbProvider_OnClientSelectedIndexChanged">
                                        <WebServiceSettings Path="CovidClaimImport.aspx" Method="GetProvider">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblProv" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvProvider" runat="server" ControlToValidate="rcbProvider"
                                        Display="Dynamic" ErrorMessage="Please select the Provider" ValidationGroup="vgCovidClaim" ForeColor="Red"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Label ID="lblDXCode" runat="server" Text="DX Code :"></asp:Label>
                                </td>
                                <td colspan="2" valign="top">
                                    <telerik:RadComboBox ID="rcbDXCode" runat="server" Width="400px" DropDownWidth="420px" AppendDataBoundItems="true" MarkFirstMatch="true" EnableLoadOnDemand="true" AutoPostBack="false" Height="300px"
                                        DataTextField="description" DataValueField="dx_code_id" OnClientLoad="rcbDXCode_OnClientLoad" OnClientDropDownOpening="rcbDXCode_OnClientDropDownOpening"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        OnClientItemsRequesting="rcbDXCode_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbDXCode_OnClientSelectedIndexChanged" Style="vertical-align: top">
                                        <WebServiceSettings Path="CovidClaimImport.aspx" Method="GetDiagnosis">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:ImageButton ID="imgSearchDx1" runat="server" ImageUrl="~/Picture/view.jpg" Width="20px"
                                        ToolTip="Search" Height="21px" />
                                    <asp:Label ID="lblDxCd" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvDxCode" runat="server" ControlToValidate="rcbProvider"
                                        Display="Dynamic" ErrorMessage="Please select the DX Code" ValidationGroup="vgCovidClaim" ForeColor="Red"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Label ID="lblDx" runat="server" Text="File :"></asp:Label>
                                </td>
                                <td colspan="2">
                                    <telerik:RadAsyncUpload ID="ruDownload" runat="server" MaxFileInputsCount="1" Height="15px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);"
                                        Style="vertical-align: middle;" MaxFileSize="2048000" AllowedFileExtensions=".TXT" Width="400px">
                                    </telerik:RadAsyncUpload>
                                </td>
                            </tr>
                            <tr>
                                <td style="padding-left: 50px" colspan="2">
                                    <asp:CustomValidator ID="cvDownload" runat="server" ClientValidationFunction="validateRadUpload"
                                        Display="Dynamic" ErrorMessage="Please Upload the File" Style="padding-left: 40px;"
                                        ForeColor="Red" Font-Names="Verdana" Font-Size="8pt" ValidationGroup="vgCovidClaim">
                                    </asp:CustomValidator>
                                </td>
                            </tr>
                            <tr style="height: 50px">
                                <td colspan="3" align="center">
                                    <telerik:RadButton ID="rbImport" Text="Import Claim" runat="server" AutoPostBack="true"
                                        Width="100px" ValidationGroup="vgCovidClaim">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbClear" Text="Clear" runat="server" AutoPostBack="true" Width="80px" OnClientClicking="rbClear_OnClientClicking"></telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <asp:HiddenField ID="hfGrpId" runat="server" />
                        <asp:HiddenField ID="hfGrpNum" runat="server" />
                        <asp:HiddenField ID="hfHcId" runat="server" />
                        <asp:HiddenField ID="hfHcName" runat="server" />
                        <asp:HiddenField ID="hfAddress1" runat="server" />
                        <asp:HiddenField ID="hfAddress2" runat="server" />
                        <asp:HiddenField ID="hfCity" runat="server" />
                        <asp:HiddenField ID="hfState" runat="server" />
                        <asp:HiddenField ID="hfZip" runat="server" />
                        <asp:HiddenField ID="hfHcNpi" runat="server" />
                        <asp:HiddenField ID="hfFirstName" runat="server" />
                        <asp:HiddenField ID="hfLastName" runat="server" />
                        <asp:HiddenField ID="hfMiddleInitial" runat="server" />
                        <asp:HiddenField ID="hfNpi" runat="server" />
                        <asp:HiddenField ID="hfDxCode" runat="server" />
                        <asp:HiddenField ID="hfPmResId" runat="server" />
                        <asp:HiddenField ID="hfFileName" runat="server" />
                        <asp:Button ID="btnselect" runat="server" Style="display: none" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
