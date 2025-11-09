<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPartyForGrid.ascx.vb"
    Inherits="Tools_ucPartyForGrid" %>
<asp:HiddenField ID="hfPartyType" runat="server" />
<asp:HiddenField ID="hfShowSSN" runat="server" Value="N" />
<asp:HiddenField ID="hfMode" runat="server" />
<asp:HiddenField ID="hfSelPtyID" runat="server" />
<telerik:RadScriptBlock ID="rsbParyForGrid" runat="server">
    <script type="text/javascript">
        function rcbPartySearch_OnClientItemsRequesting(sender, args) {
            args.get_context()["Mode"] = document.getElementById("<%= hfMode.ClientID %>").value;

            if (document.getElementById("<%= hfMode.ClientID %>").value != "Edit") {
                args.get_context()["matchStr"] = sender.get_text();
            }
            else {
                args.get_context()["SelPtyID"] = document.getElementById("<%= hfSelPtyID.ClientID %>").value;
            }

            args.get_context()["partyTypes"] = document.getElementById("<%= hfPartyType.ClientID %>").value;
            args.get_context()["ShowSSN"] = document.getElementById("<%= hfShowSSN.ClientID %>").value;
        }

        function rcbPartySearch_OnClientItemsRequested(sender, args) {

            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    if (document.getElementById("<%= hfMode.ClientID %>").value == "Edit") {
                        var item = sender.findItemByValue(document.getElementById("<%= hfSelPtyID.ClientID %>").value);
                        if (item != null) {
                            item.select();
                        }
                        document.getElementById("<%= hfMode.ClientID %>").value = "";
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
        function rcbPartySearch_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());


                }
            }
        }
    </script>
</telerik:RadScriptBlock>
<telerik:RadComboBox ID="rcbPartySearch" runat="server" EmptyMessage="Select"  ChangeTextOnKeyBoardNavigation="true"
    Height="300px" EnableVirtualScrolling="true" Width="200px"  MarkFirstMatch="true" OnClientKeyPressing="rcbPartySearch_OnClientKeyPressing"
    AppendDataBoundItems="true" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPartySearch_OnClientItemsRequesting"
    OnClientItemsRequested="rcbPartySearch_OnClientItemsRequested" DropDownWidth="300px">
    <WebServiceSettings Path="../wsBackStage.asmx" Method="GetParties">
    </WebServiceSettings>
</telerik:RadComboBox>
