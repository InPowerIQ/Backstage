<%@ Page Language="VB" AutoEventWireup="false" CodeFile="COBRALetterTypes.aspx.vb"
    Inherits="Admin_COBRALetterTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="fmCobraLetterTypes" runat="server">
        <telerik:RadScriptManager ID="rsmCobraLetterTypes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbCobraLetterTypes" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }


                function rgCobraLetterTypes_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (195 > dataHeight) {

                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (340 * 0.6) + "px";
                    }
                    if ($find("<%= rgCobraLetterTypes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgCobraLetterTypes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpCobraLetterTypes" runat="server" Visible="true">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCobraLetterTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCobraLetterTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCobraLetterTypes" LoadingPanelID="ralpCobraLetterTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <div>
            <table id="tblCobraLetterTypes" runat="server">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgCobraLetterTypes" runat="server" CellSpacing="0" DataSourceID="edsCobraLetterTypes"
                            GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                            AllowSorting="True" AllowFilteringByColumn="false" Width="80%">
                            <ValidationSettings ValidationGroup="vgCobraLetterTypes" />
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgCobraLetterTypes_OnGridCreated" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CBR_LET_ID"
                                DataSourceID="edsCobraLetterTypes" EditMode="InPlace" InsertItemPageIndexAction="ShowItemOnFirstPage"
                                AllowMultiColumnSorting="True">
                                <RowIndicatorColumn Visible="False">
                                </RowIndicatorColumn>
                                <ExpandCollapseColumn Created="True">
                                </ExpandCollapseColumn>
                                <CommandItemSettings AddNewRecordText="Add COBRA Letter Type" />
                                <CommandItemTemplate>
                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add COBRA Letter Type" CommandName="InitInsert" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add COBRA Letter Type"
                                                    SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap;">
                                                <asp:CheckBox ID="cbShowall" runat="server" AutoPostBack="true" OnCheckedChanged="cbShowall_CheckedChanged"/>
                                            </td>
                                            <td align="right" style="white-space: nowrap;width: 10px">
                                                <asp:Label ID="lblShowAll" runat="server" Text="Show All?" SkinID="NoBold"></asp:Label>
                                            </td>
                                            <td align="right" style="white-space: nowrap;width: 60px">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="width: 58px; white-space: nowrap">
                                                <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter CobraLetterTypeEditColumn column"
                                        InsertText="Save" UpdateText="Update" UniqueName="EditCommandColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="False" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="False" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="CBR_LET_CODE" FilterControlAltText="Filter CBR_LET_CODE column"
                                        HeaderText="Code" SortExpression="CBR_LET_CODE" UniqueName="CBR_LET_CODE" FilterControlWidth="65%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbCode" runat="server" Style="text-transform: uppercase"
                                                Text='<%# Bind("CBR_LET_CODE") %>' MaxLength="10" TabIndex="1" Width="70%">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                                ErrorMessage="Please enter Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgCobraLetterTypes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("CBR_LET_CODE") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="14%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="14%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                        FilterControlWidth="90%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbDescription" runat="server" Width="90%" Style="text-transform: uppercase"
                                                Text='<%# Bind("DESCRIPTION") %>' TabIndex="2" MaxLength="60">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="37%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="37%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText="Offer Plan?" DataField="OFFER_PLANS" FilterControlAltText="Filter OFFER_PLANS column"
                                        UniqueName="OFFER_PLANS" AllowFiltering="True" FilterControlWidth="70%" SortExpression="OFFER_PLANS"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbOfferPlan" runat="server" SelectedValue='<%# Bind("OFFER_PLANS") %>'
                                                Width="78%" EmptyMessage="Select" TabIndex="3">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="None" Value="N" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Cobra Plans" Value="C" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Regular" Value="R" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvOfferPlan" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvOfferPlan" runat="server" ErrorMessage="Please select Offer Plan"
                                                Display="Dynamic" ForeColor="Red" ControlToValidate="rcbOfferPlan" ValidationGroup="vgCobraLetterTypes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblOfferPlan" runat="server" SkinID="NoBold" Text='<%# IIF(Eval("OFFER_PLANS")="N","None",IIF(Eval("OFFER_PLANS")="C","Cobra Plans","Regular")) %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="17%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="17%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="RDF_NAME" FilterControlAltText="Filter RDF_NAME column"
                                        HeaderText="RDF Filename" SortExpression="RDF_NAME" UniqueName="RDF_NAME" FilterControlWidth="75%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbRDFfilename" runat="server" Style="text-transform: uppercase"
                                                Width="78%" Text='<%# Bind("RDF_NAME") %>' MaxLength="80" TabIndex="4">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvRDFfilename" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvRDFfilename" runat="server" ControlToValidate="rtbRDFfilename"
                                                ErrorMessage="Please enter RDF Filename" ForeColor="Red" Display="Dynamic" ValidationGroup="vgCobraLetterTypes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblRDFfilename" runat="server" SkinID="NoBold" Text='<%# Eval("RDF_NAME") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="26%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="26%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TRDX_NAME" FilterControlAltText="Filter TRDX_NAME column" HeaderText="TRDX Filename" SortExpression="TRDX_NAME"
                                        FilterControlWidth="75%" UniqueName="TRDX_NAME" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbTrdxName" runat="server" MaxLength="80" Width="90%" TabIndex="5"
                                                Text='<%# Bind("TRDX_NAME") %>'>
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfTrdxName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvTrdxName" runat="server" ControlToValidate="rtbTrdxName"
                                                ErrorMessage="Please enter TRDX Filename" ForeColor="Red" Display="Dynamic" ValidationGroup="vgCobraLetterTypes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTrdxName" runat="server" SkinID="NoBold" Text='<%# Eval("TRDX_NAME") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="25%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="25%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="CALLING_TYPE" FilterControlAltText="Filter CALLING_TYPE column" HeaderText="Calling Type" FilterControlWidth="70%"
                                        SortExpression="CALLING_TYPE" UniqueName="CALLING_TYPE" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbCallingType" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                AppendDataBoundItems="true" Width="70px" DropDownWidth="70px" SelectedValue='<%# Bind("CALLING_TYPE") %>'
                                                EmptyMessage="select" TabIndex="6" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="RDF" Value="RDF" />
                                                    <telerik:RadComboBoxItem runat="server" Text="TRDX" Value="TRDX" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfCallingType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvCallingType" runat="server" ControlToValidate="rcbCallingType"
                                                ErrorMessage="Please select Calling Type" ForeColor="Red" Display="Dynamic" ValidationGroup="vgCobraLetterTypes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblCallingType" runat="server" SkinID="NoBold" Text='<%# Eval("CALLING_TYPE") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="12%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="12%" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="CBR_LET_CODE"
                                        FilterControlAltText="Filter column column" UniqueName="DeleteCommandColumn"
                                        ConfirmTextFormatString="Are you sure want to delete the Code - {0}?">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                                <EditFormSettings>
                                    <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="CobraLetterTypeEditColumn">
                                    </EditColumn>
                                </EditFormSettings>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:EntityDataSource ID="edsCobraLetterTypes" runat="server" ConnectionString="name=GeneralEntities"
                            DefaultContainerName="GeneralEntities" EnableDelete="True" EnableFlattening="False"
                            EnableInsert="True" EnableUpdate="True" EntitySetName="COBRA_LETTER_TYPES" OrderBy="it.CBR_LET_CODE"
                            OnInserting="edsCobraLetterTypes_CUDFunction" OnUpdating="edsCobraLetterTypes_CUDFunction">
                            <InsertParameters>
                                <asp:Parameter Name="CONTACT_DETAILS" DbType="String" />
                                <asp:Parameter Name="SIGNATURE" DbType="String" />
                                <asp:Parameter Name="TITLE" DbType="String" />
                                <asp:Parameter Name="CHECK_PAYABLE_TO" DbType="String" />
                            </InsertParameters>
                            <UpdateParameters>
                                <asp:Parameter Name="CONTACT_DETAILS" DbType="String" />
                                <asp:Parameter Name="SIGNATURE" DbType="String" />
                                <asp:Parameter Name="TITLE" DbType="String" />
                                <asp:Parameter Name="CHECK_PAYABLE_TO" DbType="String" />
                            </UpdateParameters>
                        </asp:EntityDataSource>
                        <asp:DataList runat="server" DataKeyField="CBR_LET_ID" DataSourceID="edsCobraLtrTyp"
                            ID="DlCobraletterTypes">
                            <EditItemTemplate>
                                <table width="100%" style="white-space: nowrap">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblContactDetails" runat="server" Text="Contact Details"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadTextBox ID="rtbContactDetails" runat="server" MaxLength="255" Width="150%"
                                                TabIndex="5" TextMode="MultiLine" Text='<%# Bind("CONTACT_DETAILS") %>' BorderColor="Black"
                                                Height="50px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvContactDetails" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvContactDetails" ControlToValidate="rtbContactDetails"
                                                ValidationGroup="vgCobraLetterTypes" runat="server" ForeColor="red" ErrorMessage="Please enter Contact Details"
                                                Font-Size="Small"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblSignature" runat="server" Text="Signature"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadTextBox ID="rtbSignature" runat="server" MaxLength="255" Width="150%"
                                                TabIndex="6" TextMode="MultiLine" Text='<%# Bind("SIGNATURE") %>' BorderColor="Black"
                                                Height="50px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvSignature" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvSignature" ControlToValidate="rtbSignature" ValidationGroup="vgCobraLetterTypes"
                                                Display="Dynamic" runat="server" ForeColor="red" ErrorMessage="Please enter Signature"
                                                Font-Size="Small"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblTitle" runat="server" Text="Job Title of Signee"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadTextBox ID="rtbTitle" runat="server" MaxLength="255" TextMode="MultiLine"
                                                TabIndex="7" Height="50px" Text='<%# Bind("TITLE")%>' Width="150%" BorderColor="Black">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblCheck" runat="server" Text="Check Payable To (Company Name)"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadTextBox ID="rtbCheck" runat="server" MaxLength="255" TextMode="MultiLine"
                                                TabIndex="8" Height="50px" Text='<%# Bind("CHECK_PAYABLE_TO")%>' Width="150%"
                                                BorderColor="Black" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <table width="100%" style="white-space: nowrap">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblContactDetails" runat="server" Text="Contact Details"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadTextBox ID="rtbContactDetails" runat="server" Enabled="false" TextMode="MultiLine"
                                                Text='<%# Eval("CONTACT_DETAILS") %>' Width="230%" BorderColor="Black" Height="50px">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblSignature" runat="server" Text="Signature"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadTextBox ID="rtbSignature" runat="server" Enabled="false" TextMode="MultiLine"
                                                Text='<%# Eval("SIGNATURE")%>' Width="230%" BorderColor="Black" Height="50px">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblTitle" runat="server" Text="Job Title of Signee"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadTextBox ID="rtbTitle" runat="server" Enabled="false" TextMode="MultiLine"
                                                Text='<%# Eval("TITLE")%>' Width="230%" BorderColor="Black" Height="50px">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblCheck" runat="server" Text="Check Payable to (Company Name)"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadTextBox ID="rtbCheck" runat="server" Enabled="false" TextMode="MultiLine"
                                                Height="50px" Text='<%# Eval("CHECK_PAYABLE_TO")%>' Width="230%" BorderColor="Black">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </ItemTemplate>
                        </asp:DataList>
                    </td>
                </tr>
            </table>
            <asp:EntityDataSource ID="edsCobraLtrTyp" runat="server" ConnectionString="name=GeneralEntities"
                DefaultContainerName="GeneralEntities" EnableFlattening="False" EntitySetName="COBRA_LETTER_TYPES"
                Select="it.[CBR_LET_ID], it.[CONTACT_DETAILS], it.[SIGNATURE], it.[TITLE], it.[CHECK_PAYABLE_TO]"
                Where="it.CBR_LET_ID=@CBR_LET_ID">
                <WhereParameters>
                    <asp:ControlParameter ControlID="rgCobraLetterTypes" Name="CBR_LET_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                </WhereParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsEmpty" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT 
                        ''cbr_let_id
                      , ''contact_details
                      , ''signature
                      , ''title
                      , ''check_payable_to 
                    FROM 
                        dual"></asp:SqlDataSource>
        </div>
    </form>
</body>
</html>
