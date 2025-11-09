<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucParties.ascx.vb" Inherits="Tools_ucParties" %>

 <asp:HiddenField ID="hfPartyType" runat="server" />
<telerik:RadScriptBlock ID="rscParties" runat="server">
   

    <script type="text/javascript">
        var alertFlag = "YES";
        function rcbPartySearch_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["partyTypes"] = document.getElementById("<%= hfPartyType.ClientID %>").value;

        }

        function rcbPartySearch_OnClientItemsRequested(sender, args) {
            
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {

                    var item = sender.findItemByValue(sender.findItemByValue(sender.get_value()));
                    if (item != null) {
                        item.select();


                    }
                    sender.commitChanges();
                }
                else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                            alert("Problem in getting Parties. Please contact administrator");
                            return false;
                        }
                    }
                }
            }

        }
        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                    sender.set_value(sender.get_highlightedItem().get_value());

                }
            }
        }

    </script>
</telerik:RadScriptBlock>
<telerik:RadComboBox ID="rcbParties" runat="server" EmptyMessage="Select" Height="300px" EnableVirtualScrolling="true"
    MarkFirstMatch="true" HighlightTemplatedItems="true" Width="200px" AppendDataBoundItems="true" 
    OnClientKeyPressing="OnClientKeyPressing" Filter="Contains" ChangeTextOnKeyBoardNavigation="true"
    EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPartySearch_OnClientItemsRequesting"
    OnClientItemsRequested="rcbPartySearch_OnClientItemsRequested" DropDownWidth="350px">
    <WebServiceSettings Path="../wsCommission.asmx" Method="GetCommParties">
    </WebServiceSettings>
    <HeaderTemplate>
        <table>
            <tr>
                <td align="left" style="width: 150px;">
                    <asp:Label ID="lblPartyNum" runat="server" Text="Party Num">
                    </asp:Label>
                </td>
                <td align="left" style="width: 150px;">
                    <asp:Label ID="lblName" runat="server" Text="Name">
                    </asp:Label>
                </td>
            </tr>
        </table>
    </HeaderTemplate>
    <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 150px;">
                                            #= Text #
                                        </td>
                                       
                                        <td align="left" valign="top" style="width: 150px; white-space: normal;">
                                            #= Attributes.name #
                                        </td>
                                    </tr>
                                </table>
    </ClientItemTemplate>
</telerik:RadComboBox>
