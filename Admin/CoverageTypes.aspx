<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CoverageTypes.aspx.vb" Inherits="Admin_CoverageTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.6.0/jquery.min.js"></script>
<body>
    <form id="frmCoverageypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCoverageypes" runat="server">
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rbScriptblck" runat="server">
            <script language="javascript" type="text/javascript">
                function rgCoverageTypes_GridCreated(sender, args) {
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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (browserWinHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 5 + "px";
                    }
                    else {
                        scrollArea.style.height = (browserWinHeight - 160) + "px";
                    }
                    if ($find("rgCoverageTypes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgCoverageTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgCoverageTypes_GridCreated($find("<%= rgCoverageTypes.ClientID %>"), '');
                }
                document.getElementById("rgCoverageTypes_ctl00_ctl04_UpdateButton").onclick = function () {

                    alert('hi');

                }
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpCvgTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampCvgTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCvgTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCvgTypes" LoadingPanelID="ralpCvgTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblCvgTypes" runat="server" width="80%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCoverageTypes" runat="server" AllowFilteringByColumn="false"
                        Width="100%" CellSpacing="0" DataSourceID="edsCoverageTypes" GridLines="None"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        AllowSorting="True">
                        <GroupingSettings CaseSensitive="False" />
                        <ValidationSettings ValidationGroup="valCoverageTypes" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgCoverageTypes_GridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CVG_TYP_ID"
                            DataSourceID="edsCoverageTypes" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings RefreshText="" />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Visible="True" FilterControlAltText="Filter ExpandColumn column">
                            </ExpandCollapseColumn>
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Coverage Type"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter CoverageTypes column"
                                    UniqueName="CoverageTypesEdit" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle Width="10%" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="CVG_TYP_CODE" FilterControlAltText="Filter CVG_TYP_CODE column"
                                    HeaderText="Coverage Code" SortExpression="CVG_TYP_CODE" UniqueName="CVG_TYP_CODE"
                                    FilterControlWidth="50%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCvgTypeCode" runat="server" Text='<%# Bind("CVG_TYP_CODE") %>'
                                            Style="text-transform: uppercase" Width="90%" MaxLength="10" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvCvgTypeCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvCvgTypeCode" runat="server" ControlToValidate="rtbCvgTypeCode"
                                            Display="Dynamic" ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="valCoverageTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCvgTypeCode" runat="server" Text='<%# Eval("CVG_TYP_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="20%" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="True" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCvgDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            Style="text-transform: uppercase" Width="90%" MaxLength="60" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvCvgDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvCvgDescription" runat="server" Display="Dynamic"
                                            ControlToValidate="rtbCvgDescription" ErrorMessage="Please enter Description"
                                            ForeColor="Red" ValidationGroup="valCoverageTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCvgDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="60%" />
                                    <ItemStyle Wrap="True" VerticalAlign="Top" HorizontalAlign="Left" Width="60%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EDI_COVERAGE_TYPE" FilterControlAltText="Filter EDI_COVERAGE_TYPE column"
                                    HeaderText="EDI Cvg Type" SortExpression="EDI_COVERAGE_TYPE" UniqueName="EDI_COVERAGE_TYPE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbEDICvgType" runat="server" EmptyMessage="Select" SelectedValue='<%# Bind("EDI_COVERAGE_TYPE") %>'
                                            Width="80%" TabIndex="3">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="EMP" Value="EMP" />
                                                <telerik:RadComboBoxItem runat="server" Text="ESP" Value="ESP" />
                                                <telerik:RadComboBoxItem runat="server" Text="ECH" Value="ECH" />
                                                <telerik:RadComboBoxItem runat="server" Text="FAM" Value="FAM" />
                                            </Items>
                                            
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEDICvgType" runat="server" Text='<%# Eval("EDI_COVERAGE_TYPE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Wrap="True" Width="15%" />
                                    <ItemStyle Wrap="True" VerticalAlign="Top" Width="15%" />
                                </telerik:GridTemplateColumn>
                                 <telerik:GridTemplateColumn DataField="DISPLAY_SEQUENCE" FilterControlAltText="Filter DISPLAY_SEQUENCE column"
                                        HeaderText="Display Order" SortExpression="DISPLAY_SEQUENCE" UniqueName="DISPLAY_SEQUENCE"
                                        FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo">
                                     
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbDisplayOrder" runat="server" Text='<%# Bind("DISPLAY_SEQUENCE") %>'
                                                Style="text-transform: uppercase" Width="90%" MaxLength="10" TabIndex="4">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfvDisplayOrder" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                           <asp:RequiredFieldValidator ID="rfvDisplayOrder" runat="server" Display="Dynamic"
                                            ControlToValidate="rtbDisplayOrder" ErrorMessage="Please enter Display order"
                                            ForeColor="Red" ValidationGroup="valCoverageTypes"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblDisplayOrder" runat="server" Text='<%# Eval("DISPLAY_SEQUENCE")%>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Wrap="True" Width="15%" />
                                        <ItemStyle Wrap="True" VerticalAlign="Top" Width="15%" />
                                    </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Coverage Code - {0}?"
                                    UniqueName="CvgDeletecolumn" FilterControlAltText="Filter column column" ConfirmTextFields="CVG_TYP_CODE">
                                    <HeaderStyle Width="8%" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:EntityDataSource ID="edsCoverageTypes" runat="server" ConnectionString="name=AdmGeneralEntities"
                        DefaultContainerName="AdmGeneralEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="COVERAGE_TYPES" EntityTypeFilter=""
                        OrderBy="it.cvg_typ_code">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
