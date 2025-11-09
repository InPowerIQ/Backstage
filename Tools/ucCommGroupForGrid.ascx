<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucCommGroupForGrid.ascx.vb"
    Inherits="Tools_ucCommGroupForGrid" %>
<telerik:RadScriptBlock ID="rsbCommGroups" runat="server">
    <script type="text/javascript">
        var alertFlag = "YES";

        function rcbCommGroups_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();

        }

        function rcbCommGroups_OnClientItemsRequested(sender, args) {

            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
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
                            alert("Problem in getting Groups. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }
        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());


                }
            }
        }

    </script>
</telerik:RadScriptBlock>
<table cellpadding="0" cellspacing="0">
    <tr>
        <td>
            <telerik:RadComboBox ID="rcbCommGroups" runat="server" AppendDataBoundItems="true"
                EmptyMessage="" Width="150px" DropDownWidth="400px" EnableLoadOnDemand="true"
                DataTextField="name" OnClientItemsRequesting="rcbCommGroups_OnClientItemsRequesting" HighlightTemplatedItems="true"
                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequested="rcbCommGroups_OnClientItemsRequested"
               AutoPostBack="false">
                <HeaderTemplate>
                    <table>
                        <tr>
                            <td align="left">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Name">
                                </asp:Label>
                            </td>
                        </tr>
                    </table>
                </HeaderTemplate>
                <ClientItemTemplate>
                                <table>
                                      <tr>
                                            <td align="left">
                                                #= Text #
                                              </td>
                                       </tr>
                                 </table>
                </ClientItemTemplate>
                <WebServiceSettings Path="~/wsCommission.asmx" Method="GetCommGroups">
                </WebServiceSettings>
            </telerik:RadComboBox>
        </td>
    </tr>
</table>
