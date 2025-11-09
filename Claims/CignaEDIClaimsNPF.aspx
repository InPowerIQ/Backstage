<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CignaEDIClaimsNPF.aspx.vb"
    Inherits="Claims_CignaEDIClaimsNPF" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formCignaEDIClaimsNPF" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCignaEDIClaimsNPF" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCignaEDIClaims" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCignaEDIClaims" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCignaEDIClaimsNPF">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCignaEDIClaimsNPF" LoadingPanelID="ralpCignaEDIClaims" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCignaEDIClaims" runat="server">
            <script type="text/javascript" language="javascript">

                var browserWinHeight;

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

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function imgSearchClms_OnClientClick(sender, args) {
                    var grid = $find("<%= rgClaimRef.ClientID  %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var txtclaimRef = $telerik.findElement(filterRow[0], "claim_ref")
                    txtclaimRef.value = "";
                    var txtpatientName = $telerik.findElement(filterRow[0], "patientName")
                    txtpatientName.value = "";
                    EmptyGrid();
                    $find("<%= rwClaimRef.ClientID %>").show();
                    return false;
                }

                function rgClaimRef_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (200 > dataHeight) {
                        scrollArea.style.height = dataHeight + 30 + "px";
                    }
                    else {
                        scrollArea.style.height = 200 + "px";
                    }
                }

                function rgClaimRef_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var filterRow = $telerik.$(sender.get_element()).find(".rgFilterRow");
                    var txtclaimRef = $telerik.findElement(filterRow[0], "claim_ref")
                    var txtpatientName = $telerik.findElement(filterRow[0], "patientName")

                    if (txtclaimRef.value == "" && txtpatientName.value == "")
                        EmptyGrid();
                    else
                        BindGrpGrid();
                }

                function EmptyGrid() {
                    var rgClaimRef = $find("<%= rgClaimRef.ClientID %>").get_masterTableView();
                    rgClaimRef.clearSelectedItems();
                    rgClaimRef.set_virtualItemCount(0);
                    rgClaimRef.set_dataSource(new Array());
                    rgClaimRef.dataBind();
                    $find("<%= rgClaimRef.ClientID %>").get_masterTableView().get_filterExpressions().clear();
                }

                function BindGrpGrid() {
                    var sortExpressions = $find("<%= rgClaimRef.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterExpressions = $find("<%= rgClaimRef.ClientID %>").get_masterTableView().get_filterExpressions();

                    sortExpressionsAsSQL = sortExpressions.toString();
                    filterExpressionsAsSQL = filterExpressions.toString();

                    for (var i = 0; i < $find("<%=rgClaimRef.ClientID%>").get_masterTableView().get_dataItems().length; i++) {
                        $find("<%=rgClaimRef.ClientID%>").get_masterTableView().get_dataItems()[i].set_selected(false);
                    }
                    $find("<%= ralpCignaEDIClaims.ClientID %>").show("<%= rgClaimRef.ClientID %>")
                    var masterTableView = $find("<%= rgClaimRef.ClientID %>").get_masterTableView();
                    pageIndex = masterTableView.get_currentPageIndex();
                    wsClaims.GetClaimRef(pageIndex, sortExpressionsAsSQL, filterExpressionsAsSQL, filterExpressions.toList(), GetClaimRefListSuccess, GetClaimRefListFailure);

                    return false;
                }

                var pageIndex = "";
                function rgClaimRef_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfClmHdrId.ClientID  %>").value = $find("<%= rgClaimRef.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("clm_hdr_id");
                    document.getElementById("<%= hfFrmTypCode.ClientID  %>").value = $find("<%= rgClaimRef.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("frm_typ_code");
                    $find("<%= rwClaimRef.ClientID %>").close();
                    document.getElementById("<%=btnClick.ClientID %>").click();
                }

                function GetClaimRefListSuccess(ClaimRefList) {
                    var rgClaimRef = $find("<%= rgClaimRef.ClientID %>").get_masterTableView();
                    if (ClaimRefList.length > 0) {
                        if (ClaimRefList[0].Description != "undefined") {
                            rgClaimRef.clearSelectedItems();
                            rgClaimRef.set_virtualItemCount(ClaimRefList[0].RowCount);
                            rgClaimRef.set_dataSource(ClaimRefList)
                            rgClaimRef.dataBind();

                            // Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                            var grid = $find("<%= rgClaimRef.ClientID %>");
                            var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                            for (var i = 0; i < altRow.length; i++) {
                                altRow[i].style.background = "#E0E0E0";
                            }

                            if ($find("<%= rgClaimRef.ClientID %>").get_masterTableView().get_element().clientHeight < 100) {
                                var Height = $find("<%= rgClaimRef.ClientID %>").get_masterTableView().get_element().clientHeight + 90;
                                $find("<%= rgClaimRef.ClientID %>").get_element().style.height = Height + 10 + "px";
                                $find("<%= rgClaimRef.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgClaimRef.ClientID %>").get_masterTableView().get_element().clientHeight > 400) {
                                $find("<%= rgClaimRef.ClientID %>").get_element().style.height = "400" + "px";
                                $find("<%= rgClaimRef.ClientID %>").repaint();
                            }
                            else if ($find("<%= rgClaimRef.ClientID %>").get_masterTableView().get_element().clientHeight < 400) {
                                $find("<%= rgClaimRef.ClientID %>").get_element().style.height = $find("<%= rgClaimRef.ClientID %>").get_masterTableView().get_element().clientHeight + 90 + "px";
                                $find("<%= rgClaimRef.ClientID %>").repaint();
                            }
                        }
                        else {
                            alert(ClaimRefList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }

                    $find("<%= rwClaimRef.ClientID %>").set_height(document.getElementById("<%= tblClaimRef.ClientID %>").clientHeight + 70 + "px");
                    $find("<%= ralpCignaEDIClaims.ClientID %>").hide("<%= rgClaimRef.ClientID %>");
                }

                function GetClaimRefListFailure(result) {
                    $find("<%= ralpCignaEDIClaims.ClientID %>").hide("<%= rgClaimRef.ClientID %>");
                    alert(result.get_message());
                }

                function rgClaimDetails_OnGridCreated(sender, args) {
                    var otherCtrlHt = 530;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgClaimDetails").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgClaimDetails").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgEDIDownload_OnGridCreated(sender, args) {
                    var otherCtrlHt = 530;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgEDIDownload").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgEDIDownload").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rbShowNPF_OnClientClicking(sender, args) {
                    var rtbEdiClaimRef = $telerik.findControl(document, "rtbEdiClaimRef");
                    if (rtbEdiClaimRef.get_value() == "") {
                        alert("Please enter an EDI# to populate EDI Data");
                        args.set_cancel(true);
                    }
                    else if (document.getElementById("<%= hfClmHdrId.ClientID %>").value == "") {
                        alert("Please select a claim");
                        args.set_cancel(true);
                    }
                    else if (document.getElementById("<%= hfFrmTypCode.ClientID %>").value != "HCFA" && document.getElementById("<%= hfFrmTypCode.ClientID %>").value != "UB92") {
                        alert("This option is available only for UB92 and HCFA claims");
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblCignaEDIClaimsNPF" runat="server">
            <tr>
                <td>
                    <table id="tblClaimHdrs" runat="server">
                        <tr>
                            <td>
                                <telerik:RadDataForm ID="rdfClaimHdrs" runat="server" RenderMode="Classic" DataSourceCount="0"
                                    DataSourceID="sdsClaimHdrs" DataKeyNames="clmHdrId,clmRef,patientName">
                                    <ItemTemplate>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <table runat="server">
                                            <tr>
                                                <td valign="top" width="40px" style="padding-left: 10px; padding-right: 10px">
                                                    <asp:ImageButton ID="imgSearchClms" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Search Claim Ref" OnClientClick="return imgSearchClms_OnClientClick(this);" />
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblClaimRef" runat="server" Text="Claim Ref"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblPatient" runat="server" Text="Patient"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblFormType" runat="server" Text="Form Type"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top" width="40px" style="padding-left: 10px; padding-right: 10px">
                                                </td>
                                                <td style="width: 200px">
                                                    <telerik:RadTextBox ID="rtbClaimRef" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Text='<%#Eval("clmRef")%>' onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true"
                                                        TabIndex="1" Width="180px">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 280px">
                                                    <telerik:RadTextBox ID="rtbPatient" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Text='<%#Eval("patientName")%>' onkeydown="PreventBackSpaceTemp(this, event);"
                                                        TabIndex="2" Width="260px" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbFormType" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="130px"
                                                        TabIndex="3" Text='<%#Eval("frm_typ_code")%>'>
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" width="40px" style="padding-left: 10px; padding-right: 10px">
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblDosFrom" runat="server" Text="Dos From"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblDosTo" runat="server" Text="Dos To"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblEdiClaimRef" runat="server" Text="Edi Claim Ref"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblNPFAmount" runat="server" Text="NPF Amount" Visible="false"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top" width="40px" style="padding-left: 10px; padding-right: 10px">
                                                </td>
                                                <td style="width: 97px" valign="top">
                                                    <telerik:RadTextBox ID="rtbDosFrom" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        TabIndex="4" onkeydown="PreventBackSpaceTemp(this, event);" Width="80px" ReadOnly="true"
                                                        Text='<%#Eval("dos_from")%>' Style="text-align: center">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 100px" valign="top">
                                                    <telerik:RadTextBox ID="rtbDosTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        TabIndex="5" onkeydown="PreventBackSpaceTemp(this, event);" Width="80px" ReadOnly="true"
                                                        Text='<%#Eval("dos_to")%>' Style="text-align: center">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 280px" valign="top">
                                                    <telerik:RadTextBox ID="rtbEdiClaimRef" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        TabIndex="6" Width="260px" Text='<%#Bind("edi_claim_ref")%>' MaxLength="50">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfvEdiClaimRef" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvEdiClaimRef" runat="server" ControlToValidate="rtbEdiClaimRef"
                                                        Display="Dynamic" ErrorMessage="Please enter Edi Claim Ref" ForeColor="Red" ValidationGroup="valClmHdrs"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbHdrNPFAmount" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Visible="false" Width="130px" MaxLength="10" NumberFormat-DecimalDigits="2" TabIndex="7"
                                                        Text='<%#Bind("repriced_rate","{0:n2}")%>' Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvHdrNPFAmount" runat="server" ForeColor="Red" Text="*" Visible="false"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvHdrNPFAmount" runat="server" ControlToValidate="rntbHdrNPFAmount"
                                                        Display="Dynamic" ErrorMessage="Please enter NPF Amount" ForeColor="Red" ValidationGroup="valClmHdrs"
                                                        Visible="false"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td align="center" style="width: 700px">
                                                    <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" CommandName="Update"
                                                        TabIndex="8" ToolTip="Update" ValidationGroup="valClmHdrs">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                        TabIndex="9" ToolTip="Cancel">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </EditItemTemplate>
                                    <EmptyDataTemplate>
                                        <table runat="server">
                                            <tr>
                                                <td valign="top" width="40px" style="padding-left: 10px; padding-right: 10px">
                                                    <asp:ImageButton ID="imgSearchClms" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Search Claim Ref" OnClientClick="return imgSearchClms_OnClientClick(this);" />
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblClaimRef" runat="server" Text="Claim Ref"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblPatient" runat="server" Text="Patient"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblFormType" runat="server" Text="Form Type"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top" width="40px" style="padding-left: 10px; padding-right: 10px">
                                                </td>
                                                <td style="width: 200px">
                                                    <telerik:RadTextBox ID="rtbClaimRef" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="180px"
                                                        TabIndex="1">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 280px">
                                                    <telerik:RadTextBox ID="rtbPatient" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" Width="260px" ReadOnly="true"
                                                        TabIndex="2">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbFormType" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="130px"
                                                        TabIndex="3">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td valign="top" width="40px" style="padding-left: 10px; padding-right: 10px">
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblDosFrom" runat="server" Text="Dos From"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblDosTo" runat="server" Text="Dos To"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblEdiClaimRef" runat="server" Text="Edi Claim Ref"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblNPFAmount" runat="server" Text="NPF Amount"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top" width="40px" style="padding-left: 10px; padding-right: 10px">
                                                </td>
                                                <td style="width: 97px">
                                                    <telerik:RadTextBox ID="rtbDosFrom" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" Width="80px" ReadOnly="true" TabIndex="4">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 100px">
                                                    <telerik:RadTextBox ID="rtbDosTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" Width="80px" ReadOnly="true" TabIndex="5">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="width: 280px">
                                                    <telerik:RadTextBox ID="rtbEdiClaimRef" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Width="260px" TabIndex="6">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <telerik:RadNumericTextBox ID="rntbHdrNPFAmount" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Width="130px" MaxLength="10" NumberFormat-DecimalDigits="2" TabIndex="7" Style="text-align: right;">
                                                    </telerik:RadNumericTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </EmptyDataTemplate>
                                </telerik:RadDataForm>
                                <asp:SqlDataSource ID="sdsClaimHdrs" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                                    ch.clm_hdr_id clmHdrId
	                                                    , ch.claim_ref clmRef
                                                        , TO_CHAR (ch.dos_from, 'MM-DD-RRRR') dos_from
                                                        , TO_CHAR (ch.dos_to, 'MM-DD-RRRR') dos_to	                                                    	                                                    
	                                                    , ch.edi_claim_ref
	                                                    , cft.frm_typ_code
	                                                    , pty_pkg.get_pty_name(ch.patient_pty_id) patientName
                                                        , ( SELECT
	                                                            repriced_rate
                                                            FROM 
	                                                            claim_npf
                                                            WHERE 
	                                                            clm_hdr_id = ch.clm_hdr_id ) repriced_rate
                                                    FROM
	                                                    claim_hdrs ch
	                                                    JOIN claim_form_types cft ON ( cft.frm_typ_id = ch.frm_typ_id )
                                                    WHERE
	                                                    ch.clm_hdr_id = :P_CLM_HDR_ID ">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfClmHdrId" DbType="Int32" Name="P_CLM_HDR_ID" PropertyName="Value"
                                            DefaultValue="0" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwClaimRef" runat="server" Width="460px" Behaviors="Close, Move"
                                    AutoSize="true" Modal="true" Title="Claim Ref" VisibleStatusbar="false" KeepInScreenBounds="true">
                                    <ContentTemplate>
                                        <table id="tblClaimRef" runat="server">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgClaimRef" runat="server" AllowFilteringByColumn="true" AutoGenerateColumns="false"
                                                        GridLines="None" AllowMultiRowSelection="false" Width="440px" AllowPaging="true"
                                                        PagerStyle-AlwaysVisible="true" PageSize="50" PagerStyle-Mode="NumericPages"
                                                        PagerStyle-PageButtonCount="10">
                                                        <ClientSettings>
                                                            <ClientEvents OnCommand="rgClaimRef_OnCommand" OnRowSelected="rgClaimRef_OnRowSelected"
                                                                OnGridCreated="rgClaimRef_OnGridCreated" />
                                                            <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="false" CommandItemDisplay="None"
                                                            ClientDataKeyNames="clm_hdr_id,claim_ref,patientName,frm_typ_code">
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No records to display.
                                                                </center>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridClientSelectColumn UniqueName="Select">
                                                                    <HeaderStyle Width="30px" HorizontalAlign="Center" />
                                                                    <ItemStyle Width="30px" HorizontalAlign="Center" />
                                                                </telerik:GridClientSelectColumn>
                                                                <telerik:GridBoundColumn DataField="claim_ref" FilterControlAltText="Filter claim_ref column"
                                                                    HeaderText="Claim Ref" ReadOnly="True" SortExpression="claim_ref" UniqueName="claim_ref"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                                    <HeaderStyle Width="140px" HorizontalAlign="Center" Font-Bold="True" Wrap="false" />
                                                                    <ItemStyle Width="140px" HorizontalAlign="Right" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="patientName" FilterControlAltText="Filter patientName column"
                                                                    HeaderText="Patient Name" ReadOnly="True" SortExpression="patientName" UniqueName="patientName"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                                    <HeaderStyle Width="250px" HorizontalAlign="Center" Font-Bold="True" Wrap="false" />
                                                                    <ItemStyle Width="250px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="padding-left: 607px">
                    <telerik:RadButton ID="rbShowNPF" runat="server" Text="Show NPF" TabIndex="10" OnClientClicking="rbShowNPF_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgEDIDownload" runat="server" Width="800px" AllowFilteringByColumn="false"
                                    GridLines="None">
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgEDIDownload_OnGridCreated" />
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" DataKeyNames="ctrl_num,patient_name,proc_cd,repriced_rate">
                                        <CommandItemTemplate>
                                            <table>
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblEDIDownload" runat="server" Text="EDI Download Data"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.
                                            </center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="EDI Num">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCtrlNum" runat="server" SkinID="NoBold" Text='<%# Eval("ctrl_num") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Patient">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCtrlNum" runat="server" SkinID="NoBold" Text='<%# Eval("patient_name") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Proc Code">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCtrlNum" runat="server" SkinID="NoBold" Text='<%# Eval("proc_cd") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="NPF Amount">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCtrlNum" runat="server" SkinID="NoBold" Text='<%# Eval("repriced_rate","{0:n2}") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgClaimDetails" runat="server" AllowAutomaticUpdates="true"
                                    AllowFilteringByColumn="false" DataSourceID="sdsClaimDetails" AllowSorting="true"
                                    Width="800px">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ValidationSettings ValidationGroup="valClmDetails" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgClaimDetails_OnGridCreated" />
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" EditMode="InPlace"
                                        AllowMultiColumnSorting="true" DataSourceID="sdsClaimDetails" DataKeyNames="clm_det_id,dos_from,dos_to,entered_prc_code,amount_charged,repriced_rate">
                                        <CommandItemTemplate>
                                            <table id="tblCommandtemplate" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <asp:Label ID="lblHCFANPF" runat="server" Text="HCFA NPF"></asp:Label>
                                                    </td>
                                                    <td style="white-space: nowrap;" align="right" width="70px">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                            CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap;" align="right" width="63px">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ForeColor="White"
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
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.
                                            </center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditClaims">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn HeaderText="DOS From" DataField="dos_from" FilterControlAltText="Filter dos_from column"
                                                SortExpression="dos_from" UniqueName="dos_from" DataType="System.DateTime" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblrgDosFrom" runat="server" SkinID="NoBold" Text='<%# Eval("dos_from") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="DOS To" DataField="dos_to" FilterControlAltText="Filter dos_to column"
                                                SortExpression="dos_to" UniqueName="dos_to" DataType="System.DateTime" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblrgDosTo" runat="server" SkinID="NoBold" Text='<%# Eval("dos_to") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Proc Code" DataField="entered_prc_code" FilterControlAltText="Filter entered_prc_code column"
                                                SortExpression="entered_prc_code" UniqueName="entered_prc_code" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblrgProcCode" runat="server" SkinID="NoBold" Text='<%# Eval("entered_prc_code") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Charge Amt" DataField="amount_charged" FilterControlAltText="Filter amount_charged column"
                                                SortExpression="amount_charged" UniqueName="amount_charged" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblrgChargeAmt" runat="server" SkinID="NoBold" Text='<%# Eval("amount_charged","{0:n2}") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="NPF Amount" DataField="repriced_rate" FilterControlAltText="Filter repriced_rate column"
                                                SortExpression="repriced_rate" UniqueName="repriced_rate" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblrgNPFAmt" runat="server" SkinID="NoBold" Text='<%# Eval("repriced_rate","{0:n2}") %>'></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbNPFAmount" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Width="90px" MaxLength="10" NumberFormat-DecimalDigits="2" TabIndex="11" Style="text-align: right;"
                                                        Text='<%# Bind("repriced_rate","{0:n2}") %>'>
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfvNPFAmount" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvNPFAmount" runat="server" ControlToValidate="rntbNPFAmount"
                                                        Display="Dynamic" ErrorMessage="Please enter NPF Amount" ForeColor="Red" ValidationGroup="valClmDetails"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="110px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsClaimDetails" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                        cd.clm_det_id
                                            , TO_CHAR (cd.dos_from, 'MM-DD-RRRR') dos_from	
                                            , TO_CHAR (cd.dos_to, 'MM-DD-RRRR') dos_to                                        	                                        
	                                        , cd.entered_prc_code
	                                        , cd.amount_charged
                                            , ( SELECT
	                                                repriced_rate
                                                FROM 
	                                                claim_detail_npf
                                                WHERE 
	                                                clm_det_id = cd.clm_det_id ) repriced_rate
                                        FROM
	                                        claim_details cd
                                        WHERE
	                                        clm_hdr_id = :P_CLM_HDR_ID
                                        ORDER BY
	                                        cd.clm_line_order">
                                    <SelectParameters>
                                        <asp:ControlParameter ControlID="hfClmHdrId" DbType="Int32" Name="P_CLM_HDR_ID" PropertyName="Value"
                                            DefaultValue="0" />
                                    </SelectParameters>
                                </asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfClmHdrId" runat="server" />
                    <asp:HiddenField ID="hfFrmTypCode" runat="server" />
                    <asp:Button ID="btnClick" runat="server" Style="display: none" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
