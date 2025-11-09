<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UWDiagnosiscodes.aspx.vb"
    Inherits="Admin_UWDiagnosiscodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmDiagnosis" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <asp:HiddenField ID="hfPrecertID" runat="server" />
    <telerik:RadScriptBlock ID="rsbScriptblck" runat="server">
        <script type="text/javascript">



            function rgDiagnosis_OnGridCreated(sender, args) {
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


                var scrollArea = $find("<%= rgDiagnosis.ClientID %>").GridDataDiv;
                var provdecidedHt = browserWinHeight - 200;

                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgDiagnosis.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                    }
                }
                //while scrolling row click
                if ($find("<%= rgDiagnosis.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgDiagnosis.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }




            function rcbCode_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();

                if ($find(sender.get_id().replace("rcbCode", "rcbIcdType")) != null) {
                    args.get_context()["IcdType"] = $find(sender.get_id().replace("rcbCode", "rcbIcdType")).get_value();
                }
                else {
                    args.get_context()["IcdType"] = document.getElementById(sender.get_id().replace("rcbCode", "lbIcdType")).innerHTML;
                }

            }

            function rcbCode_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        var item = sender.findItemByValue(sender.get_value());
                        if (item != null) {
                        }
                    }
                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Problem in getting Diagnosis Code. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_selectedItem() != null) {
                    sender.set_text(sender.get_selectedItem().get_attributes().getAttribute("DX_CODE"))

                }

            }

            function rcbCode_OnClientSelectedIndexChanged(sender, args) {
                var dx_code;
                var description;
                dx_code = sender.get_selectedItem().get_attributes().getAttribute("DX_CODE");
                description = sender.get_selectedItem().get_attributes().getAttribute("DESCRIPTION");

                var Ctrldsec = sender.get_id().replace("rcbCode", "lblEditDescription");
                document.getElementById(Ctrldsec).innerHTML = description;
                document.getElementById('<%= hfDX_ID.ClientID %>').value = sender.get_value();

            }




            function rcbIcdType_OnClientSelectedIndexChanged(sender, args) {
                document.getElementById("<%= hfIcdType.clientID%>").value = sender.get_value();

            }

            function rgDiagnosis_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("vgDiagnosis")) {
                        args.set_cancel(true);
                    }
                }
                else if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }
       
        </script>
    </telerik:RadScriptBlock>
    <telerik:RadAjaxLoadingPanel ID="ralpDiagnosisCode" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramDiagnosisCode" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblDiagnosiscode">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblDiagnosiscode" LoadingPanelID="ralpDiagnosisCode" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <asp:HiddenField ID="hfIcdType" runat="server" />
    <asp:HiddenField ID="hfDX_ID" runat="server" />
    <table id="tblDiagnosiscode" runat="server" width="100%" style="table-layout: fixed">
        <tr>
            <td>
                <telerik:RadGrid ID="rgDiagnosis" runat="server" AllowAutomaticDeletes="True" Font-Size="8pt"
                    Width="90%" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" AllowAutomaticInserts="True"
                    AllowAutomaticUpdates="True" DataSourceID="edsAccDiagnosis" GroupPanelPosition="Top"
                    ResolvedRenderMode="Classic" AllowSorting="True" AllowFilteringByColumn="false" AllowPaging ="true" PagerStyle-AlwaysVisible ="true" PageSize ="50">
                    <ValidationSettings ValidationGroup="vgDiagnosis" />
                    <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" EnablePostBackOnRowClick="false">
                        <ClientEvents OnCommand="rgDiagnosis_OnCommand" OnGridCreated="rgDiagnosis_OnGridCreated" />
                        <Selecting AllowRowSelect="True" />
                        <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="UW_DX_CD_ID" DataSourceID="edsAccDiagnosis"
                        CommandItemDisplay="Top" EditMode="InPlace" Width="100%" AllowMultiColumnSorting="True">
                        <CommandItemSettings AddNewRecordText="Add Diagnosis Code" RefreshText="" />
                        <CommandItemTemplate>
                            <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Diagnosis Code"
                                            SkinID="NoBold"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                        <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                        <asp:LinkButton ID="lnkRptFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                    </td>
                                    <td align="right" width="20px" style="white-space: nowrap;">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                UniqueName="DiagnosisEdit">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="DIAGNOSIS_CODES.ICD_TYPE" FilterControlAltText="Filter DIAGNOSIS_CODES.ICD_TYPE column"
                                HeaderText="Icd Type" DataType="System.String" SortExpression="DIAGNOSIS_CODES.ICD_TYPE"
                                UniqueName="DIAGNOSIS_CODES.ICD_TYPE" AllowFiltering="true" AutoPostBackOnFilter="true"
                                FilterControlWidth="50%" CurrentFilterFunction="StartsWith">
                                <InsertItemTemplate>
                                    <telerik:RadComboBox ID="rcbIcdType" runat="server" OnClientSelectedIndexChanged="rcbIcdType_OnClientSelectedIndexChanged"
                                        Width="90%" ResolvedRenderMode="Classic" AutoPostBack="false" MarkFirstMatch="true" TabIndex ="1">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="ICD09" Value="ICD09" />
                                            <telerik:RadComboBoxItem runat="server" Text="ICD10" Value="ICD10" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfvIcdType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                    <asp:RequiredFieldValidator ID="rfvIcdType" runat="server" ControlToValidate="rcbIcdType"
                                        ErrorMessage="Please select Icd Type" ForeColor="Red" ValidationGroup="vgDignosis"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </InsertItemTemplate>
                                <EditItemTemplate>
                                    <asp:Label ID="lbIcdType" SkinID="NoBold" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.ICD_TYPE") %>'></asp:Label>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lbIcdType" SkinID="NoBold" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.ICD_TYPE") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Wrap="False" Font-Bold="True" Width="20%" HorizontalAlign="Center" />
                                <ItemStyle Wrap="False" Width="20%" HorizontalAlign="left" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DIAGNOSIS_CODES.DX_CODE" FilterControlAltText="Filter DIAGNOSIS_CODES.DX_CODE column"
                                HeaderText="Code" SortExpression="DIAGNOSIS_CODES.DX_CODE" UniqueName="DIAGNOSIS_CODES.DX_CODE"
                                AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlWidth="50%" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbCode" runat="server" AppendDataBoundItems="true" Width="150px" TabIndex ="2"
                                        DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true" DataTextField="DX_CODE"
                                        OnClientItemsRequesting="rcbCode_OnClientItemsRequesting" OnClientItemsRequested="rcbCode_OnClientItemsRequested"
                                        OnClientSelectedIndexChanged="rcbCode_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbCode_OnClientDropDownClosed"
                                        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblCode" runat="server" Text="Code"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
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
                                       <td align="left">
                                           #= Attributes.DESCRIPTION #
                                       </td>
                                       </tr>
                                       </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetDiagnosisCode">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfvDxcode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                    <asp:RequiredFieldValidator ID="rfvdxcode" runat="server" ControlToValidate="rcbCode"
                                        ErrorMessage="Please select dxcode" ForeColor="Red" ValidationGroup="vgDiagnosis"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lbldxcode" SkinID="NoBold" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.DX_CODE") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Width="20%" HorizontalAlign="Center" Wrap="false" />
                                <ItemStyle Width="20%" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DIAGNOSIS_CODES.DESCRIPTION" FilterControlAltText="Filter DIAGNOSIS_CODES.DESCRIPTION column"
                                HeaderText="Description" SortExpression="DIAGNOSIS_CODES.DESCRIPTION" UniqueName="DIAGNOSIS_CODES.DESCRIPTION"
                                AutoPostBackOnFilter="true" FilterControlWidth="400px" AllowSorting="true" AllowFiltering="true"
                                CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <asp:Label ID="lblEditDescription" MaxLength="255" runat="server" SkinID="NoBold"
                                        Text='<%# Eval("DIAGNOSIS_CODES.DESCRIPTION") %>'></asp:Label></EditItemTemplate>
                                <InsertItemTemplate>
                                    <asp:Label ID="lblEditDescription" MaxLength="255" runat="server" SkinID="NoBold"></asp:Label></InsertItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblItemTermDesc" MaxLength="255" runat="server" Text='<%# Eval("DIAGNOSIS_CODES.DESCRIPTION") %>'
                                        SkinID="NoBold"></asp:Label></ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" Width="55%" VerticalAlign="Top" Font-Bold="true" />
                                <ItemStyle HorizontalAlign="Left" Width="55%" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Diagnosiscode- {0}?"
                                UniqueName="DiagnosisDeleteColumn" ConfirmTextFields="DIAGNOSIS_CODES.ICD_TYPE">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                            </telerik:GridButtonColumn>
                        </Columns>
                        <EditFormSettings>
                            <EditColumn UniqueName="DiagnosisEdit" FilterControlAltText="Filter DiagnosisEdit column">
                            </EditColumn>
                        </EditFormSettings>
                    </MasterTableView>
                    <HeaderStyle Font-Bold="True" HorizontalAlign="Left"></HeaderStyle>
                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left"></ItemStyle>
                </telerik:RadGrid>
            </td>
        </tr>
        <tr>
            <td align="center">
                <asp:Label ID="lblDiagnosisErrMsg" runat="server" ForeColor="Red" Text=""></asp:Label>
            </td>
        </tr>
    </table>
    </form>
    <asp:EntityDataSource ID="edsAccDiagnosis" runat="server" 
        DefaultContainerName="AdminUnderWritingEntities" EnableDelete="True" EnableFlattening="False"
        EnableInsert="True" EnableUpdate="True" EntitySetName="UW_DX_CODES" Include="DIAGNOSIS_CODES">
        <InsertParameters>
            <asp:ControlParameter ControlID="hfDX_ID" Name="DX_ID" PropertyName="value" DbType="Int32" />
        </InsertParameters>
        <UpdateParameters>
            <asp:ControlParameter ControlID="hfDX_ID" Name="DX_ID" PropertyName="value" DbType="Int32" />
        </UpdateParameters>
    </asp:EntityDataSource>
</body>
</html>
