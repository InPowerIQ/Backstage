<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucBankAccForGrid.ascx.vb"
    Inherits="Tools_ucBankAccForGrid" %>
<telerik:RadScriptBlock ID="rsbAltKeys" runat="server">
    <script language="javascript" type="text/javascript">
        function rcbBankAcc_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["recon_flag"] = document.getElementById("<%= hfReconFlag.ClientID %>").value;
            args.get_context()["acc_type"] = document.getElementById("<%= hfAccType.ClientID %>").value;
        }

        function rcbBankAcc_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                    sender.get_items().clear();
                    sender.hideDropDown();
                    alert("Session Expired");
                    return false;
                }
                else {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        alert("Problem in getting Bank Accounts. Please contact Administrator");
                        return false;
                    }
                }
            }
        }

        function rcbBankAcc_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }
    </script>
</telerik:RadScriptBlock>
<telerik:RadComboBox ID="rcbBankAcc" runat="server" EmptyMessage="" ChangeTextOnKeyBoardNavigation="true"
    Height="300px" Width="130px" MarkFirstMatch="true" OnClientItemsRequested="rcbBankAcc_OnClientItemsRequested"
    OnClientKeyPressing="rcbBankAcc_OnClientKeyPressing" AppendDataBoundItems="true"
    OnClientItemsRequesting="rcbBankAcc_OnClientItemsRequesting"
    EnableLoadOnDemand="true" DropDownWidth="470px" Filter="StartsWith">
    <HeaderTemplate>
        <table>
            <tr>
                <td align="left" style="width: 130px;">
                    <asp:Label ID="lblBankAcc" runat="server" Text="Bank Account"></asp:Label>
                </td>
                <td align="left" style="width: 140px;">
                    <asp:Label ID="lblAccNum" runat="server" Text="Account Num"></asp:Label>
                </td>
                <td align="left" style="width: 160px;">
                    <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                </td>
            </tr>
        </table>
    </HeaderTemplate>
    <ClientItemTemplate>
                    <table>
                        <tr>
                            <td align="left" style="width: 130px; vertical-align:top;">
                            #= Text #
                            </td>
                        <td align="left" style="width: 140px; vertical-align:top;" >
                            #= Attributes.AccNum #     
                            </td>
                            <td align="left" style="width: 160px; vertical-align:top;">
                            #= Attributes.Description #     
                            </td>                                                                                              
                        </tr>
                    </table>
    </ClientItemTemplate>
    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetComboBankAccounts">
    </WebServiceSettings>
</telerik:RadComboBox>
<asp:HiddenField ID="hfReconFlag" runat="server" Value="" />
<asp:HiddenField ID="hfAccType" runat="server" Value="" />
