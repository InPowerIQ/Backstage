<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Pre-CertReasonCodes.aspx.vb"
    Inherits="Admin_PreCertContactTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <style type="text/css">
        div.RadGrid .rgSelectedRow
        {
            background-color: rgb(151, 184, 232) !important;
        }
    </style>
</head>
<body>
    <form id="frmPreReasonCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPreReasonCodes" runat="server">
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPreReasonCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampPreReasonCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPreReasonCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPreReasonCodes" LoadingPanelID="ralpPreReasonCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbSites" runat="server">
            <script language="javascript" type="text/javascript">


                function rgPreReasonCodes_OnGridCreated(sender, args) {
                   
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
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("rgPreReasonCodes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgPreReasonCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }

                }

                window.onresize = function () {
                    rgPreReasonCodes_OnGridCreated($find("<%= rgPreReasonCodes.ClientID%>"), ' ');
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPreReasonCodes" runat="server" width="70%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPreReasonCodes" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" DataSourceID="edsPreReasonCodes"
                        AllowFilteringByColumn="True" AllowSorting="True" CellSpacing="0" GridLines="None"
                        Width="100%">
                        <ValidationSettings ValidationGroup="valPreReasonCodes" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgPreReasonCodes_OnGridCreated" />
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowMultiColumnSorting="true"
                            AllowAutomaticUpdates="True" AllowFilteringByColumn="True" DataSourceID="edsPreReasonCodes"
                            AllowSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PRE_REA_ID"
                            EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add New Pre-Cert Reason Codes" />
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="editPreReasonCodes">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PRE_REA_CODE" FilterControlAltText="Filter PRE_REA_CODE column"
                                    HeaderText="Reason Code" SortExpression="PRE_REA_CODE" UniqueName="PRE_REA_CODE">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPreReaCode" runat="server" Text='<%# Bind("PRE_REA_CODE") %>' TabIndex="1"
                                            Width="80%" MaxLength="10" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvPreReaCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPreReaCode" runat="server" ControlToValidate="rtbPreReaCode" Display="Dynamic"
                                            ErrorMessage="Please enter Reason Code" ForeColor="Red" ValidationGroup="valPreReasonCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPreReaCode" runat="server" Text='<%# Eval("PRE_REA_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlWidth="30%" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>' TabIndex="2"
                                            Width="90%" MaxLength="60" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription" Display="Dynamic"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valPreReasonCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="55%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="55%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Reason Code - {0}?"
                                    ConfirmTextFields="PRE_REA_CODE" FilterControlAltText="Filter column column"
                                    UniqueName="deletePreReasonCodes">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="editPreReasonCodes" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPreReasonCodes" runat="server" ConnectionString="name=Entities"
                        DefaultContainerName="Entities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PRE_REASON_CODES" OrderBy="it.pre_rea_code">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
