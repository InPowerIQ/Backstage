<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Pre-CertContactTypes.aspx.vb"
    Inherits="Admin_Pre_CertContactTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPreCertContactTypes" runat="server">
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rbScriptblck" runat="server">
            <script language="javascript" type="text/javascript">

//                function pageLoad() {
//                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
//                }


                function rgPreCertContactTypes_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("valCertContTypeCode")) {
                            var l_childControl = args.get_tableView().get_insertItem().cells[0].firstChild;
                            if (l_childControl != undefined) {
                                var lblErrMsgID = l_childControl.id.replace("PerformInsertButton", "lblErrMsg");
                                document.getElementById(lblErrMsgID).innerHTML = "";
                            }
                        }
                    }
                    else if (args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("valCertContTypeCode")) {
                            var l_childControl = args.get_tableView().get_editItems()[0].get_element().cells[0].firstChild;
                            if (l_childControl != undefined) {
                                var lblErrMsgID = l_childControl.id.replace("UpdateButton", "lblErrMsg");
                                document.getElementById(lblErrMsgID).innerHTML = "";
                            }
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpPreCertContact" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampBillCycles" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblContactTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblContactTypes" LoadingPanelID="ralpPreCertContact" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblContactTypes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPreCertContactTypes" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" CellSpacing="0" GridLines="None"
                        DataSourceID="edsPreCertContactTypes" AllowSorting="true" Width="60%" AllowFilteringByColumn="true">
                        <GroupingSettings CaseSensitive="False" />
                        <ValidationSettings ValidationGroup="valCertContTypeCode" />
                        <ClientSettings>
                            <ClientEvents OnCommand="rgPreCertContactTypes_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PRE_CON_TYP_ID" DataSourceID="edsPreCertContactTypes"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowFilteringByColumn="True" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Pre-Cert Contact Type" />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Created="True">
                            </ExpandCollapseColumn>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter PreCertContactTypes column"
                                    UniqueName="PreCertContactTypesEdit">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PRE_CON_TYP_CODE" FilterControlAltText="Filter PRE_CON_TYP_CODE column"
                                    FilterControlWidth="70%" HeaderText="Contact Type" SortExpression="PRE_CON_TYP_CODE"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    UniqueName="PRE_CON_TYP_CODE">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbConTypeCode" runat="server" Width="60%" MaxLength="10"
                                            Text='<%# Bind("PRE_CON_TYP_CODE") %>' TabIndex="1" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvContactTypeCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red" Text="" OnPreRender="lblErrMsg_PreRender"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvContactTypeCode" runat="server" ControlToValidate="rtbConTypeCode"
                                            ErrorMessage="Please enter Contact Type Code" ForeColor="Red" ValidationGroup="valCertContTypeCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPreConTypeCode" runat="server" Text='<%# Eval("PRE_CON_TYP_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    FilterControlWidth="80%" HeaderText="Description" SortExpression="DESCRIPTION"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    UniqueName="DESCRIPTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbConTypeDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" Style="text-transform: uppercase" Width="60%" MaxLength="60">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvContactDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvContactTypeDesc" runat="server" ControlToValidate="rtbConTypeDesc"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valCertContTypeCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblConTypeDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter PreCertContactTypes column"
                                    UniqueName="CertContTypesDeleteColumn" ConfirmText="Are you sure want to delete the code - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPreCertContactTypes" runat="server" ConnectionString="name=Entities"
                        DefaultContainerName="Entities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PRE_CERT_CONTACT_TYPES"
                        OrderBy="it.PRE_CON_TYP_CODE,it.DESCRIPTION">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <asp:Label ID="lblContactErrMsg" runat="server" ForeColor="Red" Text=""></asp:Label>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
