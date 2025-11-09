<%@ Page Language="VB" AutoEventWireup="false" CodeFile="DiagnosisVerificationRules.aspx.vb"
    Inherits="Admin_DiagnosisVerificationRules" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmDagvrtRules" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmDagVertRules" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpDgVtRul" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampDgVtRul" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tb1Diagnosis">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tb1Diagnosis" LoadingPanelID="ralpDgVtRul" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rbScriptblck" runat="server">
            <script language="javascript" type="text/javascript">
                var alertFlag = "YES";
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgBenDxVryRules_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 160;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgBenDxVryRules").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgBenDxVryRules").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rcbDxCde_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["uptoDXID"] = document.getElementById(sender.get_id().replace("rcbDxCde", "hfUptoDxID")).value;

                    if ($find(sender.get_id().replace("rcbDxCde", "rcbIcdType")) != null) {
                        args.get_context()["IcdType"] = $find(sender.get_id().replace("rcbDxCde", "rcbIcdType")).get_value();
                    }
                    else {
                        args.get_context()["IcdType"] = document.getElementById(sender.get_id().replace("rcbDxCde", "lbIcdType")).innerHTML;
                    }
                }

                function Diagnosis_OnClientItemsRequested(sender, args) {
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
                                sender.get_items().clear();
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


                function rcbDxCde_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbDxCde", "lblDesDigDesc")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("description");
                        document.getElementById(sender.get_id().replace("rcbDxCde", "hfFrmDxID")).value = sender.get_value();
                    }
                }

                function rcbDxCde_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbDxCde", "lblDesDigDesc")).innerHTML = "";
                    }
                }

                function rcbUpCde_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["FromDXID"] = document.getElementById(sender.get_id().replace("rcbUpCde", "hfFrmDxID")).value;

                    if ($find(sender.get_id().replace("rcbUpCde", "rcbIcdType")) != null) {
                        args.get_context()["IcdType"] = $find(sender.get_id().replace("rcbUpCde", "rcbIcdType")).get_value();
                    }
                    else {
                        args.get_context()["IcdType"] = document.getElementById(sender.get_id().replace("rcbUpCde", "lbIcdType")).innerHTML;
                    }
                }


                function rcbUpCde_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbUpCde", "lblEditDescription")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("description");
                        document.getElementById(sender.get_id().replace("rcbUpCde", "hfUptoDxID")).value = sender.get_value();
                    }
                }

                function rcbUpCde_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbUpCde", "lblEditDescription")).innerHTML = "";
                    }
                }

                function rcbIneCde_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbIneCde", "lblIneComment")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblItInComm").innerHTML;
                    }
                }

                function rcbIneCde_OnClientDropDownClosed(sender, args) {
                    if (sender.get_selectedItem() == null) {
                        document.getElementById(sender.get_id().replace("rcbIneCde", "lblIneComment")).innerHTML = "";
                    }
                }


                function rgBenDxVryRules_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgDgVrtRle")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }

                function Diagnosis_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                        args.set_cancel(true);
                    }
                }

                function rcbIcdTypeEdit_OnClientSelectedIndexChanged(sender, args) {
                    $find(sender.get_id().replace("rcbIcdType", "rcbDxCde")).set_text("");
                    $find(sender.get_id().replace("rcbIcdType", "rcbUpCde")).set_text("");
                    document.getElementById(sender.get_id().replace("rcbIcdType", "hfUptoDxID")).value = "";
                    document.getElementById(sender.get_id().replace("rcbIcdType", "hfFrmDxID")).value = "";
                    document.getElementById(sender.get_id().replace("rcbIcdType", "lblDesDigDesc")).innerHTML = "";
                    document.getElementById(sender.get_id().replace("rcbIcdType", "lblEditDescription")).innerHTML = "";
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tb1Diagnosis" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgBenDxVryRules" runat="server" AllowAutomaticDeletes="True"
                        AllowSorting="true" AllowFilteringByColumn="false" Width="100%" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" DataSourceID="edsBenDxVerifyRules" GridLines="None">
                        <ValidationSettings ValidationGroup="vgDgVrtRle" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="2" />
                            <ClientEvents OnGridCreated="rgBenDxVryRules_OnGridCreated" OnCommand="rgBenDxVryRules_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="BENDX_VER_ID" DataSourceID="edsBenDxVerifyRules"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true" HeaderStyle-Font-Bold="true">
                            <CommandItemSettings RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Diagnosis Verification Rule" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkDiagnosisRules" runat="server" Text="Add Diagnosis Verification Rule"
                                                ToolTip="Add Diagnosis Verification Rule" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                Visible="true">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="DgVrtRulesEdit">
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="70px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="DIAGNOSIS_CODES.ICD_TYPE" FilterControlAltText="Filter DIAGNOSIS_CODES.ICD_TYPE column"
                                    HeaderText="Icd Type" DataType="System.String" SortExpression="DIAGNOSIS_CODES.ICD_TYPE"
                                    AutoPostBackOnFilter="true" UniqueName="DIAGNOSIS_CODES.ICD_TYPE">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbFilterIcdType" runat="server" Width="100%" OnClientKeyPressing="Diagnosis_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DIAGNOSIS_CODES.ICD_TYPE").CurrentFilterValue %>'
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbFilterIcdType_OnClientSelectedIndexChanged"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="ICD09" Value="ICD09" />
                                                <telerik:RadComboBoxItem runat="server" Text="ICD10" Value="ICD10" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbIcdType" runat="server">
                                            <script type="text/javascript">
                                                function rcbFilterIcdType_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("DIAGNOSIS_CODES.ICD_TYPE", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("DIAGNOSIS_CODES.ICD_TYPE", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbIcdType" runat="server" OnClientKeyPressing="Diagnosis_OnClientKeyPressing"
                                            OnClientSelectedIndexChanged="rcbIcdTypeEdit_OnClientSelectedIndexChanged" Width="70px"
                                            AutoPostBack="false" Filter="StartsWith" TabIndex="1" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            HighlightTemplatedItems="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="ICD09" Value="ICD09" />
                                                <telerik:RadComboBoxItem runat="server" Text="ICD10" Value="ICD10" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvIcdType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvIcdType" runat="server" ControlToValidate="rcbIcdType"
                                            ErrorMessage="Please select Icd Type" ForeColor="Red" ValidationGroup="vgDgVrtRle"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lbIcdType" SkinID="NoBold" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.ICD_TYPE") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lbIcdType" SkinID="NoBold" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.ICD_TYPE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle Width="100px" HorizontalAlign="left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DIAGNOSIS_CODES1.DX_CODE" FilterControlAltText="Filter DIAGNOSIS_CODES1.DX_CODE column"
                                    HeaderText="From DX" SortExpression="DIAGNOSIS_CODES1.DX_CODE" UniqueName="DIAGNOSIS_CODES1.DX_CODE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbDxCde" runat="server" EmptyMessage="Select" MarkFirstMatch="true"
                                            TabIndex="2" EnableLoadOnDemand="true" Filter="StartsWith" AutoPostBack="false"
                                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" AppendDataBoundItems="true"
                                            Width="80%" DropDownWidth="550px" OnClientItemsRequested="Diagnosis_OnClientItemsRequested"
                                            OnClientKeyPressing="Diagnosis_OnClientKeyPressing" Height="250px" OnClientItemsRequesting="rcbDxCde_OnClientItemsRequesting"
                                            OnClientSelectedIndexChanged="rcbDxCde_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbDxCde_OnClientDropDownClosed">
                                            <WebServiceSettings Path="DiagnosisVerificationRules.aspx" Method="FromGetDiagnosis">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 80px;" align="left">
                                                            <asp:Label ID="lblDgFrmCde" runat="server" Text="Code"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px;" align="left">
                                                            <asp:Label ID="lblDgFrmDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                       <table>
                                       <tr>
                                       <td align="left" style="width: 80px;">
                                           #= Text #
                                       </td>
                                       <td align="left"  style="width: 300px;">
                                           #= Attributes.description #
                                       </td>
                                       </tr>
                                       </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblFromCde" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvFromCde" runat="server" ControlToValidate="rcbDxCde"
                                            ErrorMessage="Please select From Dx" ForeColor="Red" ValidationGroup="vgDgVrtRle"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                        <asp:HiddenField ID="hfFrmDxID" runat="server" Value='<%# Eval("FROM_DX_ID") %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDxFrmCde" runat="server" Text='<%# Eval("DIAGNOSIS_CODES1.DX_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DIAGNOSIS_CODES.DX_CODE" FilterControlAltText="Filter DIAGNOSIS_CODES.DX_CODE column"
                                    HeaderText="Upto DX" SortExpression="DIAGNOSIS_CODES.DX_CODE" UniqueName="DIAGNOSIS_CODES.DX_CODE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbUpCde" runat="server" EmptyMessage="Select" MarkFirstMatch="true"
                                            TabIndex="3" EnableLoadOnDemand="true" AutoPostBack="false" Width="80%" OnClientItemsRequested="Diagnosis_OnClientItemsRequested"
                                            OnClientItemsRequesting="rcbUpCde_OnClientItemsRequesting" HighlightTemplatedItems="true"
                                            OnClientKeyPressing="Diagnosis_OnClientKeyPressing" Filter="StartsWith" Height="250px"
                                            OnClientDropDownClosed="rcbUpCde_OnClientDropDownClosed" DropDownWidth="550px"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbUpCde_OnClientSelectedIndexChanged">
                                            <WebServiceSettings Path="DiagnosisVerificationRules.aspx" Method="UptoDiagnosis">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 80px;">
                                                            <asp:Label ID="lblUpToCode" runat="server" Text="Code"></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 300px;">
                                                            <asp:Label ID="lblUptoDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                       <table>
                                       <tr>
                                       <td align="left" style="width: 80px;">
                                           #= Text #
                                       </td>
                                       <td align="left" style="width: 300px;">
                                           #= Attributes.description #
                                       </td>
                                       </tr>
                                       </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblUptoCde" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvUptoCde" runat="server" ControlToValidate="rcbUpCde"
                                            ErrorMessage="Please select Upto Dx" ForeColor="Red" ValidationGroup="vgDgVrtRle"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                        <asp:HiddenField ID="hfUptoDxID" runat="server" Value='<%# Eval("UPTO_DX_ID") %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDxUpCde" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.DX_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SEX" FilterControlAltText="Filter SEX column"
                                    AutoPostBackOnFilter="true" HeaderText="Sex" SortExpression="SEX" UniqueName="SEX">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSex" runat="server" Width="100%" OnClientKeyPressing="Diagnosis_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SEX").CurrentFilterValue %>'
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbSex_OnClientSelectedIndexChanged"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="No Filter" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="ALL" Value="A" />
                                                <telerik:RadComboBoxItem runat="server" Text="MALE" Value="M" />
                                                <telerik:RadComboBoxItem runat="server" Text="FEMALE" Value="F" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbSex" runat="server">
                                            <script type="text/javascript">
                                                function rcbSex_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("SEX", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("SEX", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbSex" runat="server" SelectedValue='<%# Bind("SEX") %>'
                                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                            Filter="StartsWith" OnClientKeyPressing="Diagnosis_OnClientKeyPressing" TabIndex="4"
                                            Width="70px" AppendDataBoundItems="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="ALL" Value="A" />
                                                <telerik:RadComboBoxItem runat="server" Text="MALE" Value="M" />
                                                <telerik:RadComboBoxItem runat="server" Text="FEMALE" Value="F" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblSex" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvSx" runat="server" ControlToValidate="rcbSex"
                                            ErrorMessage="Please select Sex" ForeColor="Red" ValidationGroup="vgDgVrtRle"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBeSex" runat="server" Text='<%# IIF(Eval("SEX")="M", "MALE",IIF(Eval("SEX")="F","FEMALE","ALL")) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="UPTO_THIS_AGE" FilterControlAltText="Filter UPTO_THIS_AGE column"
                                    HeaderText="Upto This Age" SortExpression="UPTO_THIS_AGE" UniqueName="UPTO_THIS_AGE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbUpThisAge" runat="server" Text='<%# Bind("UPTO_THIS_AGE") %>'
                                            EnabledStyle-HorizontalAlign="Right" TabIndex="5" Type="Number" MaxLength="3"
                                            NumberFormat-DecimalDigits="0" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblUpAge" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvUpAge" runat="server" ControlToValidate="rntbUpThisAge"
                                            ErrorMessage="Please enter Upto This Age" ForeColor="Red" ValidationGroup="vgDgVrtRle"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUptoAge" runat="server" Text='<%# Eval("UPTO_THIS_AGE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AFTER_THIS_AGE" AutoPostBackOnFilter="true"
                                    FilterControlAltText="Filter AFTER_THIS_AGE column" HeaderText="After This Age"
                                    SortExpression="AFTER_THIS_AGE" UniqueName="AFTER_THIS_AGE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbAftAge" runat="server" Text='<%# Bind("AFTER_THIS_AGE") %>'
                                            EnabledStyle-HorizontalAlign="Right" TabIndex="6" Type="Number" MaxLength="3"
                                            NumberFormat-DecimalDigits="0" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblAfterAge" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAfterAge" runat="server" ControlToValidate="rntbAftAge"
                                            ErrorMessage="Please enter After This Age" ForeColor="Red" ValidationGroup="vgDgVrtRle"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAftAge" runat="server" Text='<%# Eval("AFTER_THIS_AGE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INELIGIBLE_CODES.INE_CODE" FilterControlAltText="Filter INELIGIBLE_CODES.INE_CODE column"
                                    HeaderText="Inel Code" SortExpression="INELIGIBLE_CODES.INE_CODE" UniqueName="INELIGIBLE_CODES.INE_CODE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbIneCde" runat="server" SelectedValue='<%# Bind("INE_ID") %>'
                                            EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" TabIndex="7"
                                            AppendDataBoundItems="true" DropDownWidth="550px" DataSourceID="edsIneligibleCodes"
                                            DataTextField="INE_CODE" Width="70px" DataValueField="INE_ID" EmptyMessage="Select"
                                            OnClientDropDownClosed="rcbIneCde_OnClientDropDownClosed" HighlightTemplatedItems="true"
                                            OnClientKeyPressing="Diagnosis_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            OnClientSelectedIndexChanged="rcbIneCde_OnClientSelectedIndexChanged">
                                            <HeaderTemplate>
                                                <table width="550px">
                                                    <tr>
                                                        <td align="left" style="width: 100px;" valign="top">
                                                            <asp:Label ID="lblInCde" runat="server" Text="Code"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top">
                                                            <asp:Label ID="lblInComm" runat="server" Text="Comments"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px;" valign="top">
                                                            <asp:Label ID="lblItInCde" runat="server" SkinID="NoBold" Text='<%# Eval("INE_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top">
                                                            <asp:Label ID="lblItInComm" runat="server" SkinID="NoBold" Text='<%# Eval("INE_COMMENT") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblIneCde" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvIneCde" runat="server" ControlToValidate="rcbIneCde"
                                            ErrorMessage="Please select Ineligible Code" ForeColor="Red" ValidationGroup="vgDgVrtRle"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblIneCde" runat="server" Text='<%# Eval("INELIGIBLE_CODES.INE_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INELIGIBLE_CODES.INE_COMMENT" FilterControlAltText="Filter INE_COMMENT column"
                                    AutoPostBackOnFilter="true" HeaderText="Inel Comment" SortExpression="INELIGIBLE_CODES.INE_COMMENT"
                                    UniqueName="INELIGIBLE_CODES.INE_COMMENT" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblIneComment" runat="server" SkinID="NoBold" Text='<%#Eval("INELIGIBLE_CODES.INE_COMMENT")%>'></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblIneComment" runat="server" SkinID="NoBold"></asp:Label></InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblInComment" runat="server" SkinID="NoBold" Text='<%#Eval("INELIGIBLE_CODES.INE_COMMENT")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="300px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DIAGNOSIS_CODES1.DESCRIPTION" FilterControlAltText="Filter DIAGNOSIS_CODES1.DESCRIPTION column"
                                    HeaderText="From DX Desc" SortExpression="DIAGNOSIS_CODES1.DESCRIPTION" UniqueName="DIAGNOSIS_CODES1.DESCRIPTION"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblDesDigDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DIAGNOSIS_CODES1.DESCRIPTION") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblDesDigDesc" runat="server" SkinID="NoBold"></asp:Label></InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDesDigDesc" runat="server" SkinID="NoBold" Text='<%#Eval("DIAGNOSIS_CODES1.DESCRIPTION")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="250px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn HeaderText="Upto DX Desc" DataField="DIAGNOSIS_CODES.DESCRIPTION"
                                    AutoPostBackOnFilter="true" SortExpression="DIAGNOSIS_CODES.DESCRIPTION" FilterControlAltText="Filter DIAGNOSIS_CODES.DESCRIPTION column"
                                    UniqueName="DIAGNOSIS_CODES.DESCRIPTION" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DIAGNOSIS_CODES.DESCRIPTION") %>'></asp:Label></EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblEditDescription" runat="server" SkinID="NoBold"></asp:Label></InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblItemTermDesc" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label></ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="250px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                    UniqueName="DgVrtRulesDelete" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Icd Type - {0}?"
                                    ConfirmTextFields="DIAGNOSIS_CODES.ICD_TYPE">
                                    <HeaderStyle Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsBenDxVerifyRules" runat="server" DefaultContainerName="ClaimCodesEntities"
                        ConnectionString="name=ClaimCodesEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="BEN_DX_VERIFY_RULES" Include="DIAGNOSIS_CODES,DIAGNOSIS_CODES1,INELIGIBLE_CODES">
                        <InsertParameters>
                            <asp:Parameter Name="UPTO_DX_ID" DbType="Int32" />
                            <asp:Parameter Name="FROM_DX_ID" DbType="Int32" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="UPTO_DX_ID" DbType="Int32" />
                            <asp:Parameter Name="FROM_DX_ID" DbType="Int32" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsIneligibleCodes" runat="server" DefaultContainerName="ClaimCodesEntities"
                        ConnectionString="name=ClaimCodesEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="INELIGIBLE_CODES" OrderBy="it.INE_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
